#!/usr/bin/env bash
# Passes when router B learned 10.1.1.0/24 from router A via BGP.
set -euo pipefail
b="${1:-lznetops-frr-b-1}"
for _ in $(seq 1 30); do
  out="$(MSYS_NO_PATHCONV=1 docker exec "$b" vtysh -c 'show ip route bgp' 2>/dev/null || true)"
  if grep -q '10.1.1.0/24' <<<"$out"; then
    MSYS_NO_PATHCONV=1 docker exec "$b" vtysh -c 'show ip bgp summary' -c 'show ip route bgp'
    echo "PASS: router B learned 10.1.1.0/24 from router A"
    exit 0
  fi
  sleep 2
done
echo "FAIL: route not learned" >&2
exit 1
