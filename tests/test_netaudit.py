import json
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "tools"))
import netaudit  # noqa: E402

FIX = pathlib.Path(__file__).parent / "fixtures"


def load(name):
    return json.loads((FIX / name).read_text())


def test_good_config_has_no_violations():
    assert netaudit.audit_plan(load("plan-good.json")) == []


def test_seeded_bad_rule_is_one_violation():
    found = netaudit.audit_plan(load("plan-bad-rule.json"))
    assert [f["type"] for f in found] == ["open-ssh"]


def test_missing_peering_is_flagged():
    found = netaudit.audit_plan(load("plan-no-peering.json"))
    assert [f["type"] for f in found] == ["missing-peering"]


def test_live_nsg_rdp_open():
    nsgs = [{"name": "nsg", "securityRules": [{"name": "r", "access": "Allow", "direction": "Inbound",
             "sourceAddressPrefix": "*", "destinationPortRange": "3000-4000"}]}]
    assert [f["type"] for f in netaudit.audit_live(nsgs)] == ["open-rdp"]
