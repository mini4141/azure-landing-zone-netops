# Cloud window

Phase 2 cloud window started: 2026-12-11T14:26:26Z (hard limit 2 h)

# Progress

Disk baseline (2026-12-11, before the project): free 42.3 GB on C:. Docker: 3 images (2.84 GB), 3 containers (other projects), 10 volumes, networks bridge/host/none/kind/casebook_default/roblox-trend-analytics_default, no kind clusters. `~/.terraform.d/plugin-cache` 1.8 GB, pip cache 147 MB. Helm repos: no `fluent` repo.

## Coverage matrix (SPECS section 2)
- [ ] Terraform for Azure
- [ ] Hub and spoke networking, NSGs
- [ ] Network automation in Python
- [ ] BGP and routing
- [ ] Ansible configuration management
- [ ] Kubernetes (AKS) and Helm
- [ ] GitOps with ArgoCD
- [ ] Splunk administration and searches
- [ ] CI/CD on GitHub
- [ ] Linux hardening
- [ ] Secrets and identity (Key Vault, managed identity)

## Phase 1 (local)
- [ ] tests: lint, pytest, smoke outputs
- [ ] logs: netaudit, ansible check and apply, BGP routes, Splunk search
- [ ] screenshots 01-network-audit, 02-argocd, 03-splunk, 04-ci

## Phase 2 (cloud)
- [ ] screenshots 01-cloud-network, 02-cloud-argocd
- [ ] logs/cloud-audit.txt, resources.txt

## Phase 3 (destroy)
- [ ] destroy.sh, verify-destroyed.sh exit 0

## Phase 4
- [ ] docs/PORTFOLIO.md, README.md
