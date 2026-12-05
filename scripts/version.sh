#!/bin/sh
# DESC: Print the current project version
set -eu

ROOT_DIR="$(cd "$(dirname "$0")/.." >/dev/null 2>&1 && pwd)"

if [ -f "$ROOT_DIR/VERSION.txt" ]; then
  cat "$ROOT_DIR/VERSION.txt"
else
  echo "Error: Could not find VERSION.txt" >&2
  exit 1
fi
