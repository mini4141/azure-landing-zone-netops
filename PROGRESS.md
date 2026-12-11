# Cloud window

Phase 2 cloud window: 2026-12-11 14:26Z to 14:56Z (destroyed, verify-destroyed exit 0).

# Progress

Disk baseline (2026-12-11, before the project): free 42.3 GB on C:. Docker: 3 images (2.84 GB), 3 containers (other projects), 10 volumes, networks bridge/host/none/kind/casebook_default/roblox-trend-analytics_default, no kind clusters. `~/.terraform.d/plugin-cache` 1.8 GB, pip cache 147 MB. Helm repos: no `fluent` repo.

## Coverage matrix (SPECS section 2)
- [x] Terraform for Azure
- [x] Hub and spoke networking, NSGs
- [x] Network automation in Python
- [x] BGP and routing
- [x] Ansible configuration management
- [x] Kubernetes (AKS) and Helm
- [x] GitOps with ArgoCD
- [x] Splunk administration and searches
- [x] CI/CD on GitHub
- [x] Linux hardening
- [x] Secrets and identity (Key Vault, managed identity)

## Phase 1 (local)
- [x] tests: lint, pytest, smoke outputs
- [x] logs: netaudit, ansible check and apply, BGP routes, Splunk search
- [x] screenshots 01-network-audit, 02-argocd, 03-splunk, 04-ci

## Phase 2 (cloud)
- [x] screenshots 01-cloud-network, 02-cloud-argocd
- [x] logs/cloud-audit.txt, resources.txt

## Phase 3 (destroy)
- [x] destroy.sh, verify-destroyed.sh exit 0

## Phase 4
- [x] docs/PORTFOLIO.md, README.md

## Notes
- Phase 2 first apply failed on the jump VM size (SkuNotAvailable); switched to FX2ms_v2 and re-applied. Log Analytics query not captured (CLI extension install is interactive).
