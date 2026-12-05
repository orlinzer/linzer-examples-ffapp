#!/bin/sh
# DESC: Apply PostgreSQL migrations and run idempotent 6-persona seed in -bl
set -eu

ROOT_DIR="$(cd "$(dirname "$0")/.." >/dev/null 2>&1 && pwd)"
cd "$ROOT_DIR"

docker compose exec -T bl sh -c "npx tsx scripts/migrate.ts && npx tsx scripts/seed.ts"
