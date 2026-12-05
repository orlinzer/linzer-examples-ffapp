#!/bin/sh
# DESC: Build shared TypeScript packages and Docker Compose images
set -eu

ROOT_DIR="$(cd "$(dirname "$0")/.." >/dev/null 2>&1 && pwd)"
cd "$ROOT_DIR"

npm --prefix "$ROOT_DIR/linzer-examples-ffapp-shared" run build
docker compose "$@" build
