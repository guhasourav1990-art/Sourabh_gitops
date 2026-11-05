#!/usr/bin/env bash
# Renders every overlay and scans the result. Needs: kubectl (for kustomize), checkov.
set -euo pipefail
cd "$(dirname "$0")/.."

out="$(mktemp -d)"
for env in dev stage prod; do
  echo "== render overlay $env"
  kubectl kustomize "overlays/$env" > "$out/$env.yaml"
done

echo "== checkov on rendered manifests"
checkov -d "$out" --framework kubernetes --quiet --compact
rm -rf "$out"
echo "ALL CHECKS PASSED"
