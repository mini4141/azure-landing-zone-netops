# azure-landing-zone-netops

![ci](https://github.com/mini4141/azure-landing-zone-netops/actions/workflows/ci.yml/badge.svg)

An Azure landing zone built from code: hub and spoke networking with NSGs, AKS with ArgoCD, a hardened jump VM (Ansible), a Python network audit and a Splunk security log pipeline fed by Fluent Bit. A local FRRouting lab shows BGP.

```mermaid
flowchart LR
  TF[Terraform] --> HUB[Hub VNet] --- SP[Spoke VNet] --> AKS[AKS + ArgoCD]
  AKS --> FB[Fluent Bit] --> SPL[Splunk HEC on jump VM]
  AN[Ansible] --> VM[Jump VM] --- SPL
  PY[netaudit.py] --> TF
```

## Quickstart (local, no cloud)
Needs Docker Desktop, kind, kubectl, Helm, Terraform, tflint, Python.
```bash
scripts/dev-up.sh        # Splunk, FRR BGP lab, log generator, Ansible target
scripts/kind-up.sh       # kind + ArgoCD + apps shipping logs to Splunk
scripts/ansible-run.sh   # hardening: check mode, then apply
scripts/test-all.sh      # lint, pytest, BGP check, Splunk smoke test
scripts/dev-down.sh
```

## Deploy and destroy (Azure, from this PC)
```bash
scripts/deploy.sh                                   # needs az login; AKS + VM, about 15 min
scripts/destroy.sh && scripts/verify-destroyed.sh   # always destroy right after
```
GitHub Actions only lints and tests; it holds no cloud credentials.

Proof: [proof/README.md](proof/README.md). Write-up: [docs/PORTFOLIO.md](docs/PORTFOLIO.md).
