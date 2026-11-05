#!/usr/bin/env bash
# Runs the dev overlay on a throwaway local cluster. Needs Docker running, plus kind and kubectl.
# Usage: scripts/local-demo.sh up | down
set -euo pipefail
cd "$(dirname "$0")/.."

cluster="gitops-demo"

case "${1:-up}" in
  up)
    kind create cluster --name "$cluster"
    kubectl apply -k overlays/dev
    kubectl -n sample-dev rollout status deploy/sample-app --timeout=120s
    kubectl -n sample-dev get pods
    echo "Try: kubectl -n sample-dev port-forward svc/sample-app 8080:80  (then open http://localhost:8080)"
    ;;
  down)
    kind delete cluster --name "$cluster"
    ;;
  *) echo "usage: $0 up|down"; exit 2 ;;
esac
