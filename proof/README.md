# Proof index

Every file is produced by a script; the screenshots by `scripts/shot.sh` (Playwright in a container).

## Phase 1: local (Docker Compose + kind)
| File | What it proves |
|---|---|
| `phase1-local/tests/test-all.log`, `lint.log`, `pytest.log`, `pytest-junit.xml` | terraform fmt/validate, tflint, ansible-lint, helm lint, pytest of the audit rules: all green |
| `phase1-local/tests/bgp.log`, `logs/bgp-routes.txt` | FRRouting router B learned 10.1.1.0/24 from router A over BGP |
| `phase1-local/tests/splunk-smoke.log`, `logs/splunk-search.txt` | saved search `failed_logins` returns the seeded event; AKS-stand-in logs arrive via Fluent Bit |
| `phase1-local/logs/netaudit.txt` | audit: 0 violations on the good plan, 1 on the seeded bad SSH rule, 1 missing peering |
| `phase1-local/logs/ansible-apply.txt` | Ansible check mode and apply mode both succeed (hardening + Splunk forwarder) |
| `phase1-local/logs/helm-lint.txt`, `kind-argocd.txt`, `argocd-apps.txt` | charts lint clean; ArgoCD synced both apps in kind |
| `phase1-local/screenshots/01-network-audit.png` | network audit report |
| `phase1-local/screenshots/02-argocd.png` | ArgoCD: root, sample-web, fluent-bit synced and healthy |
| `phase1-local/screenshots/03-splunk.png` | Splunk search over index `platform` showing events from Fluent Bit, HEC and the generator |
| `phase1-local/screenshots/04-ci.png` | GitHub Actions runs on `main` are green |

The Phase 1 audit runs on fixture plans (no cloud calls); Phase 2 audits the real plan and live NSG rules.

## Phase 2: cloud (Azure southeastasia, 14:26Z to 14:56Z including destroy)
| File | What it proves |
|---|---|
| `phase2-cloud/resources.txt` | resources Terraform created in `rg-azure-landing-zone-netops` |
| `phase2-cloud/logs/cloud-audit.txt` | `netaudit` on the real Terraform plan and on the live NSG rules: 0 violations |
| `phase2-cloud/logs/cloud-network.txt` | hub and spoke VNets, both peerings Connected, NSG rules, AKS and VM |
| `phase2-cloud/logs/ansible-apply.txt` | VM reads the HEC token from Key Vault with its managed identity, Splunk healthy, Ansible check and apply succeed |
| `phase2-cloud/logs/argocd-sync.txt` | ArgoCD root, sample-web and fluent-bit Synced and Healthy on AKS |
| `phase2-cloud/logs/cloud-splunk-search.txt`, `tests/cloud-smoke.txt` | saved search `failed_logins` returns events; AKS logs arrive via Fluent Bit over the VNet peering |
| `phase2-cloud/screenshots/01-cloud-network.png`, `02-cloud-argocd.png` | the same, rendered |

Not captured: a Log Analytics query (the CLI extension needed an interactive install); AKS still sends container logs to the workspace through the `oms_agent`.

## Phase 3: destroy
| File | What it proves |
|---|---|
| `phase3-destroy/destroy.txt` | Terraform destroyed 29 resources, soft-deleted Key Vault purged |
| `phase3-destroy/verify-destroyed.txt` | group gone, no AKS, VM, VNet, ACR or Key Vault left (exit 0) |
