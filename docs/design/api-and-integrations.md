# API, Realtime & Integrations Design — Linzer Examples Full Featured Application

This document specifies every HTTP REST endpoint, RFC 9457 error contract, real-time WebSocket/SSE protocol across **Gateway (`linzer-examples-ffapp-gw`)** and **Business Logic (`linzer-examples-ffapp-bl`)**, asynchronous media pipeline, billing entitlement state machine, AI/RAG tool-calling firewall protocol, WebRTC signaling flow, and outbound resilience policy for **Linzer Examples Full Featured Application** (**Linzer Hub**).

---

## 1. Global API Contract Conventions

- **Base Prefix & Versioning:** All public application endpoints are terminated by **Gateway (`-gw`, `:4000`)** under `/api/v1/*` and forwarded to **Business Logic (`-bl`, internal `:4100`)** over typed `@ffapp/contracts` `/internal/v1/*` HTTP/1.1 keep-alive routes (`ARC-018`). Deprecated endpoints emit `Deprecation: true` and `Sunset: <HTTP-date>` headers (`TEC-005`, `NFR-REL-004`).
- **OpenAPI 3.1 Single Source of Truth:** Gateway (`-gw`) NestJS controllers use `@ffapp/contracts` `nestjs-zod` DTOs + `@nestjs/swagger` to emit `/api/v1/openapi.json` (and committed `openapi.json` snapshot), driving `openapi-typescript` + `openapi-fetch` generation into `@ffapp/api-client` (`ARC-003`).
- **Unified RFC 9457 Problem Details (`application/problem+json`):** Both `-bl` internal error responses and the global `-gw` NestJS exception filter serialize all `4xx`/`5xx` errors identically:
  ```json
  {
    "type": "https://linzerhub.local/errors/validation-failed",
    "title": "Validation Failed",
    "status": 422,
    "detail": "One or more request fields failed schema validation.",
    "error_code": "VALIDATION_ERROR",
    "trace_id": "4bf92f3577b34da6a3ce929d0e0e4736",
    "field_errors": [{ "field": "email", "message": "Invalid email format" }]
  }
  ```
- **Standard Error Codes:** `UNAUTHORIZED` (`401`), `FORBIDDEN` (`403`), `LEGAL_REACCEPTANCE_REQUIRED` (`451`/`403`), `UPGRADE_REQUIRED` (`426` min-version gate), `NOT_FOUND` (`404`), `PRECONDITION_FAILED` (`412` stale `ETag`), `CONFLICT` (`409`), `PAYLOAD_TOO_LARGE` (`413`), `VALIDATION_ERROR` (`422`), `RATE_LIMITED` (`429` + `Retry-After`), `QUOTA_EXCEEDED` (`402`/`403`), `MAINTENANCE_MODE` (`503`), `INTERNAL_ERROR` (`500`).
- **Cursor Pagination Envelope:** `?cursor=<base64url(updated_at,id)>&limit=25` (max `100`) returning `{ data: T[], page: { next_cursor: string | null, has_more: boolean } }`.
- **Optimistic Concurrency & Idempotency:** Mutable resources return `ETag: "v<version>"` and enforce `If-Match` (`412` on mismatch, `FR-UX-020`). All create/state-mutating endpoints honor `Idempotency-Key` (`UUID`, `24h` Redis replay window, `FR-UX-005`).

---

## 2. Complete REST Endpoint Catalog

### 2.1 Auth, Sessions & Account Lifecycle

