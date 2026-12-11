#!/usr/bin/env bash
# Run the saved search failed_logins through the Splunk REST API and print the result.
# usage: splunk-search.sh [mgmt-url] [password]
set -euo pipefail
cd "$(dirname "$0")/.."
[ -f .env ] && { set -a; . ./.env; set +a; }
url="${1:-https://localhost:8089}"
pw="${2:-${SPLUNK_PASSWORD:?}}"
curl -ksS -u "admin:$pw" "$url/servicesNS/nobody/lz_platform/search/jobs/export" \
  -d search='| savedsearch failed_logins' -d output_mode=csv
