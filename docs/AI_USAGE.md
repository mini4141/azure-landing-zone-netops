# AI usage

Claude Code wrote the first draft of the Terraform, Ansible role, Helm charts, scripts and tests, working from `SPECS.md`. Every layer was run for real before it was kept: `terraform validate` and `tflint`, `ansible-lint` and Ansible check and apply mode, pytest for the audit rules, `helm lint`, a BGP route check and a Splunk saved-search smoke test. The cloud stack was deployed from scripts, tested against live endpoints and destroyed; `verify-destroyed` output is in `proof/phase3-destroy/`.
