#!/usr/bin/env bash
# Start Splunk, the BGP lab, the log generator and the Ansible target locally.
set -euo pipefail
cd "$(dirname "$0")/.."
[ -f .env ] || cp .env.example .env
set -a; . ./.env; set +a
bash splunk/render-app.sh "$SPLUNK_HEC_TOKEN" >/dev/null
docker compose up -d
echo "waiting for Splunk to become healthy (a few minutes on first start)..."
for _ in $(seq 1 90); do
  state="$(docker inspect -f '{{.State.Health.Status}}' lznetops-splunk-1 2>/dev/null || echo none)"
  [ "$state" = healthy ] && break
  sleep 5
done
echo "splunk: $state"
[ "$state" = healthy ]
