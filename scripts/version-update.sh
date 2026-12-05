#!/bin/sh
# DESC: Update the project version in VERSION.txt
set -eu

NEW_VERSION="${1:-}"

if [ -z "$NEW_VERSION" ]; then
  echo "Usage: ./run.sh version-update <new_version>" >&2
  exit 1
fi

ROOT_DIR="$(cd "$(dirname "$0")/.." >/dev/null 2>&1 && pwd)"

if [ ! -f "$ROOT_DIR/VERSION.txt" ]; then
  echo "Error: $ROOT_DIR/VERSION.txt not found!" >&2
  exit 1
fi

OLD_VERSION=$(tr -d '\r\n' < "$ROOT_DIR/VERSION.txt")
printf '%s\n' "$NEW_VERSION" > "$ROOT_DIR/VERSION.txt"
echo "Updated VERSION.txt: ${OLD_VERSION} -> ${NEW_VERSION}"
