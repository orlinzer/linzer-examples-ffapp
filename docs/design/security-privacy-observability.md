# Security, Privacy, Compliance & Observability Design — Linzer Examples Full Featured Application

This document locks the concrete security controls, cryptographic parameters, HTTP/edge security policies, Electron desktop hardening, mobile native security manifests, privacy & consent propagation architecture, OpenTelemetry observability pipelines, and disaster-recovery runbook designs for **Linzer Examples Full Featured Application** (**Linzer Hub**).

---

## 1. Identity Cryptography, Session Rotation & Abuse Controls

- **Password Hashing (`NFR-SEC-001`):** `@node-rs/argon2` using **Argon2id** with `memoryCost: 19456` (`19 MiB`), `timeCost: 2`, `parallelism: 1`, `outputLen: 32`, unique 16-byte random salt per password.
- **Breached-Password Screening (`FR-AUTH-001`):** Signup and password reset compute SHA-1 prefix (`5` hex chars) and check against local embedded compromised-password fixture (CI/offline) or k-anonymity HIBP range API (`https://api.pwnedpasswords.com/range/<prefix>` behind `ResilientHttpClient`).
- **Account Lockout & Rate Limiting (`NFR-SEC-001`, `NFR-SEC-007`):**
  - Login lockout: **`5` consecutive failures -> `15 min` lockout** (`429` with `Retry-After`), reset upon valid auth or password reset.
  - SMS OTP toll-fraud protection (`FR-AUTH-006`): Strict `libphonenumber-js` E.164 normalization, configurable country allowlist (`SMS_ALLOWED_COUNTRIES`), hard Redis caps of **`<= 3` OTPs per phone / `15 min`** and **`<= 10` per IP / hour**.
  - HTTP payload caps: Default `-gw` Fastify `bodyLimit: 1_048_576` (`1 MiB`), strict per-route overrides (`5 MiB` for CSV/JSON import preview; binary uploads bypass `-gw` and `-bl` via MinIO presigned PUT).
- **Gateway <-> Business Logic Trust Boundary (`ARC-018`):** `-gw` verifies JWT/cookies, CSRF, CORS, rate limits, webhook signatures, and client attestation at the edge, then forwards authenticated context (`X-Internal-Service-Token`, verified `X-Auth-User-Id`/`X-Auth-Tenant-Id`/`X-Auth-Role`, `traceparent`, `X-Request-Id`) to internal `-bl` (`ffapp_internal` network, `:4100`). Direct external ingress to `-bl` is blocked by Docker network isolation (and Kubernetes `NetworkPolicy` in `-deploy`).
- **Access & Refresh Token Lifecycle (`NFR-SEC-002`, `NFR-SEC-004`):**
  - **Access JWT:** Signed with **EdDSA (`Ed25519`)** via `jose` (`kid` header published in `/.well-known/jwks.json`), TTL **`15 min`** (`ACCESS_TOKEN_TTL_SEC=900`), claims `{ sub, sid, tid, role, jti, iat, exp }`.
  - **Refresh Token:** 32-byte cryptographically random opaque token stored as SHA-256 hash in `sessions`, TTL **`30 days`** (`REFRESH_TOKEN_TTL_SEC=2592000`), rotated on every refresh. Presenting an already-rotated `parent_token_hash` triggers **immediate reuse-family revocation** (`UPDATE sessions SET revoked_at = NOW(), revocation_reason = 'reuse_detected' WHERE family_id = $1`) and logs a critical security event.
  - **Key Rotation (`NFR-SEC-004`, `TEC-015`):** `infra/scripts/rotate-jwks.sh` adds new `kid` to active JWKS set, switches signing to new `kid`, keeps previous `kid` verifying for `>= 15 min` (overlap window), and supports `--break-glass` immediate revocation of all `sessions`.
