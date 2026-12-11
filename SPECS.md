# SPECS.md: Azure Landing Zone NetOps

## 1. Summary

A platform team ships a landing zone. Terraform creates a hub VNet and a spoke VNet with peering, NSGs, an AKS cluster in the spoke, ACR and Key Vault. ArgoCD deploys a sample app and a log shipper. Ansible hardens the jump VM, and a Python audit checks network rules. A Splunk instance indexes security-relevant logs and has one detection search.

**Demo story:**
1. Run `terraform plan` and apply the dev environment.
2. Show the hub and spoke network and the NSG audit report.
3. Let ArgoCD sync the sample app and the log shipper.
4. Run Ansible on the jump VM and show the hardening result.
5. Search the Splunk index for a failed login test event and show the saved search firing.
6. Show the BGP lab where two routers exchange a route.

## 2. Requirement coverage matrix

Each row is a requirement found in the mapped jobs, in generic words (no company names). `Covered by` points to code or config. `Proof` points to a file in `proof/`.

| Requirement | Covered by | Proof |
|---|---|---|
| Terraform for Azure | `infra/` | `phase2-cloud/resources.txt` |
| Hub and spoke networking, NSGs | `infra/network.tf` | `screenshots/01-network-audit.png` |
| Network automation in Python | `tools/netaudit.py` | `logs/netaudit.txt` |
| BGP and routing knowledge | `lab/frr/` | `logs/bgp-routes.txt` |
| Ansible configuration management | `ansible/` | `logs/ansible-apply.txt` |
| Kubernetes (AKS) and Helm | `charts/` | `logs/helm-lint.txt` |
| GitOps with ArgoCD | `gitops/` | `screenshots/02-argocd.png` |
| Splunk administration and searches | `splunk/` | `screenshots/03-splunk.png` |
| CI/CD on GitHub | `.github/workflows` | `screenshots/04-ci.png` |
| Linux administration and hardening | `ansible/roles/hardening` | `logs/ansible-apply.txt` |
| Secrets and identity (Key Vault, managed identity) | `infra/keyvault.tf` | `phase2-cloud/resources.txt` |

Mapped jobs (internal, kept out of the repo): 39, 40, 45. Headline items: Terraform on Azure, AKS and Helm, Ansible, Splunk, GitHub Actions CI/CD, Python network automation.

## 3. Architecture

```mermaid
flowchart LR
  GH[GitHub Actions] --> TF[Terraform]
  TF --> HUB[Hub VNet]
  TF --> SP[Spoke VNet]
  HUB --- SP
  SP --> AKS[AKS]
  AKS --> AR[ArgoCD]
  AKS --> FB[Fluent Bit]
  FB --> SPL[Splunk HEC]
  AN[Ansible] --> VM[Jump VM]
  VM --> SPL
  PY[netaudit.py] --> TF
```

## 4. Repository layout

```
infra/          Terraform (network, aks, keyvault)
ansible/        playbooks and roles
gitops/         ArgoCD app of apps
charts/         Helm charts
splunk/         inputs, saved searches
tools/          netaudit.py
lab/frr/        BGP lab (compose)
scripts/  docs/  tests/  proof/
```

## 5. Features (end-to-end)

### F1: Landing zone
- Terraform modules for hub VNet, spoke VNet, peering, NSGs, AKS, ACR, Key Vault, Event Hubs.
- Dev and prod tfvars.
- **Accept:** `terraform validate` passes and apply creates the dev stack.

### F2: Network audit
- `netaudit.py` flags any NSG rule that opens SSH or RDP to the internet and any missing peering.
- **Accept:** the audit reports zero violations on the good config and one on a seeded bad rule.

### F3: GitOps
- ArgoCD app of apps deploys a sample web app and Fluent Bit.
- **Accept:** ArgoCD shows both apps synced.

### F4: Hardening
- Ansible role sets users, SSH config, auditd and a Splunk forwarder on the jump VM.
- **Accept:** check mode and apply mode both succeed.

### F5: Security logs in Splunk
- Fluent Bit forwards logs to Splunk HEC; a saved search counts failed logins.
- **Accept:** the saved search returns the seeded failed-login event.

### F6: BGP lab
- Two FRRouting containers peer and exchange one prefix.
- **Accept:** `show ip route` on router B lists the prefix from router A.

## 6. Data model

- Terraform variables: `env`, `address_space`, `node_count`
- Splunk index `platform`, fields `host`, `source`, `event`
- No application database

## 7. Interfaces

- **CLI:** `netaudit.py --plan plan.json`
- **Splunk:** HEC `/services/collector`, saved search `failed_logins`
- **ArgoCD:** UI and CLI

## 8. Test plan

| Layer | Test |
|---|---|
| Static | `terraform validate`, `tflint`, `ansible-lint` |
| Unit | pytest for the audit rules |
| Smoke | Splunk search returns the seeded event |
| Lab | BGP route check script |
| Chart | `helm lint` |

## 9. Phase 1: Local

Docker Compose runs Splunk, FRRouting (two routers), a log generator and an Ansible target container; kind plays AKS with ArgoCD installed.

- [ ] `tests/`: lint, pytest and smoke outputs
- [ ] `logs/`: netaudit, ansible check and apply, BGP routes, Splunk search
- [ ] `screenshots/01-network-audit.png`, `02-argocd.png`, `03-splunk.png`, `04-ci.png`

## 10. Phase 2: Cloud (Azure)

| Local | Azure |
|---|---|
| kind | AKS |
| local registry | ACR |
| Compose networks | hub and spoke VNets with NSGs |
| Ansible target container | one B1s Linux VM |
| Splunk container | Splunk container on the jump VM |

`scripts/deploy.sh`:
1. `terraform apply` for the dev environment.
2. Bootstrap ArgoCD and sync the apps.
3. Run Ansible against the jump VM through `az vm run-command` (no SSH).
4. Run the audit, publish test events, run the Splunk search; capture outputs.

- [ ] `screenshots/01-cloud-network.png`, `02-cloud-argocd.png`
- [ ] `logs/cloud-audit.txt`, `resources.txt`

## 11. Phase 3: Destroy

`destroy.sh` deletes ArgoCD apps and LoadBalancers, empties ACR, then deletes the resource group. `verify-destroyed.sh` checks for no AKS, VM, VNet or ACR, and purges the Key Vault.

## 12. Out of scope

No firewall, VPN or ExpressRoute, no real BGP in the cloud, no multi-subscription management groups.
