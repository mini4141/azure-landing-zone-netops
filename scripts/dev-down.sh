#!/usr/bin/env bash
# Stop everything this project started locally (compose project lznetops, kind cluster lznetops).
set -euo pipefail
cd "$(dirname "$0")/.."
kind delete cluster --name lznetops 2>/dev/null || true
docker compose down -v --remove-orphans
