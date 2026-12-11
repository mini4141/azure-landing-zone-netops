#!/usr/bin/env bash
# Run the hardening playbook inside the local target container: check mode, then apply.
set -euo pipefail
cd "$(dirname "$0")/.."
t=lznetops-target-1
export MSYS_NO_PATHCONV=1
docker exec "$t" bash -c 'apt-get update -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq ansible-core python3-apt openssh-server sudo >/dev/null'
docker exec "$t" rm -rf /work
docker cp ansible "$t:/work"
docker exec -w /work "$t" bash -c 'ansible-galaxy collection list >/dev/null 2>&1; echo "== CHECK MODE =="; ansible-playbook site.yml --check -e hardening_splunk_receiver=splunk:9997'
docker exec -w /work "$t" bash -c 'echo "== APPLY =="; ansible-playbook site.yml -e hardening_splunk_receiver=splunk:9997'
docker exec "$t" bash -c 'echo "== RESULT =="; id opsadmin; cat /etc/ssh/sshd_config.d/10-hardening.conf; cat /etc/audit/rules.d/lz.rules; ls /opt/splunkforwarder/bin/splunk; cat /opt/splunkforwarder/etc/system/local/outputs.conf'
