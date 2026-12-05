#!/bin/sh
# DESC: Run typecheck, boundary rules, builds, and tests across all TypeScript submodules
set -eu

ROOT_DIR="$(cd "$(dirname "$0")/.." >/dev/null 2>&1 && pwd)"
cd "$ROOT_DIR"

for repo in linzer-examples-ffapp-shared linzer-examples-ffapp-bl linzer-examples-ffapp-gw linzer-examples-ffapp-desktop linzer-examples-ffapp-mobile linzer-examples-ffapp-web; do
  echo "=== Verifying ${repo} ==="
  npm --prefix "$ROOT_DIR/${repo}" run verify
done

echo "SUCCESS: All 6 TypeScript repositories verified."
