#!/usr/bin/env bash
# Renders every service overlay and scans the result. Needs: kubectl (for kustomize), checkov.
# The hub generates one Application per products/<product>/<service>/overlays/<env>; this checks exactly those folders.
set -euo pipefail
cd "$(dirname "$0")/.."

out="$(mktemp -d)"
count=0
for overlay in products/*/*/overlays/dev products/*/*/overlays/stage products/*/*/overlays/prod; do
  [[ -d "$overlay" ]] || continue
  name="$(echo "$overlay" | tr '/' '_')"
  echo "== render $overlay"
  kubectl kustomize "$overlay" > "$out/$name.yaml"
  # Products may not create cluster-scoped objects: the hub creates the namespace (argocd-platform, managedNamespaceMetadata).
  if grep -qE '^kind: (Namespace|ClusterRole|ClusterRoleBinding|CustomResourceDefinition)$' "$out/$name.yaml"; then
    echo "cluster-scoped resource in $overlay: the platform owns these" >&2; exit 1
  fi
  # Every image must be pinned by digest, never by tag.
  if grep -E '^\s*image:' "$out/$name.yaml" | grep -vq '@sha256:'; then
    echo "image without a digest in $overlay" >&2; exit 1
  fi
  count=$((count + 1))
done
[[ "$count" -gt 0 ]] || { echo "no overlays found" >&2; exit 1; }

echo "== local demo overlay renders (not scanned: it uses a tag on purpose)"
for overlay in products/*/*/overlays/local; do [[ -d "$overlay" ]] && kubectl kustomize "$overlay" >/dev/null; done

echo "== checkov on rendered manifests"
checkov -d "$out" --framework kubernetes --quiet --compact
rm -rf "$out"
echo "ALL CHECKS PASSED ($count overlays)"