| Method & Path                                                                                                                             | Purpose                                                                                                                                                  |
| ----------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `POST /api/v1/auth/register`, `POST /api/v1/auth/login`, `POST /api/v1/auth/refresh`, `POST /api/v1/auth/logout`                          | Argon2id register/login (HIBP check, lockout), rotating refresh token with reuse-family revocation, session logout (`FR-AUTH-001`, `NFR-SEC-001/002`).   |
| `POST /api/v1/auth/guest`, `POST /api/v1/auth/guest/migrate`                                                                              | Anonymous guest token issuance and transactional migration to full account (`FR-AUTH-007`).                                                              |
| `GET /api/v1/auth/oauth/:provider/start`, `GET /api/v1/auth/oauth/:provider/callback`                                                     | PKCE + signed `state` + validated `redirect_to` OAuth/OIDC (`google`, `github`, `apple`, dev `mock_oidc`) (`FR-AUTH-002`, `FR-AUTH-009`, `FR-AUTH-010`). |
| `POST /api/v1/auth/mfa/totp/setup\|verify\|disable`, `POST /api/v1/auth/mfa/recovery/regenerate`                                          | RFC 6238 TOTP & single-use hashed recovery codes (`FR-AUTH-004`).                                                                                        |
| `POST /api/v1/auth/passkeys/register/options\|verify`, `POST /api/v1/auth/passkeys/login/options\|verify`                                 | WebAuthn Passkeys (`@simplewebauthn/server`, `FR-AUTH-004`).                                                                                             |
| `POST /api/v1/auth/verify-email`, `POST /api/v1/auth/password-reset/request\|confirm`, `POST /api/v1/auth/sms-otp/request\|verify`        | Expiring verification/reset tokens (invalidates sessions on reset) & E.164/toll-fraud-capped SMS OTP (`FR-AUTH-006`, `FR-ACCT-003`).                     |
| `GET /api/v1/me`, `PATCH /api/v1/me`, `GET /api/v1/me/sessions`, `DELETE /api/v1/me/sessions/:id\|all`                                    | Profile, regional preferences (`FR-UX-027`), active session list & remote revocation (`FR-ACCT-001`, `FR-ACCT-002`).                                     |
| `GET/POST/DELETE /api/v1/me/identities`, `POST /api/v1/me/export`, `DELETE /api/v1/me` (+ public `POST /api/v1/account-deletion/request`) | Linked OAuth accounts (prevents unlinking sole method), async GDPR JSON/CSV export, in-app & public-web deletion (`FR-ACCT-004`–`007`).                  |

### 2.2 Workspaces, Core Domain (`Linzer Hub`), Media & Real-Time

| Method & Path                                                                                                                                | Purpose                                                                                                                                                 |
| -------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `GET/POST /api/v1/workspaces`, `PATCH /api/v1/workspaces/:wid`, `POST /api/v1/workspaces/:wid/invites`, `POST /api/v1/invites/:token/accept` | Multi-tenant workspace CRUD, role management, expiring invites (`FR-TEN-001`).                                                                          |
| `GET/POST /api/v1/workspaces/:wid/items`, `GET/PATCH/DELETE /api/v1/workspaces/:wid/items/:id`                                               | Cursor-paginated items with `ETag`/`If-Match`, visibility scopes, Markdown + DOMPurify, soft-delete to trash (`FR-UX-005`, `011`, `017`, `019`, `020`). |
| `GET /api/v1/workspaces/:wid/trash`, `POST /api/v1/workspaces/:wid/items/:id/restore`, `DELETE /api/v1/workspaces/:wid/trash`                | Recycle bin listing, restore, and manual Empty Trash (`FR-UX-011`).                                                                                     |
| `GET /api/v1/workspaces/:wid/search`, `GET/POST/DELETE /api/v1/workspaces/:wid/saved-searches`                                               | Postgres `tsvector` FTS, debounced autocomplete, faceted filters, PostGIS radius search (`FR-UX-006`, `FR-UX-013`).                                     |
| `GET/POST/PATCH/DELETE /api/v1/workspaces/:wid/items/:id/comments`, `POST .../reactions`, `GET .../activity`                                 | Threaded comments, emoji reactions, chronological item activity stream (`FR-UX-024`).                                                                   |
| `POST /api/v1/workspaces/:wid/media/presign`, `POST .../media/:id/complete`, `GET .../media/:id/download`                                    | Presigned MinIO PUT, post-upload quarantine processing (EXIF/BlurHash/AV scan), presigned GET (`FR-UX-003`, `FR-UX-004`).                               |
| `POST /api/v1/workspaces/:wid/imports`, `GET /api/v1/jobs/:id`, `GET /api/v1/workspaces/:wid/items/:id/pdf`, `GET .../calendar.ics`          | Async CSV/JSON import with progress, server-side localized PDF export, RFC 5545 `.ics` / RRULE export (`FR-UX-010`, `012`, `014`).                      |
| `POST/DELETE /api/v1/users/:uid/follow`, `POST/DELETE /api/v1/users/:uid/block`, `GET /api/v1/public/workspaces/:slug`                       | Social graph follows/blocks & unauthenticated public hub feed for Next.js SSR/SEO (`FR-UX-019`, `FR-SUP-001`, `ARC-014`).                               |

