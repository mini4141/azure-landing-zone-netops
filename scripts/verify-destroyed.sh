#!/usr/bin/env bash
# Exits 0 only when nothing billable of this project remains.
set -uo pipefail
cd "$(dirname "$0")/.."
export MSYS_NO_PATHCONV=1
RG=rg-azure-landing-zone-netops
SUB="$(az account show --query id -o tsv)"
fail=0
check() { # name, expected-empty command output
  if [ -n "$2" ]; then echo "FAIL $1: $2"; fail=1; else echo "OK   $1: none"; fi
}
g="$(az group exists --subscription "$SUB" -n "$RG")"
[ "$g" = false ] && echo "OK   resource group $RG exists=false" || { echo "FAIL resource group exists=$g"; fail=1; }
check "AKS-managed groups (MC_)" "$(az group list --subscription "$SUB" --query "[?starts_with(name,'MC_${RG}')].name" -o tsv)"
check "tagged resources" "$(az resource list --subscription "$SUB" --tag Project=azure-landing-zone-netops --query '[].id' -o tsv)"
check "AKS clusters" "$(az aks list --subscription "$SUB" --query "[?contains(name,'azure-landing-zone-netops')].name" -o tsv)"
check "VMs" "$(az vm list --subscription "$SUB" --query "[?contains(name,'vm-jump')].name" -o tsv)"
check "VNets" "$(az network vnet list --subscription "$SUB" --query "[?starts_with(name,'vnet-hub-') || starts_with(name,'vnet-spoke-')].name" -o tsv)"
check "container registries" "$(az acr list --subscription "$SUB" --query "[?starts_with(name,'acrlznetops')].name" -o tsv)"
check "soft-deleted Key Vaults" "$(az keyvault list-deleted --subscription "$SUB" --query "[?starts_with(name,'kv-lznetops-')].name" -o tsv)"
echo "exit $fail"
exit "$fail"
