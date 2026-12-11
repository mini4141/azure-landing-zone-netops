#!/usr/bin/env bash
# Every local layer. Output goes to proof/phase1-local/tests/ when OUT is set.
set -euo pipefail
cd "$(dirname "$0")/.."
out="${OUT:-.local/tests}"
mkdir -p "$out"
py=python
[ -x .venv/Scripts/python ] && py=.venv/Scripts/python
[ -x .venv/bin/python ] && py=.venv/bin/python
echo "== static ==";  bash scripts/lint.sh 2>&1 | tee "$out/lint.log"
echo "== pytest ==";  "$py" -m pytest -q --junitxml="$out/pytest-junit.xml" tests 2>&1 | tee "$out/pytest.log"
echo "== BGP ==";     bash lab/frr/check-bgp.sh 2>&1 | tee "$out/bgp.log"
echo "== splunk ==";  bash scripts/smoke-splunk.sh 2>&1 | tee "$out/splunk-smoke.log"
echo "ALL GREEN"
