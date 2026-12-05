#!/bin/sh
# DESC: Measure live base Compose container RSS memory and enforce <= 2048 MiB
set -eu

ROOT_DIR="$(cd "$(dirname "$0")/.." >/dev/null 2>&1 && pwd)"
cd "$ROOT_DIR"

IDS=$(docker compose ps -q)
if [ -z "$IDS" ]; then
  echo "Error: No running containers found in linzer-ffapp." >&2
  exit 1
fi

# shellcheck disable=SC2086
STATS=$(docker stats --no-stream --format "{{.Name}}|{{.MemUsage}}" $IDS)
printf "%s\n" "$STATS"

TOTAL_MIB=$(printf "%s\n" "$STATS" | awk -F'|' '
{
  split($2, parts, " / ");
  val = parts[1];
  if (val ~ /GiB$/) { gsub(/GiB$/, "", val); sum += val * 1024; }
  else if (val ~ /MiB$/) { gsub(/MiB$/, "", val); sum += val; }
  else if (val ~ /KiB$/) { gsub(/KiB$/, "", val); sum += val / 1024; }
  else if (val ~ /B$/) { gsub(/B$/, "", val); sum += val / 1048576; }
}
END { printf "%.2f", sum }
')

echo "Total live base RSS: ${TOTAL_MIB} MiB (limit: 2048 MiB)"
OVER=$(awk -v t="$TOTAL_MIB" 'BEGIN { print (t > 2048) ? "1" : "0" }')
if [ "$OVER" = "1" ]; then
  echo "FAIL: Base stack RSS exceeded 2048 MiB budget." >&2
  exit 1
fi
echo "SUCCESS: Base stack RSS fits inside <= 2 GB budget."
