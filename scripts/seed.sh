#!/usr/bin/env bash
# Send one seeded failed-login event to Splunk HEC. usage: seed.sh [hec-url] [token]
set -euo pipefail
cd "$(dirname "$0")/.."
[ -f .env ] && { set -a; . ./.env; set +a; }
url="${1:-http://localhost:8088/services/collector/event}"
token="${2:-${SPLUNK_HEC_TOKEN:?}}"
curl -fsS "$url" -H "Authorization: Splunk $token" \
  -d '{"event":"Failed password for invalid user root from 198.51.100.7 port 5022 ssh2","host":"seed","sourcetype":"linux_secure","index":"platform"}'
echo
