#!/usr/bin/env bash
# Install ArgoCD in the current kube context, create the HEC secret, apply the root app of apps.
# usage: gitops-bootstrap.sh <hec-host> <hec-token>
set -euo pipefail
cd "$(dirname "$0")/.."
host="${1:?hec host}"; token="${2:?hec token}"
ARGOCD_VERSION=v2.13.3
kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -n argocd --server-side --force-conflicts \
  -f "https://raw.githubusercontent.com/argoproj/argo-cd/${ARGOCD_VERSION}/manifests/install.yaml"
kubectl create namespace logging --dry-run=client -o yaml | kubectl apply -f -
kubectl -n logging create secret generic splunk-hec --from-literal=HEC_TOKEN="$token" \
  --dry-run=client -o yaml | kubectl apply -f -
kubectl -n argocd rollout status deploy/argocd-server --timeout=600s
kubectl -n argocd rollout status deploy/argocd-repo-server --timeout=600s
kubectl -n argocd rollout status deploy/argocd-applicationset-controller --timeout=600s
kubectl -n argocd rollout status statefulset/argocd-application-controller --timeout=600s
sed "s/__HEC_HOST__/${host}/" gitops/root.yaml.tpl | kubectl apply -f -
echo "waiting for apps to sync..."
for _ in $(seq 1 90); do
  out="$(kubectl -n argocd get applications.argoproj.io -o jsonpath='{range .items[*]}{.metadata.name}={.status.sync.status}/{.status.health.status} {end}' 2>/dev/null || true)"
  echo "$out"
  [[ "$out" == *root=Synced* && "$out" == *sample-web=Synced/Healthy* && "$out" == *fluent-bit=Synced/Healthy* ]] && exit 0
  sleep 10
done
echo "apps did not sync in time" >&2
exit 1
