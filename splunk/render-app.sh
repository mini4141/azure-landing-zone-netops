#!/usr/bin/env bash
# Render the Splunk app into .local/splunk-app with the HEC token filled in.
# usage: render-app.sh <token> [out-dir]
set -euo pipefail
cd "$(dirname "$0")/.."
token="${1:?hec token}"
out="${2:-.local/splunk-app}"
rm -rf "$out"
mkdir -p "$out"
cp -r splunk/lz_platform/default "$out/default"
sed "s/__HEC_TOKEN__/${token}/" splunk/lz_platform/default/inputs.conf.tpl > "$out/default/inputs.conf"
rm "$out/default/inputs.conf.tpl"
echo "$out"
