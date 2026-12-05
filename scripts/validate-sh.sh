#!/bin/sh
# DESC: Validate POSIX shell syntax and lint project shell scripts
set -eu

ROOT_DIR="$(cd "$(dirname "$0")/.." >/dev/null 2>&1 && pwd)"
cd "$ROOT_DIR"

HAS_SHELLCHECK=0
if command -v shellcheck >/dev/null 2>&1; then
  HAS_SHELLCHECK=1
fi

validate_file() {
  target="$1"
  sh -n "$target"
  if [ "$HAS_SHELLCHECK" -eq 1 ]; then
    shellcheck "$target"
  fi
}

COUNT=0
if [ $# -gt 0 ]; then
  for file in "$@"; do
    validate_file "$file"
    COUNT=$((COUNT + 1))
  done
else
  if [ -f "$ROOT_DIR/run.sh" ]; then
    validate_file "$ROOT_DIR/run.sh"
    COUNT=$((COUNT + 1))
  fi
  for script in "$ROOT_DIR"/scripts/*.sh; do
    [ -e "$script" ] || continue
    validate_file "$script"
    COUNT=$((COUNT + 1))
  done
fi

if [ "$HAS_SHELLCHECK" -eq 0 ]; then
  echo "Note: shellcheck not installed locally; POSIX 'sh -n' syntax check passed on ${COUNT} script(s)."
else
  echo "SUCCESS: POSIX 'sh -n' and shellcheck passed on ${COUNT} script(s)."
fi
