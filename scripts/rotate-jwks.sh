#!/usr/bin/env sh
# Trigger break-glass Ed25519 JWKS key rotation inside linzer-ffapp-bl-1 (TEC-015)
set -eu

ROOT_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
TOKEN="${INTERNAL_SERVICE_TOKEN:-linzer-ffapp-internal-dev-token-change-me}"

if [ -f "$ROOT_DIR/.env" ]; then
  ENV_TOKEN=$(grep -E '^INTERNAL_SERVICE_TOKEN=' "$ROOT_DIR/.env" | tail -n 1 | cut -d= -f2- | tr -d '"' || true)
  if [ -n "$ENV_TOKEN" ]; then
    TOKEN="$ENV_TOKEN"
  fi
fi

docker compose -f "$ROOT_DIR/docker-compose.yml" exec -T bl node -e "
fetch('http://127.0.0.1:4100/internal/v1/jwks/rotate', {
  method: 'POST',
  headers: { 'x-internal-service-token': '$TOKEN', 'content-type': 'application/json' },
  body: '{}'
}).then(async (r) => {
  const txt = await r.text();
  if (!r.ok) {
    console.error(txt);
    process.exit(1);
  }
  console.log(txt);
});
"
