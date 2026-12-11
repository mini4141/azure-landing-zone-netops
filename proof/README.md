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
