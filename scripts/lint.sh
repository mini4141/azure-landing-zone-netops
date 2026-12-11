#!/usr/bin/env bash
# Static layers: terraform fmt/validate, tflint, ansible-lint (container), helm lint.
set -euo pipefail
cd "$(dirname "$0")/.."
export MSYS_NO_PATHCONV=1
(cd infra && terraform fmt -check -recursive && terraform init -backend=false -input=false >/dev/null && terraform validate && tflint --config .tflint.hcl)
helm lint charts/sample-web gitops/apps
docker run --rm -v "$PWD/ansible:/work" -w /work python:3.12-slim bash -c \
  'pip install -q "ansible-core<2.18" ansible-lint==24.12.2 >/dev/null 2>&1 && ansible-lint -c .ansible-lint site.yml'
