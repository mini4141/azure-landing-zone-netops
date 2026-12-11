#!/usr/bin/env bash
# Re-capture screenshots for a phase. usage: capture-proof.sh phase1|phase2
# phase1 needs dev-up.sh + kind-up.sh running; phase2 needs the cloud stack (deploy.sh) and KUBECONFIG set.
set -euo pipefail
cd "$(dirname "$0")/.."
phase="${1:?phase1|phase2}"
case "$phase" in
  phase1)
    S=proof/phase1-local/screenshots
    python tools/report_html.py "Network audit (netaudit.py)" .local/audit.html proof/phase1-local/logs/netaudit.txt
    bash scripts/shot.sh $S/01-network-audit.png html .local/audit.html
    kubectl -n argocd port-forward --address 0.0.0.0 svc/argocd-server 8081:443 >/dev/null 2>&1 & pf=$!
    sleep 5; trap 'kill $pf' EXIT
    pw=$(kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d)
    bash scripts/shot.sh $S/02-argocd.png argocd https://host.docker.internal:8081 "$pw"
    set -a; . ./.env; set +a
    bash scripts/shot.sh $S/03-splunk.png splunk http://host.docker.internal:8000 "$SPLUNK_PASSWORD" 'index=platform | stats count by source, host'
    bash scripts/shot.sh $S/04-ci.png url https://github.com/mini4141/azure-landing-zone-netops/actions ;;
  phase2)
    S=proof/phase2-cloud/screenshots
    python tools/report_html.py "Cloud network" .local/cloudnet.html proof/phase2-cloud/logs/cloud-network.txt proof/phase2-cloud/logs/cloud-audit.txt
    bash scripts/shot.sh $S/01-cloud-network.png html .local/cloudnet.html
    kubectl -n argocd port-forward --address 0.0.0.0 svc/argocd-server 8081:443 >/dev/null 2>&1 & pf=$!
    sleep 5; trap 'kill $pf' EXIT
    pw=$(kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d)
    bash scripts/shot.sh $S/02-cloud-argocd.png argocd https://host.docker.internal:8081 "$pw" ;;
esac
