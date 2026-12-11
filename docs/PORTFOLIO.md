# Azure Landing Zone NetOps

A platform team needs a repeatable cloud foundation: network, cluster, secrets, logging and a place to search security events. This project builds one from code, audits it, and proves that logs from the cluster show up in Splunk.

## What it does
1. Terraform builds a hub VNet and a spoke VNet with peering, NSGs, private DNS, AKS, ACR, Key Vault, Log Analytics and a jump VM (no public IP, no SSH).
2. `tools/netaudit.py` reads the Terraform plan and the live NSG rules and flags SSH or RDP open to the internet and VNets without peering.
3. ArgoCD (app of apps) deploys a sample web app, a failed-login simulator and Fluent Bit.
4. Fluent Bit ships cluster logs through the peering to Splunk HEC on the jump VM. The saved search `failed_logins` counts them.
5. Ansible hardens the jump VM (ops user, sshd settings, auditd, Splunk Universal Forwarder), applied through `az vm run-command`.
6. A local FRRouting lab shows two routers exchanging a prefix over BGP.

## Architecture
```mermaid
flowchart LR
  GH[GitHub Actions] -->|lint, test| REPO[(repo)]
  PC[deploy.sh from PC] --> TF[Terraform]
  TF --> HUB[Hub VNet]
  TF --> SP[Spoke VNet]
  HUB --- SP
  SP --> AKS[AKS]
  REPO --> ARGO[ArgoCD]
  ARGO --> AKS
  AKS --> FB[Fluent Bit]
  FB -->|HEC 8088 over peering| SPL[Splunk on jump VM]
  AN[Ansible via run-command] --> VM[Jump VM]
  VM --- SPL
  KV[Key Vault] -->|managed identity| VM
  PY[netaudit.py] --> TF
```

## Stack to requirement
| Requirement | Where | Proof |
|---|---|---|
| Terraform on Azure | `infra/` | [resources](../proof/phase2-cloud/resources.txt) |
| Hub and spoke, NSGs | `infra/network.tf` | [cloud network](../proof/phase2-cloud/screenshots/01-cloud-network.png) |
| Python network automation | `tools/netaudit.py` | [audit](../proof/phase2-cloud/logs/cloud-audit.txt) |
| BGP basics | `lab/frr/` | [routes](../proof/phase1-local/logs/bgp-routes.txt) |
| Ansible, Linux hardening | `ansible/` | [apply](../proof/phase2-cloud/logs/ansible-apply.txt) |
| AKS, Helm | `charts/`, `infra/aks.tf` | [helm lint](../proof/phase1-local/logs/helm-lint.txt) |
| GitOps with ArgoCD | `gitops/` | [ArgoCD](../proof/phase2-cloud/screenshots/02-cloud-argocd.png) |
| Splunk searches, HEC | `splunk/` | [search](../proof/phase2-cloud/logs/cloud-splunk-search.txt), [UI](../proof/phase1-local/screenshots/03-splunk.png) |
| GitHub Actions CI | `.github/workflows/ci.yml` | [CI](../proof/phase1-local/screenshots/04-ci.png) |
| Key Vault, managed identity | `infra/keyvault.tf` | VM log: "secret read OK" |

## Screenshots
![ArgoCD on AKS](../proof/phase2-cloud/screenshots/02-cloud-argocd.png)
![Splunk](../proof/phase1-local/screenshots/03-splunk.png)
![Network audit](../proof/phase1-local/screenshots/01-network-audit.png)

## What was hard
- The subscription offers only FX-series VMs in this region, so both the AKS node and the jump VM use `Standard_FX2ms_v2`; the first apply failed on a `SkuNotAvailable` for the VM size I had planned.
- `az vm run-command` runs scripts with `sh`, so the setup script re-executes itself with bash.
- Fluent Bit's tail input only discovers files created after start every 60 seconds by default; the refresh interval is set to 10 s.
- Git Bash paths and the Windows `kubectl` and `az` need `cygpath -m` for file arguments.

## Cost
About 30 minutes of one AKS node, one VM, a Basic ACR and Log Analytics: roughly 1 USD. Everything is removed by `scripts/destroy.sh`; the result is in `proof/phase3-destroy/`.

## Reproduce
```bash
scripts/dev-up.sh && scripts/kind-up.sh && scripts/test-all.sh   # local, no cloud
scripts/deploy.sh                                                # needs az login, about 15 min
scripts/destroy.sh && scripts/verify-destroyed.sh
```
