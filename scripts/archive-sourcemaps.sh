#!/bin/sh
# DESC: Archive private build artifacts/sourcemaps and assert zero public .map files (NFR-SEC-012 / TEC-014)
set -eu

ROOT_DIR="$(cd "$(dirname "$0")/.." >/dev/null 2>&1 && pwd)"
VERSION="$(cat "${ROOT_DIR}/VERSION.txt" 2>/dev/null | tr -d ' \n' || echo "1.0.0")"
ARTIFACTS_DIR="${ROOT_DIR}/.artifacts"
ARCHIVE_PATH="${ARTIFACTS_DIR}/sourcemaps-${VERSION}.tar.gz"
WEB_PUBLIC="${ROOT_DIR}/linzer-examples-ffapp-web/public"
WEB_NEXT_CFG="${ROOT_DIR}/linzer-examples-ffapp-web/next.config.ts"

if [ -d "$WEB_PUBLIC" ]; then
  PUBLIC_MAPS="$(find "$WEB_PUBLIC" -type f -name '*.map' 2>/dev/null || true)"
  if [ -n "$PUBLIC_MAPS" ]; then
    echo "Error: Public sourcemaps detected under ${WEB_PUBLIC}:" >&2
    echo "$PUBLIC_MAPS" >&2
    exit 1
  fi
fi

if [ -f "$WEB_NEXT_CFG" ] && grep -Eq 'productionBrowserSourceMaps:[[:space:]]*true' "$WEB_NEXT_CFG"; then
  echo "Error: productionBrowserSourceMaps must not be true in ${WEB_NEXT_CFG}." >&2
  exit 1
fi

mkdir -p "$ARTIFACTS_DIR"
TMP_STAGE="$(mktemp -d)"
trap 'rm -rf "$TMP_STAGE"' EXIT

{
  echo "version=${VERSION}"
  echo "public_browser_sourcemaps=disabled"
  date -u +"archived_at=%Y-%m-%dT%H:%M:%SZ"
} > "${TMP_STAGE}/manifest.txt"

if [ -d "${ROOT_DIR}/linzer-examples-ffapp-web/.next" ]; then
  find "${ROOT_DIR}/linzer-examples-ffapp-web/.next" -type f -name '*.map' -exec cp {} "${TMP_STAGE}/" \; 2>/dev/null || true
fi

tar -czf "$ARCHIVE_PATH" -C "$TMP_STAGE" .
echo "SUCCESS: Archived private sourcemap bundle to ${ARCHIVE_PATH} and verified zero public .map files."
