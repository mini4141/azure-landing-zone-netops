#!/usr/bin/env bash
[ -n "${BASH_VERSION:-}" ] || exec bash "$0" "$@"
# Runs ON the jump VM: saved search plus where the events came from. Positional arg: SPLUNK_PASSWORD.
set -euo pipefail
PW="$1"
echo "== saved search failed_logins =="
curl -ksS -u "admin:${PW}" https://localhost:8089/servicesNS/nobody/lz_platform/search/jobs/export \
  -d search='| savedsearch failed_logins' -d output_mode=csv
echo "== events by source (AKS logs arrive as source=fluent-bit) =="
curl -ksS -u "admin:${PW}" https://localhost:8089/services/search/jobs/export \
  -d search='search index=platform | stats count by source, host' -d output_mode=csv
echo "== sample cluster events =="
curl -ksS -u "admin:${PW}" https://localhost:8089/services/search/jobs/export \
  -d search='search index=platform source=fluent-bit | head 3 | table _time source log' -d output_mode=csv