- **CSRF & Strict CORS (`NFR-SEC-003`):**
  - Web auth cookies: `HttpOnly; Secure; SameSite=Lax; Path=/` (refresh cookie scoped to `Path=/api/v1/auth`).
  - State-changing Web requests validate `Origin` / `Referer` against explicit `CORS_ALLOWED_ORIGINS` allowlist AND enforce a signed `X-CSRF-Token` double-submit cookie (`__Host-csrf` on HTTPS). Non-wildcard `Access-Control-Allow-Credentials: true`.
- **Client Attestation Port (`NFR-SEC-016`):** Sensitive unauthenticated routes (`register`, `password-reset`, `sms-otp`) verify `X-Attestation-Token` via `AttestationProvider` (Cloudflare Turnstile `$0` test key in `v1`; live Turnstile + Apple App Attest + Google Play Integrity in `v2+`).

---

## 2. Web Security Headers, Per-Route CSP & Edge WAF

### 2.1 Strict HTTP Headers & Per-Route CSP Matrix (`NFR-SEC-006`, `TEC-014`)

Applied uniformly at the Nginx edge proxy and Next.js middleware (using per-request cryptographic nonces for inline SSR scripts):

| Header                      | Default Policy (All Routes)                                                                                                                                                                                                                                                                                                                               | Scoped Route Overrides                                                                                                                                                                                                                               |
| --------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `Content-Security-Policy`   | `default-src 'self'; script-src 'self' 'nonce-{NONCE}' 'strict-dynamic'; style-src 'self' 'unsafe-inline'; img-src 'self' data: blob: https://localhost:9000; connect-src 'self' wss://localhost:8443 https://localhost:9000; font-src 'self'; object-src 'none'; base-uri 'self'; form-action 'self'; frame-ancestors 'none'; upgrade-insecure-requests` | `/billing/checkout`: adds `https://js.stripe.com` to `script-src` & `frame-src`. Consent-gated free-tier ad routes (`FR-BILL-011`): adds explicit test ad host only after `advertising=true` consent. `frame-ancestors 'none'` is **never** relaxed. |
| `Strict-Transport-Security` | `max-age=63072000; includeSubDomains; preload` (on HTTPS)                                                                                                                                                                                                                                                                                                 | None                                                                                                                                                                                                                                                 |
| `X-Content-Type-Options`    | `nosniff`                                                                                                                                                                                                                                                                                                                                                 | None                                                                                                                                                                                                                                                 |
| `Referrer-Policy`           | `strict-origin-when-cross-origin`                                                                                                                                                                                                                                                                                                                         | None                                                                                                                                                                                                                                                 |
| `Permissions-Policy`        | `camera=(self), microphone=(self), geolocation=(self), payment=(self), usb=()`                                                                                                                                                                                                                                                                            | None                                                                                                                                                                                                                                                 |

### 2.2 Edge WAF, Compression & Caching (`NFR-REL-005`, `NFR-PERF-003`, `TEC-014`)

- **Stage 1 (`base`):** **Nginx `1.27-alpine`** terminates local TLS (`:8443` via `infra/nginx/certs/generate-dev-certs.sh` / `mkcert`) and reverse-proxies `/` -> Next.js (`web:3000`), `/api/*` & `/ws` -> Gateway (`gw:4000`, `proxy_buffering off` / `X-Accel-Buffering: no` for SSE).
- **Stage 6 Hardening:** Switches edge container to **`owasp/modsecurity-crs:4-nginx-alpine`** with ModSecurity OWASP Core Rule Set (`infra/nginx/modsecurity/crs-setup.conf`, blocking SQLi/XSS/path-traversal probes with `403`), **Brotli + Gzip** dynamic compression, and `Cache-Control: public, max-age=31536000, immutable` on hashed `/_next/static/*` assets.

---

## 3. Electron Desktop Security Hardening (`NFR-SEC-017`)

Every Electron `BrowserWindow` created in `linzer-examples-ffapp-desktop/src/main/window.ts` enforces non-overridable security invariants:

```typescript
// Locked BrowserWindow webPreferences (NFR-SEC-017)
webPreferences: {
  preload: path.join(__dirname, '../preload/index.js'),
  contextIsolation: true,
  sandbox: true,
  nodeIntegration: false,
  webSecurity: true,
  allowRunningInsecureContent: false,
  navigateOnDragDrop: false,
  spellcheck: true,
}
```

