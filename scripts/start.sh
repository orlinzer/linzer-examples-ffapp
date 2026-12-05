#!/bin/sh
# DESC: Generate dev TLS certs and start the Docker Compose stack
set -eu

ROOT_DIR="$(cd "$(dirname "$0")/.." >/dev/null 2>&1 && pwd)"
cd "$ROOT_DIR"

sh "$ROOT_DIR/infra/nginx/certs/generate-dev-certs.sh"
docker compose "$@" up -d --build --wait
