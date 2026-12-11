#!/usr/bin/env bash
# Passes when the saved search failed_logins returns a non-zero count.
set -euo pipefail
cd "$(dirname "$0")/.."
for _ in $(seq 1 30); do
  out="$(bash scripts/splunk-search.sh "$@" 2>/dev/null || true)"
  if grep -Eq '"?[1-9][0-9]*"?$' <<<"$(tail -n +2 <<<"$out")"; then
    echo "$out"
    echo "PASS: saved search failed_logins returned events"
    exit 0
  fi
  sleep 5
done
echo "FAIL: failed_logins returned nothing" >&2
echo "$out" >&2
exit 1
