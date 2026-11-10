#!/usr/bin/env bash
# Runs the local overlay of the sample service on a throwaway cluster. Needs Docker running, plus kind and kubectl.
# Usage: scripts/local-demo.sh up | down
set -euo pipefail
cd "$(dirname "$0")/.."

cluster="gitops-demo"
overlay="products/orders/api/overlays/local"

case "${1:-up}" in
  up)
    kind create cluster --name "$cluster"
    kubectl apply -k "$overlay"
    kubectl -n orders rollout status deploy/api --timeout=120s
    kubectl -n orders get pods
    echo "Try: kubectl -n orders port-forward svc/api 8080:80  (then open http://localhost:8080)"
    ;;
  down)
    kind delete cluster --name "$cluster"
    ;;
  *) echo "usage: $0 up|down"; exit 2 ;;
esac
