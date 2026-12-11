#!/usr/bin/env bash
[ -n "${BASH_VERSION:-}" ] || exec bash "$0" "$@"
# Runs ON the jump VM through `az vm run-command` (no SSH). Positional args: KEY_VAULT SPLUNK_PASSWORD.
# deploy.sh prepends SPLUNK_TGZ_B64 and ANSIBLE_TGZ_B64 variables.
set -euo pipefail
KV="$1"; SPLUNK_PW="$2"
cloud-init status --wait >/dev/null 2>&1 || true
echo "== read the HEC token from Key Vault with the VM managed identity =="
tok=""
for _ in $(seq 1 60); do
  at="$(curl -sf -H Metadata:true 'http://169.254.169.254/metadata/identity/oauth2/token?api-version=2018-02-01&resource=https://vault.azure.net' | python3 -c 'import sys,json;print(json.load(sys.stdin)["access_token"])' || true)"
  if [ -n "$at" ]; then
    tok="$(curl -sf -H "Authorization: Bearer $at" "https://${KV}.vault.azure.net/secrets/splunk-hec-token?api-version=7.4" | python3 -c 'import sys,json;print(json.load(sys.stdin)["value"])' || true)"
  fi
  [ -n "$tok" ] && break
  sleep 10
done
[ -n "$tok" ] || { echo "could not read the secret"; exit 1; }
echo "secret read OK (length ${#tok})"

echo "== start Splunk =="
mkdir -p /opt/lz/splunk-app /opt/lz/ansible
echo "$SPLUNK_TGZ_B64" | base64 -d | tar -xz -C /opt/lz/splunk-app
sed "s/__HEC_TOKEN__/${tok}/" /opt/lz/splunk-app/default/inputs.conf.tpl > /opt/lz/splunk-app/default/inputs.conf
rm /opt/lz/splunk-app/default/inputs.conf.tpl
chmod -R a+rwX /opt/lz/splunk-app
docker rm -f splunk >/dev/null 2>&1 || true
docker run -d --name splunk --restart unless-stopped -p 8000:8000 -p 8088:8088 -p 8089:8089 -p 9997:9997 \
  -e SPLUNK_START_ARGS=--accept-license -e "SPLUNK_PASSWORD=${SPLUNK_PW}" \
  -v /opt/lz/splunk-app:/opt/splunk/etc/apps/lz_platform splunk/splunk:9.3.2 >/dev/null
for _ in $(seq 1 120); do
  [ "$(docker inspect -f '{{.State.Health.Status}}' splunk)" = healthy ] && break
  sleep 5
done
docker inspect -f 'splunk health: {{.State.Health.Status}}' splunk

echo "== ansible check mode =="
echo "$ANSIBLE_TGZ_B64" | base64 -d | tar -xz -C /opt/lz/ansible
cd /opt/lz/ansible
ANSIBLE_CONFIG=/opt/lz/ansible/ansible.cfg ansible-playbook site.yml --check -e hardening_splunk_receiver=127.0.0.1:9997
echo "== ansible apply =="
ANSIBLE_CONFIG=/opt/lz/ansible/ansible.cfg ansible-playbook site.yml -e hardening_splunk_receiver=127.0.0.1:9997
id opsadmin; cat /etc/ssh/sshd_config.d/10-hardening.conf; ls /opt/splunkforwarder/bin/splunk

echo "== seed a failed login and run the saved search =="
curl -fsS http://localhost:8088/services/collector/event -H "Authorization: Splunk ${tok}" \
  -d '{"event":"Failed password for invalid user root from 198.51.100.7 port 5022 ssh2","host":"jump-vm","sourcetype":"linux_secure","index":"platform"}'
echo
sleep 10
curl -ksS -u "admin:${SPLUNK_PW}" https://localhost:8089/servicesNS/nobody/lz_platform/search/jobs/export \
  -d search='| savedsearch failed_logins' -d output_mode=csv
