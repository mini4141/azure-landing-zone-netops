#!/usr/bin/env bash
# Phase 3: remove everything. Idempotent, safe to re-run.
set -uo pipefail
cd "$(dirname "$0")/.."
export MSYS_NO_PATHCONV=1
RG=rg-azure-landing-zone-netops
SUB="$(az account show --query id -o tsv)"
export TF_VAR_subscription_id="$SUB" ARM_SUBSCRIPTION_ID="$SUB"
export TF_VAR_admin_ssh_public_key="$(cat .local/jump_key.pub 2>/dev/null || echo none)"
export KUBECONFIG="$(cygpath -m "$PWD")/.local/kubeconfig"

if [ "$(az group exists --subscription "$SUB" -n "$RG")" = true ]; then
  AKS="$(az aks list --subscription "$SUB" -g "$RG" --query '[0].name' -o tsv 2>/dev/null || true)"
  if [ -n "$AKS" ]; then
    echo "== remove ArgoCD apps and LoadBalancer services, scale to zero =="
    [ -f "$KUBECONFIG" ] || az aks get-credentials --subscription "$SUB" -g "$RG" -n "$AKS" --file "$KUBECONFIG" >/dev/null 2>&1
    kubectl -n argocd delete applications.argoproj.io --all --wait=false >/dev/null 2>&1 || true
    kubectl get svc -A -o jsonpath='{range .items[?(@.spec.type=="LoadBalancer")]}{.metadata.namespace} {.metadata.name}{"\n"}{end}' 2>/dev/null \
      | while read -r ns n; do [ -n "$n" ] && kubectl -n "$ns" delete svc "$n" --wait=false; done
    for ns in apps logging; do kubectl -n "$ns" scale deploy,ds --all --replicas=0 >/dev/null 2>&1 || true; done
  fi
  echo "== empty ACR =="
  for acr in $(az acr list --subscription "$SUB" -g "$RG" --query '[].name' -o tsv 2>/dev/null); do
    for r in $(az acr repository list --subscription "$SUB" -n "$acr" -o tsv 2>/dev/null); do
      az acr repository delete --subscription "$SUB" -n "$acr" --repository "$r" --yes >/dev/null
    done
  done
fi

echo "== terraform destroy =="
if [ -f infra/terraform.tfstate ]; then
  (cd infra && terraform destroy -auto-approve -input=false -var-file=dev.tfvars)
fi
echo "== make sure the group is gone =="
if [ "$(az group exists --subscription "$SUB" -n "$RG")" = true ]; then
  az group delete --subscription "$SUB" -n "$RG" --yes
fi
echo "== purge soft-deleted Key Vaults of this project =="
for kv in $(az keyvault list-deleted --subscription "$SUB" --query "[?starts_with(name,'kv-lznetops-')].name" -o tsv 2>/dev/null); do
  az keyvault purge --subscription "$SUB" --name "$kv" >/dev/null && echo "purged $kv"
done
echo "destroy finished $(date -u +%FT%TZ)"
