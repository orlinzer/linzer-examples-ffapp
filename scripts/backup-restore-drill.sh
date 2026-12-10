#!/bin/sh
# DESC: Encrypted PostgreSQL backup/restore drill verifying < 60s RTO (NFR-REL-005 / TEC-015)
set -eu

ROOT_DIR="$(cd "$(dirname "$0")/.." >/dev/null 2>&1 && pwd)"
COMPOSE_FILE="${ROOT_DIR}/docker-compose.yml"

PG_USER="${POSTGRES_USER:-ffapp}"
PG_DB="${POSTGRES_DB:-ffapp}"
DRILL_DB="ffapp_restore_drill"
PASSPHRASE="${BACKUP_ENCRYPTION_PASSPHRASE:-ffapp-local-backup-drill-key}"

if ! command -v docker >/dev/null 2>&1; then
  echo "Error: docker is required to run backup-restore-drill.sh." >&2
  exit 1
fi

PG_CID="$(docker compose -f "$COMPOSE_FILE" ps -q postgres || true)"
if [ -z "$PG_CID" ]; then
  echo "Error: postgres service is not running. Start the stack first with ./run.sh start." >&2
  exit 1
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

START_TS="$(date +%s)"

echo "==> Creating compressed PostgreSQL dump from database '${PG_DB}'..."
docker compose -f "$COMPOSE_FILE" exec -T postgres pg_dump -U "$PG_USER" -d "$PG_DB" --no-owner --no-privileges | gzip -c > "${TMP_DIR}/dump.sql.gz"

CIPHER_TOOL="openssl"
if command -v age >/dev/null 2>&1 && command -v age-keygen >/dev/null 2>&1; then
  CIPHER_TOOL="age"
  age-keygen -o "${TMP_DIR}/age.key" >/dev/null 2>&1
  AGE_PUB="$(sed -n 's/^# public key: //p' "${TMP_DIR}/age.key" | head -n 1)"
  age -r "$AGE_PUB" -o "${TMP_DIR}/dump.sql.gz.enc" "${TMP_DIR}/dump.sql.gz"
  age -d -i "${TMP_DIR}/age.key" -o "${TMP_DIR}/restored.sql.gz" "${TMP_DIR}/dump.sql.gz.enc"
else
  openssl enc -aes-256-cbc -pbkdf2 -salt -pass "pass:${PASSPHRASE}" -in "${TMP_DIR}/dump.sql.gz" -out "${TMP_DIR}/dump.sql.gz.enc"
  openssl enc -d -aes-256-cbc -pbkdf2 -pass "pass:${PASSPHRASE}" -in "${TMP_DIR}/dump.sql.gz.enc" -out "${TMP_DIR}/restored.sql.gz"
fi

ENC_BYTES="$(wc -c < "${TMP_DIR}/dump.sql.gz.enc" | tr -d ' ')"
echo "==> Encrypted backup (${CIPHER_TOOL}) size: ${ENC_BYTES} bytes"

echo "==> Restoring decrypted dump into scratch database '${DRILL_DB}'..."
docker compose -f "$COMPOSE_FILE" exec -T postgres psql -v ON_ERROR_STOP=1 -U "$PG_USER" -d postgres -c "DROP DATABASE IF EXISTS ${DRILL_DB};" >/dev/null
docker compose -f "$COMPOSE_FILE" exec -T postgres psql -v ON_ERROR_STOP=1 -U "$PG_USER" -d postgres -c "CREATE DATABASE ${DRILL_DB};" >/dev/null
gzip -dc "${TMP_DIR}/restored.sql.gz" | docker compose -f "$COMPOSE_FILE" exec -T postgres psql -v ON_ERROR_STOP=1 -U "$PG_USER" -d "$DRILL_DB" >/dev/null

VERIFY_SQL="SELECT (SELECT count(*) FROM users) || ',' || (SELECT count(*) FROM workspaces) || ',' || (SELECT count(*) FROM feature_flags) || ',' || (SELECT count(*) FROM audit_logs);"
SRC_COUNTS="$(docker compose -f "$COMPOSE_FILE" exec -T postgres psql -At -U "$PG_USER" -d "$PG_DB" -c "$VERIFY_SQL")"
DST_COUNTS="$(docker compose -f "$COMPOSE_FILE" exec -T postgres psql -At -U "$PG_USER" -d "$DRILL_DB" -c "$VERIFY_SQL")"

docker compose -f "$COMPOSE_FILE" exec -T postgres psql -v ON_ERROR_STOP=1 -U "$PG_USER" -d postgres -c "DROP DATABASE IF EXISTS ${DRILL_DB};" >/dev/null

END_TS="$(date +%s)"
ELAPSED="$((END_TS - START_TS))"

if [ "$SRC_COUNTS" != "$DST_COUNTS" ]; then
  echo "Error: Row count mismatch! source=${SRC_COUNTS} vs restored=${DST_COUNTS}" >&2
  exit 1
fi

if [ "$ELAPSED" -ge 60 ]; then
  echo "Error: Backup/restore RTO ${ELAPSED}s exceeded 60s target (NFR-REL-005)." >&2
  exit 1
fi

echo "SUCCESS: Encrypted (${CIPHER_TOOL}) backup/restore verified [users,workspaces,feature_flags,audit_logs]=${DST_COUNTS} in ${ELAPSED}s (< 60s RTO)."
