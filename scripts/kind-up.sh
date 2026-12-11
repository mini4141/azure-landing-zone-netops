#!/usr/bin/env bash
# Local AKS stand-in: kind cluster + ArgoCD + apps shipping logs to the local Splunk.
set -euo pipefail
cd "$(dirname "$0")/.."
set -a; . ./.env; set +a
kind get clusters | grep -qx lznetops || kind create cluster --name lznetops --wait 120s
docker network connect kind lznetops-splunk-1 2>/dev/null || true
ip="$(docker inspect -f '{{ .NetworkSettings.Networks.kind.IPAddress }}' lznetops-splunk-1)"
echo "splunk on kind network: $ip"
bash scripts/gitops-bootstrap.sh "$ip" "$SPLUNK_HEC_TOKEN"