### 2.3 Compliance, Monetization, Notifications, Admin, AI & WebRTC

| Method & Path                                                                                                                                                                               | Purpose                                                                                                                                            |
| ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------- |
| `GET/PUT /api/v1/consent`, `GET /api/v1/legal/current`, `POST /api/v1/legal/accept`, `GET /api/v1/licenses`                                                                                 | Granular cookie/tracking consent, legal policy version re-acceptance gate, OSS/SBOM license manifest (`FR-COMP-001`, `003`–`006`).                 |
| `GET /api/v1/billing/plans`, `POST /api/v1/workspaces/:wid/billing/checkout\|portal\|promo`, `GET .../entitlements`, `GET .../usage`                                                        | Dynamic catalog, Stripe/portal checkout, promo/referral attribution, unified entitlements & usage meters (`FR-BILL-001`–`010`).                    |
| `POST /api/v1/webhooks/stripe\|apple\|google-play\|email-bounce`, `POST /api/v1/ads/ssv`                                                                                                    | Signature-verified, deduplicated inbound provider webhooks & signed rewarded-ad SSV (`NFR-SEC-013`, `FR-BILL-012`, `TEC-009`).                     |
| `GET/PATCH /api/v1/notifications`, `POST /api/v1/notifications/read-all`, `GET/PUT /api/v1/notifications/preferences`, `POST/DELETE /api/v1/push-tokens`, `POST /api/v1/unsubscribe/:token` | In-app notification center, unread badge count, quiet hours, APNs/FCM/VAPID token lifecycle, RFC 8058 one-click unsubscribe (`FR-NOTF-001`–`004`). |
| `GET/POST/DELETE /api/v1/workspaces/:wid/api-keys`, `GET/POST/PATCH/DELETE /api/v1/workspaces/:wid/webhooks`                                                                                | Scoped revocable API keys & HMAC-SHA256 outbound webhooks (`FR-TEN-004`).                                                                          |
| `POST /api/v1/reports`, `POST /api/v1/support/tickets`, `GET /api/v1/faq`, `GET /api/v1/status`, `GET /api/v1/config`, `GET /api/v1/changelog`                                              | UGC reporting, support form, FAQ search, live health status page, remote config/flags/min-version, What's New (`FR-SUP-001`–`006`, `FR-UX-002`).   |
| `GET/POST /api/v1/admin/{users,workspaces,audit-logs,moderation,dlq,flags,replays}`                                                                                                         | System-admin console endpoints activated progressively across Stages 3, 4, and 6 (`FR-TEN-002`, `FR-TEN-003`).                                     |
| `POST /api/v1/workspaces/:wid/ai/chat` (SSE), `GET/DELETE .../ai/threads`, `POST .../ai/approvals/:id`, `POST .../ai/messages/:id/feedback`                                                 | Streaming RAG chat with citations/provenance, HITL write approvals, history deletion, thumbs feedback (`FR-AI-001`–`006`).                         |
| `POST /api/v1/workspaces/:wid/rtc/rooms`, `POST .../rtc/rooms/:id/token`, `POST .../rtc/rooms/:id/recording-consent`                                                                        | LiveKit SFU room join tokens, ephemeral `coturn` HMAC credentials, recording consent tracking (`FR-RTC-001`–`005`).                                |
| `GET /healthz`, `/readyz`, `/.well-known/{jwks.json,security.txt,apple-app-site-association,assetlinks.json}`, `/ads.txt`, `/app-ads.txt`                                                   | Liveness/readiness probes and discovery/policy endpoints (`TEC-004`, `TEC-007`, `TEC-019`).                                                        |
| `POST /api/v1/dev/simulators/{billing-event,push,sms,email-bounce}` _(Dev/Test only)_                                                                                                       | Local `$0` simulator endpoints strictly disabled when `NODE_ENV=production` (`TEC-003`).                                                           |

