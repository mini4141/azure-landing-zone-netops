#!/usr/bin/env python3
"""Network audit: reads a Terraform plan (JSON) and optionally live NSG rules
(`az network nsg list -o json`). Flags SSH/RDP opened to the internet and VNets without peering."""
import argparse
import json
import sys

ANY_SOURCE = {"*", "any", "internet", "0.0.0.0/0", "<nw>/0", "::/0"}
RISKY_PORTS = {22: "SSH", 3389: "RDP"}


def _as_list(value):
    if value is None:
        return []
    return value if isinstance(value, list) else [value]


def port_hits(ranges):
    """Return risky ports covered by a list of Azure port range strings."""
    hits = set()
    for item in ranges:
        text = str(item).strip()
        if text == "*":
            return set(RISKY_PORTS)
        lo, _, hi = text.partition("-")
        try:
            lo_i, hi_i = int(lo), int(hi or lo)
        except ValueError:
            continue
        hits |= {p for p in RISKY_PORTS if lo_i <= p <= hi_i}
    return hits


def check_rule(owner, rule):
    """rule uses Terraform attribute names (snake_case)."""
    if str(rule.get("access", "")).lower() != "allow":
        return []
    if str(rule.get("direction", "")).lower() != "inbound":
        return []
    sources = _as_list(rule.get("source_address_prefix")) + _as_list(rule.get("source_address_prefixes"))
    if not any(str(s).lower() in ANY_SOURCE for s in sources):
        return []
    ports = _as_list(rule.get("destination_port_range")) + _as_list(rule.get("destination_port_ranges"))
    return [
        {"type": "open-" + RISKY_PORTS[p].lower(), "where": f"{owner}/{rule.get('name', '?')}",
         "detail": f"{RISKY_PORTS[p]} ({p}) allowed from the internet"}
        for p in sorted(port_hits(ports))
    ]


def plan_resources(plan):
    for rc in plan.get("resource_changes", []):
        after = (rc.get("change") or {}).get("after") or {}
        yield rc["type"], rc["address"], after


def audit_plan(plan):
    findings, vnets, peered = [], set(), set()
    for rtype, address, after in plan_resources(plan):
        if rtype == "azurerm_network_security_rule":
            findings += check_rule(after.get("network_security_group_name", address), after)
        elif rtype == "azurerm_network_security_group":
            for rule in after.get("security_rule") or []:
                findings += check_rule(after.get("name", address), rule)
        elif rtype == "azurerm_virtual_network":
            vnets.add(after.get("name") or address)
        elif rtype == "azurerm_virtual_network_peering":
            peered.add(after.get("virtual_network_name"))
    for name in sorted(vnets - peered):
        findings.append({"type": "missing-peering", "where": name, "detail": "VNet has no peering"})
    return findings


def _snake(rule):
    """Convert one `az network nsg list` rule to Terraform-style keys."""
    return {
        "name": rule.get("name"),
        "access": rule.get("access"),
        "direction": rule.get("direction"),
        "source_address_prefix": rule.get("sourceAddressPrefix"),
        "source_address_prefixes": rule.get("sourceAddressPrefixes"),
        "destination_port_range": rule.get("destinationPortRange"),
        "destination_port_ranges": rule.get("destinationPortRanges"),
    }


def audit_live(nsgs):
    findings = []
    for nsg in nsgs:
        for rule in nsg.get("securityRules", []):
            findings += check_rule(nsg.get("name", "?"), _snake(rule))
    return findings


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--plan", help="terraform show -json output")
    ap.add_argument("--live", help="az network nsg list -o json output")
    args = ap.parse_args(argv)
    if not (args.plan or args.live):
        ap.error("give --plan and/or --live")
    findings = []
    if args.plan:
        findings += audit_plan(json.load(open(args.plan, encoding="utf-8")))
    if args.live:
        findings += audit_live(json.load(open(args.live, encoding="utf-8")))
    for f in findings:
        print(f"VIOLATION {f['type']}: {f['where']}: {f['detail']}")
    print(f"netaudit: {len(findings)} violation(s)")
    return 1 if findings else 0


if __name__ == "__main__":
    sys.exit(main())
