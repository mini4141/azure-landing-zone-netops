#!/usr/bin/env bash
# Phase 2: build the dev landing zone from this PC. usage: deploy.sh
set -euo pipefail
cd "$(dirname "$0")/.."
export MSYS_NO_PATHCONV=1
RG=rg-azure-landing-zone-netops
P=proof/phase2-cloud
mkdir -p .local "$P"/{logs,tests,screenshots}
SUB="$(az account show --query id -o tsv)"
redact() { sed -e "s/${SUB}/<subscription>/g" -e 's/[0-9a-f]\{8\}-[0-9a-f]\{4\}-[0-9a-f]\{4\}-[0-9a-f]\{4\}-[0-9a-f]\{12\}/<id>/g'; }
[ -f .local/deploy-start ] || date -u +%FT%TZ > .local/deploy-start
echo "deploy started $(cat .local/deploy-start)"
[ -f .local/jump_key ] || ssh-keygen -q -t ed25519 -N "" -f .local/jump_key
[ -f .local/splunk_pw ] || { python -c 'import secrets;print("Lz-"+secrets.token_hex(8)+"!")' > .local/splunk_pw; }
SPLUNK_PW="$(cat .local/splunk_pw)"
export TF_VAR_subscription_id="$SUB" TF_VAR_admin_ssh_public_key="$(cat .local/jump_key.pub)" ARM_SUBSCRIPTION_ID="$SUB"

echo "== 1. terraform plan, audit, apply =="
(cd infra && terraform init -input=false >/dev/null && terraform plan -var-file=dev.tfvars -input=false -out=tfplan >/dev/null && terraform show -json tfplan > ../.local/plan.json)
{ echo "== netaudit on the Terraform plan (before apply) =="; python tools/netaudit.py --plan .local/plan.json; } | tee "$P/logs/cloud-audit.txt"
(cd infra && terraform apply -input=false tfplan)
out() { (cd infra && terraform output -raw "$1"); }
AKS="$(out aks_name)"; KV="$(out key_vault_name)"; VM="$(out jump_vm_name)"; IP="$(out jump_private_ip)"

echo "== 2. jump VM: Splunk, Ansible hardening (az vm run-command, no SSH) =="
S_B64="$(tar -cz -C splunk/lz_platform . | base64 -w0)"
A_B64="$(tar -cz -C ansible . | base64 -w0)"
{ echo '[ -n "${BASH_VERSION:-}" ] || exec bash "$0" "$@"'; printf 'export SPLUNK_TGZ_B64=%s\nexport ANSIBLE_TGZ_B64=%s\n' "$S_B64" "$A_B64"; cat scripts/vm-setup.sh; } > .local/vm-run.sh
az vm run-command invoke --subscription "$SUB" -g "$RG" -n "$VM" --command-id RunShellScript \
  --scripts @.local/vm-run.sh --parameters "$KV" "$SPLUNK_PW" --query 'value[0].message' -o tsv \
  | redact | tee "$P/logs/ansible-apply.txt"

echo "== 3. AKS: ArgoCD, app of apps =="
export KUBECONFIG="$(cygpath -m "$PWD")/.local/kubeconfig"
az aks get-credentials --subscription "$SUB" -g "$RG" -n "$AKS" --file "$KUBECONFIG" --overwrite-existing >/dev/null
HEC="$(az keyvault secret show --subscription "$SUB" --vault-name "$KV" --name splunk-hec-token --query value -o tsv)"
bash scripts/gitops-bootstrap.sh "$IP" "$HEC" 2>&1 | tail -15 | tee "$P/logs/argocd-sync.txt"
kubectl -n argocd get applications.argoproj.io | tee -a "$P/logs/argocd-sync.txt"
kubectl get pods -A | tee -a "$P/logs/argocd-sync.txt"

echo "== 4. audit the live NSGs, search Splunk =="
az network nsg list --subscription "$SUB" -g "$RG" -o json > .local/nsgs.json
{ echo "== netaudit on the live NSG rules =="; python tools/netaudit.py --live .local/nsgs.json; } | tee -a "$P/logs/cloud-audit.txt"
sleep 90
az vm run-command invoke --subscription "$SUB" -g "$RG" -n "$VM" --command-id RunShellScript \
  --scripts @scripts/vm-verify.sh --parameters "$SPLUNK_PW" --query 'value[0].message' -o tsv \
  | redact | tee "$P/logs/cloud-splunk-search.txt"
echo "deploy done $(date -u +%FT%TZ)"
