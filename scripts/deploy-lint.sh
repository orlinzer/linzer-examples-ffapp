#!/bin/sh
# DESC: Validate Kubernetes Helm 3 umbrella chart via helm lint and kubeconform
set -eu

ROOT_DIR="$(cd "$(dirname "$0")/.." >/dev/null 2>&1 && pwd)"
DEPLOY_DIR="$ROOT_DIR/linzer-examples-ffapp-deploy"

if command -v helm >/dev/null 2>&1 && command -v kubeconform >/dev/null 2>&1; then
  helm lint --strict "$DEPLOY_DIR"
  helm template linzer-hub "$DEPLOY_DIR" -f "$DEPLOY_DIR/values-local-k3s.yaml" | kubeconform -strict -ignore-missing-schemas -summary
  helm template linzer-hub "$DEPLOY_DIR" -f "$DEPLOY_DIR/values-prod.yaml" | kubeconform -strict -ignore-missing-schemas -summary
else
  docker run --rm -v "$DEPLOY_DIR:/chart:ro" -w /chart alpine/helm:3.17.1 lint --strict .
  docker run --rm -v "$DEPLOY_DIR:/chart:ro" -w /chart alpine/helm:3.17.1 template linzer-hub . -f values-local-k3s.yaml \
    | docker run --rm -i ghcr.io/yannh/kubeconform:v0.6.7 -strict -ignore-missing-schemas -summary
  docker run --rm -v "$DEPLOY_DIR:/chart:ro" -w /chart alpine/helm:3.17.1 template linzer-hub . -f values-prod.yaml \
    | docker run --rm -i ghcr.io/yannh/kubeconform:v0.6.7 -strict -ignore-missing-schemas -summary
fi

echo "SUCCESS: Helm chart and Kubernetes manifests validated."
