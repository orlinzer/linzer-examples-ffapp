#!/bin/sh
# DESC: Configure Git to use repository .githooks
set -eu

ROOT_DIR="$(cd "$(dirname "$0")/.." >/dev/null 2>&1 && pwd)"
cd "$ROOT_DIR"

echo "Configuring Git hooks path (.githooks)..."
git config core.hooksPath .githooks

if [ -d ".githooks" ]; then
  HOOK_COUNT=0
  for hook in .githooks/*; do
    [ -e "$hook" ] || continue
    chmod +x "$hook"
    HOOK_COUNT=$((HOOK_COUNT + 1))
  done
  echo "Git hooks configured (${HOOK_COUNT} hook(s) marked executable)."
else
  echo "Git hooks path configured (.githooks directory can be added when hooks are created)."
fi