- **Navigation & Window Lock:** `webContents.on('will-navigate')` and `webContents.setWindowOpenHandler()` block all untrusted origins; approved external HTTPS links open explicitly via `shell.openExternal()` after strict `https:` URL validation.
- **Exhaustive Typed Preload IPC Allowlist (`window.ffappDesktop`):** Exposes **only** 7 Zod-validated channels via `contextBridge.exposeInMainWorld` (zero raw `ipcRenderer`, zero arbitrary `fs`/`child_process`/`eval`):
  1. `auth:getToken` / `auth:setToken` / `auth:clearAll` (backed by `electron.safeStorage` OS keyring).
  2. `storage:query` / `storage:mutate` / `storage:purgeAll` (scoped parameterized queries on `better-sqlite3`).
  3. `dialog:openFiles` / `dialog:saveFile` (native OS Open/Save dialogs with extension filters, `FR-UX-023`).
  4. `notify:show` (native OS notification bridged to click deep-link).
  5. `updater:check` / `updater:install` (`electron-updater` verifying SHA-512 & code signature against `$0` local static feed, `FR-SUP-009`).
  6. `deeplink:onOpen` (`linzerhub://` custom protocol handler sanitized against allowlisted route regex).
  7. `app:getInfo` (returns app version & OS string for support tickets, `FR-SUP-002`).

---

## 4. Mobile Native Security, Privacy & Store Manifests (`TEC-010`, `TEC-011`, `TEC-016`)

All native mobile security settings are generated deterministically via custom Expo Config Plugins in `linzer-examples-ffapp-mobile/plugins/`:

- **Transport Security (`NFR-SEC-008`, `TEC-016`):** Release `Info.plist` sets `NSAppTransportSecurity: { NSAllowsArbitraryLoads: false }`; Android `network_security_config.xml` sets `cleartextTrafficPermitted="false"` for release (`debug-overrides` trusts local Nginx dev CA only in debug builds).
- **Binary & Storage Hardening (`NFR-SEC-011`, `TEC-011`):** Android release builds enable `minifyEnabled true` + `shrinkResources true` (R8/ProGuard rules committed), `android:allowBackup="false"`, and Babel `transform-remove-console` stripping debug logs in release. Deep links & any embedded WebView validate origin/scheme against strict allowlist.
- **Screen Privacy (`NFR-SEC-014`):** Sensitive auth/billing/MFA screens enable `expo-screen-capture` (`FLAG_SECURE` on Android) and overlay a native privacy blur snapshot on iOS `applicationWillResignActive`.
- **Store Compliance Artifacts (`TEC-010`, `TEC-020`):** Expo Config Plugins emit `PrivacyInfo.xcprivacy` (declaring UserDefaults, file timestamp, disk space Required Reason APIs), `Info.plist` (`ITSAppUsesNonExemptEncryption: false`, `NSUserTrackingUsageDescription`, `SKAdNetworkItems`, Camera/Mic/Location/Photo rationale strings), Android `AD_ID` permissions, plus repo-committed App Privacy / Play Data Safety / IARC tables, `docs/store-review-notes.md`, and commercial renewal/ASO checklists.

---

## 5. Privacy, Consent Propagation & Data Retention (`NFR-PRV-001` – `NFR-PRV-005`)

```mermaid
flowchart LR
    Banner["Cookie Banner / ATT / Age Gate"] --> ConsentStore["@ffapp/core ConsentStore\n(essential=true, analytics=false,\nreplay=false, advertising=false)"]
    ConsentStore -->|"analytics=true"| Analytics["Product Analytics SDK\n(Dwell/Funnel Events)"]
    ConsentStore -->|"replay=true"| Replay["rrweb Recorder\n(Strict Password/PII Masking)"]
    ConsentStore -->|"advertising=true & !ad_free"| Ads["Test Ad Slot Loader\n(CLS-Reserved)"]
    ConsentStore -->|"Persisted via PUT /api/v1/consent"| Backend["Backend Consent & Audit Log"]
```

