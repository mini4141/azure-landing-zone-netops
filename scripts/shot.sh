#!/usr/bin/env bash
# Run tools/shots.py inside the Playwright container. usage: shot.sh <out.png> <shots.py args...>
# <out.png> is relative to the repo root; paths in args must be relative to the repo root too (mounted at /repo).
set -euo pipefail
cd "$(dirname "$0")/.."
export MSYS_NO_PATHCONV=1
out="$1"; shift
kind="$1"; shift
docker run --rm --add-host=host.docker.internal:host-gateway -v "$PWD:/repo" -w /repo \
  mcr.microsoft.com/playwright/python:v1.49.1-noble bash -c 'pip install -q playwright==1.49.1 >/dev/null 2>&1 && python tools/shots.py "$@"' _ "$kind" "/repo/$out" "$@"
