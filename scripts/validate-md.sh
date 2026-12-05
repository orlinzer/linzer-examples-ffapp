#!/bin/sh
# DESC: Validate Markdown formatting across project documentation
set -eu

ROOT_DIR="$(cd "$(dirname "$0")/.." >/dev/null 2>&1 && pwd)"
cd "$ROOT_DIR"

MODE="--check"
if [ "${1:-}" = "--fix" ]; then
  MODE="--write"
  shift
fi

resolve_prettier() {
  if [ -x "$ROOT_DIR/node_modules/.bin/prettier" ]; then
    echo "$ROOT_DIR/node_modules/.bin/prettier"
  elif [ -x "$ROOT_DIR/../linzer-examples-web/node_modules/.bin/prettier" ]; then
    echo "$ROOT_DIR/../linzer-examples-web/node_modules/.bin/prettier"
  elif command -v prettier >/dev/null 2>&1; then
    command -v prettier
  else
    echo ""
  fi
}

run_prettier() {
  PRETTIER_BIN=$(resolve_prettier)
  if [ -n "$PRETTIER_BIN" ]; then
    "$PRETTIER_BIN" "$MODE" "$@"
  else
    npx --yes prettier "$MODE" "$@"
  fi
}

if [ $# -gt 0 ]; then
  run_prettier "$@"
else
  run_prettier "**/*.md"
fi

echo "SUCCESS: Markdown formatting validation passed."
