# Break-Glass Cryptographic Key Rotation Runbook (`TEC-015`)

This operational runbook covers emergency and scheduled key rotation procedures for **Linzer Hub** (`linzer-examples-ffapp`).

## 1. Ed25519 Access Token JWKS Rotation

Business Logic (`linzer-examples-ffapp-bl`) signs short-lived `15m` EdDSA (`Ed25519`) JWTs and publishes active verification keys at `/.well-known/jwks.json` (proxied by `-gw` with a bounded cache).

To trigger an immediate break-glass JWKS rotation against the running Docker Compose stack:

```sh
./scripts/rotate-jwks.sh
```

What `rotate-jwks.sh` performs:

1. Reads `INTERNAL_SERVICE_TOKEN` from `.env` (or the default local dev token).
2. Calls `POST /internal/v1/jwks/rotate` directly inside `linzer-ffapp-bl-1`.
3. Prints the newly active `kid` added to the JWKS set while keeping the previous `kid` during the overlap TTL window so active `15m` access tokens do not abruptly fail.

## 2. Emergency Secret Compromise Checklist

If `INTERNAL_SERVICE_TOKEN`, `AUDIT_HMAC_SECRET`, `INBOUND_WEBHOOK_SECRET`, or `APP_ENCRYPTION_KEY_V1` is exposed:

1. Rotate the secret in `.env` / Kubernetes Secrets / KMS and redeploy (`./run.sh restart`).
2. Rotate Ed25519 JWKS via `./scripts/rotate-jwks.sh` and revoke all active user sessions in PostgreSQL (`UPDATE sessions SET revoked_at = now(), revocation_reason = 'emergency_rotation' WHERE revoked_at IS NULL;`).
3. Verify `/.well-known/jwks.json` serves the updated `kid`.
4. Confirm Gitleaks CI passes (`NFR-SEC-009`) after auditing repository history.
