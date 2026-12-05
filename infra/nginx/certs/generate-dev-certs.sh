#!/bin/sh
set -eu

CERTS_DIR="$(cd "$(dirname "$0")" >/dev/null 2>&1 && pwd)"
CRT="${CERTS_DIR}/localhost.crt"
KEY="${CERTS_DIR}/localhost.key"

if [ -f "$CRT" ] && [ -f "$KEY" ]; then
  exit 0
fi

openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout "$KEY" \
  -out "$CRT" \
  -subj "/CN=localhost/O=Linzer Hub Local Dev" \
  -addext "subjectAltName=DNS:localhost,IP:127.0.0.1" >/dev/null 2>&1

chmod 600 "$KEY"
chmod 644 "$CRT"
echo "Generated local TLS certificates at ${CRT}"