---

## 3. Core Protocol & State Machine Designs

### 3.1 Billing & Unified Entitlement State Machine (`ARC-007`)

```mermaid
stateDiagram-v2
    [*] --> free
    free --> trialing : Start Trial / Promo
    free --> active : Paid Checkout (Stripe/IAP)
    trialing --> active : Trial Converts
    trialing --> free : Trial Canceled / Expired
    active --> past_due : Renewal Failed
    past_due --> grace_period : Grace Window Active
    grace_period --> active : Payment Recovered
    grace_period --> on_hold : Grace Expired (Dunning)
    on_hold --> active : Payment Method Updated
    on_hold --> free : Hold Expired -> Downgrade
    active --> paused : User Pauses Plan
    paused --> active : User Resumes Plan
    active --> canceled : Cancel at Period End
    canceled --> free : Period Ended
    active --> revoked : Refund / Chargeback / Family Revoke
    revoked --> free : Immediate Downgrade
```

Every transition persists atomically inside a DB transaction (deduplicated via `processed_webhook_events`), recalculates `ad_free` + `usage_meters` limits, emits an `audit_logs` entry, and publishes `entitlement.updated` on `pubsub:tenant:{wid}` so Web, Desktop, and Mobile clients refresh immediately.

### 3.2 Media Upload & Malware Quarantine Sequence (`ARC-010`)

```mermaid
sequenceDiagram
    participant Client
    participant GW as Gateway (-gw)
    participant BL as Business Logic (-bl)
    participant MinIO as MinIO (quarantine -> media)
    participant Worker as BullMQ media-scan Worker (in -bl)

    Client->>GW: POST /media/presign (filename, size, mime)
    GW->>BL: POST /internal/v1/media/presign
    BL->>BL: Validate quota (FR-BILL-007) & allowed size/type
    BL-->>Client: 201 { asset_id, upload_url (5m TTL), status: "quarantined" } (via GW)
    Client->>MinIO: PUT upload_url (binary directly to ffapp-quarantine)
    Client->>GW: POST /media/{asset_id}/complete
    GW->>BL: POST /internal/v1/media/{asset_id}/complete
    BL->>Worker: Enqueue media-scan job
    Worker->>MinIO: Stream object -> check magic bytes (file-type)
    Worker->>Worker: Strip EXIF/GPS (sharp) + generate BlurHash + resize
    Worker->>Worker: Scan via MalwareScanner (ClamAV or EICAR mock)
    alt Clean
        Worker->>MinIO: Write clean variants to ffapp-media & delete quarantine obj
        Worker->>BL: Mark status="available" & publish WS event on pubsub:tenant:{wid}
    else Infected / Invalid
        Worker->>MinIO: Delete quarantine obj
        Worker->>BL: Mark status="infected" & notify uploader
    end
```

### 3.3 Real-Time WebSocket & SSE Protocols