- **Zero Pre-Consent Firing (`NFR-PRV-001`, `ARC-008`):** `ConsentStore` initializes strictly opt-out (`false`) for `analytics`, `replay`, and `advertising`. Analytics, `rrweb`, and `AdProvider` loaders subscribe to `ConsentStore` and never initialize network beacons before explicit opt-in.
- **PII Scrubbing (`NFR-PRV-002`, `NFR-PRV-003`):**
  - `nestjs-pino` `redact` paths strip `req.headers.authorization`, `req.headers.cookie`, `*.password`, `*.token`, `*.secret`, `*.email`, `*.phone`, `*.cardNumber`, and `*.ssn` before serialization.
  - `rrweb` configures `maskAllInputs: true`, `blockClass: 'ff-replay-block'`, and `maskTextClass: 'ff-pii-mask'` on all user-generated/account DOM nodes.
- **Automated Retention Purge (`NFR-PRV-004`):** Daily BullMQ `retention` job (guarded by `redlock`, running under `ffapp_retention` DB role) hard-deletes:
  - Soft-deleted trash items past `30 days` (`deleted_at < NOW() - INTERVAL '30 days'`).
  - Expired `verification_tokens`, revoked `sessions` (`> 30d`), and `analytics_events`/`session_replays` (`> 90d`).
  - Soft-deleted user PII rows (`> 30d` grace window) while preserving pseudonymized `audit_logs`.
  - Expired monthly `audit_logs_YYYY_MM` partitions past the `365d` retention window via `DROP TABLE`.

---

## 6. Observability, Performance Budgets & Disaster Recovery (`NFR-OBS-*`, `NFR-PERF-*`, `NFR-REL-*`)

- **OpenTelemetry Pipeline (`NFR-OBS-001`, `--profile observability`):**
  - W3C `traceparent` generated at Nginx/Web and propagated through `@ffapp/api-client` -> `-gw` -> `-bl` -> Drizzle/`pg` -> Redis/BullMQ -> Ollama.
  - OTel Collector routes traces -> **Tempo**, structured JSON logs -> **Loki**, and RED/SLO metrics (`http_request_duration_seconds`, `http_requests_total`, `bullmq_dlq_depth`, `db_pool_active`, `ai_tokens_total`) -> **Prometheus** -> pre-provisioned **Grafana** dashboards (with alert rules for `5xx > 1%`, `p95 > 300ms`, `DLQ > 0`, `DB pool > 85%`).
- **Crash Symbolication (`NFR-OBS-002`, `TEC-017`):** Next.js and Electron Vite emit hidden source maps (`sourcemap: 'hidden'`, blocked from public HTTP routes by Nginx/Next config) archived to local OSS crash sink; Expo CI archives iOS `.dSYM` and Android `mapping.txt`.
- **AI Observability & Evals (`NFR-OBS-004`):** Every LLM call emits an OTel span carrying `ai.provider`, `ai.model`, `ai.tokens_in`, `ai.tokens_out`, `ai.latency_ms`, `ai.rag_top_score`, and `ai.refused` (with PII-scrubbed previews); CI runs deterministic `Recall@5`, MRR, and prompt-injection eval regression tests.
- **Performance Budgets (`NFR-PERF-001` – `NFR-PERF-004`):**
  - Web CWV (Lighthouse CI): `LCP <= 2.5s`, `INP <= 200ms`, `CLS <= 0.1`.
  - Mobile: cold start `<= 2.0s`, steady RSS `<= 250 MB`.
  - Base Compose stack: hard RSS ceiling `<= 2 GB` (`~1.0–1.5 GB` typical), verified by `infra/scripts/verify-base-ram.sh`.
  - Local API CRUD SLO: `p95 <= 300 ms` under 20-VU smoke load.
  - WebRTC QoS (`FR-RTC-003`, `NFR-PERF-004`): client `getStats()` samples RTT, jitter, packet loss every `5s` and logs structured QoS events; simulcast (3 layers) + automatic ICE restart on network switch.