- **WebSocket Gateway (`wss://localhost:8443/ws` hosted on `-gw`):** Authenticates via Web `HttpOnly` cookie or short-lived WS ticket (`POST /api/v1/auth/ws-ticket` for Mobile/Desktop). `-gw` subscribes to `-bl` domain broadcasts over Redis Pub/Sub (`pubsub:tenant:{wid}`), maintains heartbeat `ping`/`pong` every `25s`; client reconnect uses truncated exponential backoff with full jitter (`500ms -> 30s`) and sends `last_event_id` for catch-up (`FR-UX-007`). Events: `item.updated`, `comment.created`, `presence.changed`, `notification.created`, `job.progress`, `entitlement.updated`, `rtc.signal`.
- **AI Chat SSE (`POST /api/v1/workspaces/:wid/ai/chat`):** Proxied transparently by `-gw` from internal `-bl` NDJSON/SSE stream with `Content-Type: text/event-stream` (`X-Accel-Buffering: no` in Nginx). Emits `event: provenance` (EU AI Act Art. 50 disclosure + model metadata), `event: token` (streamed chunks), `event: tool_approval_required` (HITL write confirmation payload), `event: citations` (verified `item_id` + excerpt refs), `event: done`, or `event: refusal` (when top RRF confidence `< 0.35`, `FR-AI-004`).

### 3.4 AI RAG Hybrid Retrieval & Tool-Calling Firewall (`ARC-013`)

1. **PII Scrubbing (`NFR-PRV-002`):** Regex + structured scrubber masks emails, phone numbers, credit cards, and secrets before prompt assembly and trace logging.
2. **Tenant-Scoped Hybrid Retrieval (`TEC-022`):** Executes PostgreSQL `pgvector` cosine top-20 AND `tsvector` FTS top-20 strictly pre-filtered by `WHERE tenant_id = $authTenantId AND (visibility IN ('public','workspace') OR author_id = $authUserId)`, fused via Reciprocal Rank Fusion (`RRF k = 60`).
3. **Prompt-Injection Framing (`NFR-SEC-015`):** Wraps retrieved chunks inside strict untrusted-data delimiters (`<retrieved_context data-untrusted="true">`), runs output secret-leak scanner, and blocks responses attempting system-prompt exfiltration.
4. **Least-Privilege Tool Firewall (`FR-AI-003`):** Max `5` tool steps/turn; `tenant_id` and `user_id` injected exclusively from authenticated session (model-supplied IDs rejected); read-only tools execute automatically; any write/mutating tool pauses stream and emits `tool_approval_required` until explicit user confirmation via `POST /ai/approvals/:id`.

### 3.5 Outbound Resilient HTTP Wrapper (`NFR-REL-002`)

All external provider adapters wrap HTTP calls in `ResilientHttpClient`: **`5s` connect / `15s` request timeout**, max `3` retries with jitter on `429`/`5xx`/network errors, and an `opossum` circuit breaker opening after **`5` consecutive failures** or **`>= 50%` error rate over `30s`**, probing half-open after **`30s`**.

---

## 4. API & Integration Design Specifications (`DES-API-001` – `DES-API-012`)