- **Graceful Shutdown & Backup/Restore Drill (`NFR-REL-001`, `NFR-REL-003`, `TEC-015`):**
  - NestJS `app.enableShutdownHooks()` handles `SIGTERM`/`SIGINT`: `/readyz` flips to `503`, Fastify stops new connections and drains in-flight requests (`<= 15s`), BullMQ pauses workers and finishes active jobs, and Postgres/Redis pools close cleanly.
  - `infra/scripts/backup-drill.sh`: runs `pg_dump --format=custom`, encrypts with `age` (`AGE_PUBLIC_KEY`), decrypts and restores into a scratch database, verifies table row counts & audit hash chain, and asserts total restore duration `< 60s`.

---

## 7. Security, Privacy & Observability Design Specifications (`DES-SEC-001` – `DES-SEC-012`)

| Design ID         | Design Specification                                                                                                                                                                                                                                                   | Verification Check                                                                                                                | Traces (Requirements)                                                                                   |
| ----------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------- |
| **`DES-SEC-001`** | **Argon2id, HIBP Screening, Lockout & SMS Toll-Fraud Controls:** Enforces `19 MiB / t=2 / p=1` Argon2id, k-anonymity breached-password rejection, `5 -> 15 min` lockout, `libphonenumber` E.164, and `<= 3/15m` & `<= 10/h` SMS OTP caps.                              | Unit/integration tests assert lockout `429`, breached-password reject, and SMS cap enforcement.                                   | `FR-AUTH-001`, `FR-AUTH-006`, `NFR-SEC-001`, `NFR-SEC-007`                                              |
| **`DES-SEC-002`** | **EdDSA JWTs, Rotating Refresh Families, CSRF, Strict CORS & JWKS Rotation:** Configures `15 min` JWTs, `30d` refresh rotation with `family_id` revocation, `HttpOnly`/`Secure`/`SameSite=Lax` cookies, CSRF double-submit, non-wildcard CORS, and `rotate-jwks.sh`.   | Replay of rotated refresh token revokes entire session family; missing CSRF/Origin rejected with `403`.                           | `NFR-SEC-002`, `NFR-SEC-003`, `NFR-SEC-004`, `TEC-007`, `TEC-015`                                       |
| **`DES-SEC-003`** | **Boundary Schema Validation, Sanitization, SSRF Allowlists & Payload Caps:** Enforces `nestjs-zod` strict DTO parsing, parameterized Drizzle SQL, `DOMPurify` allowlist HTML sanitization, SSRF private-IP blocklist on link previews/webhooks, and `1 MiB` body cap. | Security suite tests SQLi, XSS payloads, `169.254.169.254` SSRF block, and `413` oversized body rejection.                        | `NFR-SEC-005`, `NFR-SEC-007`, `FR-UX-017`                                                               |
| **`DES-SEC-004`** | **Web Security Headers, Per-Route CSP & Nginx ModSecurity WAF:** Applies strict nonce CSP (scoped overrides for `/billing/checkout` & consent-gated ads, immutable `frame-ancestors 'none'`), HSTS, ModSecurity OWASP CRS WAF, Brotli/Gzip, and immutable caching.     | Automated header & WAF probe tests assert CSP directives, HSTS, compression, and `403` on SQLi/XSS probes.                        | `NFR-SEC-006`, `NFR-PERF-003`, `NFR-REL-005`, `TEC-014`                                                 |
| **`DES-SEC-005`** | **Hardened Electron Desktop Security Sandbox (`NFR-SEC-017`):** Locks `contextIsolation: true`, `sandbox: true`, `nodeIntegration: false`, `webSecurity: true`, blocked untrusted navigations/popups, and 7-channel Zod-validated `contextBridge` preload API.         | Automated Electron security audit verifies `webPreferences` flags and rejects unauthorized IPC/navigation attempts.               | `NFR-SEC-017`, `TEC-012`                                                                                |
| **`DES-SEC-006`** | **Mobile Transport Security, Binary Hardening, Privacy Blur & Store Manifests:** Expo Config Plugins emit release ATS/NSC, R8/ProGuard, `allowBackup=false`, log stripping, `FLAG_SECURE`/iOS blur, `PrivacyInfo.xcprivacy`, `Info.plist` keys, and `AD_ID` configs.   | CI prebuild validator checks generated plist/XML/Gradle files; Android emulator test verifies `FLAG_SECURE`.                      | `FR-COMP-002`, `NFR-SEC-008`, `NFR-SEC-011`, `NFR-SEC-014`, `TEC-010`, `TEC-011`, `TEC-016`             |
| **`DES-SEC-007`** | **Client Attestation & AI Prompt-Injection Guardrails:** Enforces `AttestationProvider` (Turnstile `$0` test key) on abuse-prone routes and strict untrusted-context framing + secret-leak filter on LLM inputs/outputs.                                               | Integration tests reject invalid attestation tokens and pass indirect prompt-injection red-team fixtures.                         | `NFR-SEC-015`, `NFR-SEC-016`                                                                            |
| **`DES-SEC-008`** | **Secret Hygiene, Supply-Chain Scanning & Encryption at Rest:** Prohibits committed secrets (`.env.example` + Gitleaks), enforces Trivy/Dependabot/lockfile CI gates, AES-256-GCM column encryption, and encrypted `age` backups.                                      | Gitleaks and Trivy CI jobs pass with zero unmitigated high/critical findings; encrypted dump verified unreadable in plaintext.    | `NFR-SEC-009`, `NFR-SEC-010`, `NFR-SEC-012`                                                             |
| **`DES-SEC-009`** | **Consent-Gated Privacy, PII Scrubbing, EXIF Strip & Retention Purge:** Enforces default-off `ConsentStore`, `nestjs-pino` PII redaction, `rrweb` input/PII masking, `sharp` EXIF removal, and scheduled `ffapp_retention` purge jobs.                                 | E2E verifies `0` pre-consent beacons; log/replay tests verify zero plaintext PII; retention job purges expired rows & partitions. | `NFR-PRV-001`, `NFR-PRV-002`, `NFR-PRV-003`, `NFR-PRV-004`, `NFR-PRV-005`                               |
| **`DES-SEC-010`** | **OpenTelemetry Traces, Prometheus/Grafana Dashboards & Crash Symbolication:** Propagates W3C `traceparent` end-to-end, provisions Grafana SLO/alert dashboards (`--profile observability`), and archives hidden source maps/dSYMs/R8 mappings.                        | Smoke test traces HTTP request across Tempo/Loki/Prometheus; HTTP test confirms source maps return `404` publicly.                | `NFR-OBS-001`, `NFR-OBS-002`, `TEC-017`                                                                 |
| **`DES-SEC-011`** | **Consent-Gated Analytics, Masked Session Replay & AI Telemetry/Evals:** Tracks typed product/dwell events and `rrweb` replays post-consent, emits AI token/latency/refusal spans, and runs deterministic RAG `Recall@5`/MRR CI evals.                                 | E2E verifies analytics & replay gating; CI eval harness enforces baseline `Recall@5` & zero injection bypasses.                   | `NFR-OBS-003`, `NFR-OBS-004`                                                                            |
| **`DES-SEC-012`** | **Performance Budgets, Graceful Shutdown & Backup/Restore Drills:** Enforces CWV (`LCP/INP/CLS`), mobile cold-start/RSS, `<= 2 GB` base RSS, `p95 <= 300ms`, WebRTC QoS stats, `SIGTERM` draining (`<= 15s`), and `< 60s` encrypted restore drill.                     | Lighthouse CI, `verify-base-ram.sh`, `SIGTERM` drain test, and `backup-drill.sh` (`< 60s`) all pass cleanly.                      | `NFR-PERF-001`, `NFR-PERF-002`, `NFR-PERF-003`, `NFR-PERF-004`, `NFR-REL-001`, `NFR-REL-003`, `TEC-015` |