| Design ID         | Design Specification                                                                                                                                                                                                                                                                  | Verification Check                                                                                                               | Traces (Requirements)                                                                                                                                                                                                                                     |
| ----------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **`DES-API-001`** | **REST Conventions, OpenAPI 3.1, RFC 9457, Pagination, ETag & Idempotency:** Standardizes `/api/v1` in `-gw`, `@ffapp/contracts` `nestjs-zod` OpenAPI 3.1 emission, global RFC 9457 exception filter across `-gw`/`-bl`, cursor pagination, `If-Match`/`412`, and `Idempotency-Key`.  | OpenAPI contract suite validates RFC 9457 shapes, `412` conflicts, and single-row idempotent replay.                             | `ARC-003`, `FR-SUP-005`, `FR-UX-005`, `FR-UX-020`, `NFR-REL-004`, `TEC-005`                                                                                                                                                                               |
| **`DES-API-002`** | **Auth, OAuth/OIDC, Passkeys/MFA, Guest Migration & Account API:** Implements all Section 2.1 endpoints with signed `redirect_to` validation, session revocation, linked identity protection, and GDPR export/deletion.                                                               | Integration suite exercises password, Mock OIDC, TOTP, Passkey, guest migration, and deletion/export end-to-end.                 | `ARC-005`, `FR-AUTH-001`, `FR-AUTH-002`, `FR-AUTH-004`, `FR-AUTH-006`, `FR-AUTH-007`, `FR-AUTH-009`, `FR-AUTH-010`, `FR-ACCT-001`, `FR-ACCT-002`, `FR-ACCT-003`, `FR-ACCT-004`, `FR-ACCT-005`, `FR-ACCT-006`, `FR-ACCT-007`, `FR-ACCT-008`, `FR-ACCT-009` |
| **`DES-API-003`** | **Core Workspace, Items, Search, Comments, Trash, Import, PDF, Geo & Calendar API:** Implements all Section 2.2 endpoints including DOMPurify sanitization, `tsvector` search, PostGIS radius queries, `.ics`/RRULE, and `pdfkit` reports.                                            | Contract & integration tests cover CRUD, FTS, PostGIS, RRULE DST expansion, CSV/JSON import, and PDF bytes.                      | `FR-TEN-001`, `FR-UX-003`, `FR-UX-005`, `FR-UX-006`, `FR-UX-010`, `FR-UX-011`, `FR-UX-012`, `FR-UX-013`, `FR-UX-014`, `FR-UX-017`, `FR-UX-019`, `FR-UX-020`, `FR-UX-023`, `FR-UX-024`, `FR-UX-026`, `TEC-013`, `TEC-023`                                  |
| **`DES-API-004`** | **Real-Time WebSocket / SSE Gateway & Presence Protocol:** Authenticated WS/SSE termination in `-gw` fed by `-bl` events over Redis Pub/Sub (`pubsub:tenant:{wid}`) with `25s` heartbeats, jittered reconnect, catch-up cursors, and room presence.                                   | WS integration test validates auth handshake, `-bl -> -gw` cross-client broadcast, reconnect catch-up, and presence expiry.      | `ARC-011`, `FR-NOTF-002`, `FR-UX-007`, `FR-UX-010`, `FR-UX-024`                                                                                                                                                                                           |
| **`DES-API-005`** | **Direct-to-MinIO Presigned Media & Quarantine Pipeline:** Implements presigned PUT -> BullMQ magic-byte/EXIF/BlurHash/AV scan -> `available`/`infected` workflow (Section 3.2).                                                                                                      | Tests upload GPS JPEG & EICAR fixture; assert stripped EXIF, BlurHash generated, and `403` on infected files.                    | `ARC-010`, `FR-UX-003`, `FR-UX-004`, `NFR-PRV-005`, `TEC-013`                                                                                                                                                                                             |
| **`DES-API-006`** | **Billing Catalog, Entitlement State Machine, Quotas & Ads SSV API:** Implements Section 3.1 state machine, Stripe/Apple/Play webhook normalization, usage meter 80%/100% enforcement, promos, referrals, and signed SSV.                                                             | State-machine suite replays renewal, grace, dunning, hold, refund, chargeback, Family revoke, and SSV double-spend.              | `ARC-007`, `ARC-008`, `FR-BILL-001`, `FR-BILL-002`, `FR-BILL-003`, `FR-BILL-004`, `FR-BILL-005`, `FR-BILL-006`, `FR-BILL-007`, `FR-BILL-008`, `FR-BILL-009`, `FR-BILL-010`, `FR-BILL-011`, `FR-BILL-012`, `NFR-SEC-013`                                   |
| **`DES-API-007`** | **Notifications, Push Token Lifecycle, Quiet Hours & RFC 8058 Unsubscribe API:** Implements inbox/badge sync, channel fallback, timezone DND quiet hours, token registration/pruning, bounce suppression, and one-click unsubscribe.                                                  | Tests assert Mailpit RFC 8058 headers, quiet-hour deferral, bounce suppression, and unread badge accuracy.                       | `ARC-009`, `FR-NOTF-001`, `FR-NOTF-002`, `FR-NOTF-003`, `FR-NOTF-004`, `TEC-009`                                                                                                                                                                          |
| **`DES-API-008`** | **Compliance, Consent, Legal Gate, Moderation, Admin, API Keys, Webhooks & Support API:** Implements consent persistence, blocking legal re-acceptance (`451`), UGC report/block, progressive Admin Console APIs, HMAC outbound webhooks, and support/FAQ/status.                     | Negative tests confirm blocked API access before legal re-acceptance, HMAC webhook signatures, and role-gated admin routes.      | `ARC-006`, `ARC-008`, `ARC-009`, `ARC-016`, `FR-COMP-001`, `FR-COMP-003`, `FR-COMP-004`, `FR-COMP-005`, `FR-COMP-006`, `FR-COMP-008`, `FR-TEN-002`, `FR-TEN-003`, `FR-TEN-004`, `FR-SUP-001`, `FR-SUP-002`, `FR-SUP-003`, `FR-SUP-004`, `FR-SUP-006`      |
| **`DES-API-009`** | **Tenant-Isolated AI/RAG SSE, Provenance & Tool-Calling Firewall Protocol:** Implements Section 3.4 RRF retrieval, `< 0.35` refusal, PII redaction, prompt-injection framing, HITL approval endpoints, token quotas, and provider fallback.                                           | Security/eval harness verifies zero cross-tenant leaks, rejected spoofed tool args, step caps, HITL gate, and provenance events. | `ARC-013`, `FR-AI-001`, `FR-AI-002`, `FR-AI-003`, `FR-AI-004`, `FR-AI-005`, `FR-AI-006`, `NFR-OBS-004`, `NFR-PRV-002`, `NFR-SEC-015`, `TEC-022`                                                                                                           |
| **`DES-API-010`** | **WebRTC Signaling, Ephemeral `coturn` HMAC & LiveKit SFU API:** Issues authenticated LiveKit room tokens, ephemeral HMAC TURN credentials (`3600s` TTL), WS signaling relay, and explicit call-recording consent gates.                                                              | `--profile rtc` smoke test verifies signaling auth, TURN HMAC verification, SFU join/leave, and recording consent guard.         | `ARC-012`, `FR-RTC-001`, `FR-RTC-002`, `FR-RTC-003`, `FR-RTC-004`, `FR-RTC-005`, `NFR-PERF-004`                                                                                                                                                           |
| **`DES-API-011`** | **Well-Known, Discovery & Health/Readiness Endpoints:** `-gw` serves `/healthz`, `/readyz` (checking `-bl` + Redis), `jwks.json`, `security.txt`, `apple-app-site-association`, `assetlinks.json`, `ads.txt`, `app-ads.txt`, `robots.txt`, `sitemap.xml`, and `manifest.webmanifest`. | Automated HTTP tests validate status codes, exact `Content-Type` headers, and JSON/XML schemas on every route.                   | `ARC-014`, `FR-COMP-008`, `NFR-SEC-004`, `TEC-004`, `TEC-007`, `TEC-008`, `TEC-019`                                                                                                                                                                       |
| **`DES-API-012`** | **Resilient Outbound HTTP Wrapper & Dev Simulator Endpoints:** Implements `opossum` circuit breakers (`5s`/`15s`, `5` fails or `>= 50%`/30s, `30s` half-open) on `-bl` outbound adapters (and `-gw -> -bl` hop) plus dev-only simulator routes.                                       | Fault-injection tests trigger circuit open/half-open recovery; production env check asserts simulator routes return `404`.       | `ARC-002`, `NFR-REL-002`, `TEC-003`                                                                                                                                                                                                                       |
