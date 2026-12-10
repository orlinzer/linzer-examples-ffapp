# Stage 4 Verification Report (`v0.4.0` Security Hardening, Notifications, Compliance, Support, SEO & PWA)

This document records all automated build, boundary, unit/integration test, live Docker Compose end-to-end, key rotation, database security, and memory verification results for **Stage 4 (`v0.4.0`)** across **Linzer Examples Full Featured Application** (**Linzer Hub**).

---

## 1. Automated Repository Test & Boundary Matrix (`./run.sh test`)

Executed `npm run verify` across all 6 TypeScript repositories (`6` builds/typechecks, `3` `dependency-cruiser` structural checks, and `19` Vitest suites totaling `66` passing tests):

| Repository                          | Structural / Boundary Check                                                                | Build / Typecheck                                                                | Unit / Integration Tests                                                                                      | Status |
| ----------------------------------- | ------------------------------------------------------------------------------------------ | -------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------- | ------ |
| **`linzer-examples-ffapp-shared`**  | `depcruise`: `0` violations (`99` modules, `180` deps across Layers 0–3)                   | `tsc` build + `--noEmit` across all 5 `@ffapp/*` packages                        | `5` files, `22 / 22` tests (`contracts` 6, `contrast` 3, `api-client` 2, `core` 7, `ui-web` 4)                | `Pass` |
| **`linzer-examples-ffapp-bl`**      | `depcruise`: `0` Hexagonal violations (`71` modules, `176` deps; pure domain/ports TS)     | `tsc -p tsconfig.build.json` + `tsc --noEmit`                                    | `6` files, `26 / 26` tests (`env` 2, `domain` 3, `internal-guard` 3, `auth-domain` 8, `stage3` 5, `stage4` 5) | `Pass` |
| **`linzer-examples-ffapp-gw`**      | `depcruise`: `0` DB-driver violations (`41` modules, `111` deps; zero `pg`/`drizzle`)      | `tsc` + `--noEmit` + `openapi.json` (`3.1.0`, `97` paths)                        | `5` files, `12 / 12` tests (`env` 2, `gw.integration` 2, `auth-edge` 3, `workspace-edge` 2, `stage4-edge` 3)  | `Pass` |
| **`linzer-examples-ffapp-desktop`** | Electron `safeStorage`, `NFR-SEC-017` locked `BrowserWindow`, 7-channel IPC & Stage 4 UI   | `tsc --noEmit` + `electron-vite build` (main `5.48 kB`, renderer `1,014.26 kB`)  | `1` file, `3 / 3` security tests (`security.test.ts`)                                                         | `Pass` |
| **`linzer-examples-ffapp-mobile`**  | Hardened iOS ATS / Android NSC (`cleartext: false`), permission rationale & offline cache  | `tsc --noEmit`                                                                   | `1` file, `2 / 2` tests (`mobile.test.ts`)                                                                    | `Pass` |
| **`linzer-examples-ffapp-web`**     | Nonce CSP middleware, SSR `/privacy`/`/terms`/`/imprint`/`/licenses`/`/help`/`/status`, SW | `tsc --noEmit` + `next build` (`/` `163 kB`, `10` static/dynamic + `Middleware`) | `1` file, `1 / 1` test (`web.test.tsx`)                                                                       | `Pass` |

---

## 2. Live Docker Compose, Security & End-to-End Integration Checks

### 2.1 Migrations, Idempotent Seed & Role/Rotation Enforcement

- **All `9` `base` containers healthy:** `nginx`, `postgres`, `pgbouncer`, `redis`, `minio`, `mailpit`, `bl`, `gw`, and `web`.
- **Sequential Migrations (`./run.sh seed` run twice):**
  - Run 1 applied `0004_stage4_security_compliance.sql` (`user_legal_acceptances`, `user_consents`, `ugc_reports`, `user_blocks`, `support_tickets`, `faq_articles` with `tsvector` GIN, `status_incidents`, `api_keys`, `outbound_webhooks`, `webhook_deliveries`, `processed_webhook_events`, `notifications`, `notification_preferences`, `push_tokens`, `email_suppressions`, `dlq_jobs`), reporting `Seed complete: 6 personas and 2 workspaces verified idempotently.`
  - Run 2 skipped `0001`–`0004` cleanly and verified idempotent seed completion.
- **Break-Glass JWKS Key Rotation (`TEC-015`):** Executing `./scripts/rotate-jwks.sh` against live `bl` issued new active Ed25519 key `{"kid":"lzh-60650105e9b2"}`.
- **Database Role Immutability (`FR-TEN-002`, `NFR-SEC-012`):** Executing `DELETE FROM audit_logs;` as `ffapp_app` returned `ERROR: permission denied for table audit_logs`.

### 2.2 Live Stage 4 End-to-End Assertions (`https://localhost:8443`)

| Capability Verified Over Live TLS Proxy (`nginx` -> `gw`/`web` -> `bl`)                             | Route / Flow                                                                                                                                                       | Verified Result                                                                                                                                                                       |
| --------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Meta, Nonce CSP, HSTS & Permissions-Policy (`NFR-SEC-006`)**                                      | `GET /api/v1/meta`, `GET /`                                                                                                                                        | `version: "0.4.0"`, `stage: "stage-4"`, `seeded_personas: 6`; `CSP` nonce + `frame-ancestors 'none'`, `HSTS`, `Permissions-Policy`                                                    |
| **SEO, Manifest, Service Worker & Public SSR (`TEC-007/008`, `FR-COMP-003/005`, `FR-SUP-003/004`)** | `/robots.txt`, `/sitemap.xml`, `/manifest.webmanifest`, `/sw.js`, `/privacy`, `/terms`, `/imprint`, `/licenses`, `/help`, `/status`, `/hub/linzer-public-showcase` | All return `200`; `/help` renders `FAQPage` JSON-LD & FTS match; `/hub/...` renders `CollectionPage` JSON-LD; `security.txt` live                                                     |
| **Client Attestation & Age Gating (`FR-COMP-004`, `NFR-SEC-016`)**                                  | `POST /api/v1/auth/register`                                                                                                                                       | `"invalid"` attestation rejected `403`; underage COPPA (`birth_year: 2017`) rejected `403`; adult (`EU`) succeeds `201`                                                               |
| **Consent Choices & Legal Acceptance (`FR-COMP-001/006`, `NFR-PRV-001`, `ARC-008`)**                | `PUT /api/v1/consent`, `GET /legal/current`, `POST /legal/accept`                                                                                                  | `essential: true`, opt-out persisted; legal documents listed & acceptance recorded in `audit_logs`                                                                                    |
| **Notification Center, Web Push & RFC 8058 Unsubscribe (`FR-NOTF-001/002/003`, `TEC-009`)**         | `GET /push-tokens/vapid-public-key`, `POST /push-tokens`, `/dev/simulators/push`, `/notifications/read-all`, `POST /unsubscribe/:token`                            | Push registered & revoked cleanly on logout; `Deprecation: true` on simulator; Mailpit email captured; unauthenticated `POST /unsubscribe/:token` sets `marketing_unsubscribed: true` |
| **Inbound Signed Webhook HMAC + Dedup (`NFR-SEC-013`)**                                             | `POST /api/v1/webhooks/email-bounce`                                                                                                                               | Signed bounce suppresses address (`suppressed: true`); replay returns `deduplicated: true`                                                                                            |
| **Scoped API Keys & SSRF-Protected Outbound Webhooks (`FR-TEN-004`, `NFR-SEC-005`)**                | `POST .../api-keys`, `POST .../webhooks`                                                                                                                           | `lzh_live_*` key created & revoked; `169.254.169.254` SSRF target rejected `400`; `https://hooks.example.org/...` created & deleted                                                   |
| **Moderation Queue, Support Trace & DLQ (`FR-SUP-001/002`, `FR-TEN-003`)**                          | `POST /reports`, `GET /admin/moderation`, `POST .../resolve`, `POST /support/tickets`, `GET /admin/dlq`                                                            | Non-admin blocked `403`; admin resolves report `dismissed`; support ticket captures `trace_id`; audit hash chain & PDF export pass                                                    |

### 2.3 Live Memory Budget Audit (`./run.sh verify-ram`, `NFR-PERF-002`)

| Container                  |   Live RSS Usage |                Compose Hard Limit |
| -------------------------- | ---------------: | --------------------------------: |
| `linzer-ffapp-minio-1`     |     `110.50 MiB` |                         `224 MiB` |
| `linzer-ffapp-bl-1`        |      `72.93 MiB` |                         `384 MiB` |
| `linzer-ffapp-web-1`       |      `55.14 MiB` |                         `320 MiB` |
| `linzer-ffapp-postgres-1`  |      `53.78 MiB` |                         `448 MiB` |
| `linzer-ffapp-gw-1`        |      `52.50 MiB` |                         `256 MiB` |
| `linzer-ffapp-mailpit-1`   |      `47.42 MiB` |                          `64 MiB` |
| `linzer-ffapp-nginx-1`     |      `21.14 MiB` |                          `96 MiB` |
| `linzer-ffapp-redis-1`     |       `8.61 MiB` |                          `96 MiB` |
| `linzer-ffapp-pgbouncer-1` |       `3.21 MiB` |                          `64 MiB` |
| **Total Live `base` RSS**  | **`425.23 MiB`** | **`2,048 MiB` (`1,952 MiB` sum)** |

---

## 3. Stage 4 Requirement Exit Gate (`v0.4.0`)

All **177** implementation requirements are tracked individually in [implementation-status.md](../requirements/implementation-status.md) and inside each specification suite in [`docs/requirements/`](../requirements/README.md):

- **Baseline `v0.1.0`–`v0.3.0` Implemented (`67` requirements):** `14` at `v0.1.0` + `24` at `v0.2.0` + `29` at `v0.3.0`.
- **Newly Completed in Stage 4 (`30` requirements — `Implemented (v0.4.0)`):**
  - `FR-COMP-001`, `FR-COMP-003`, `FR-COMP-004`, `FR-COMP-005`, `FR-COMP-006`, `FR-COMP-007`
  - `FR-NOTF-001`, `FR-NOTF-002`, `FR-NOTF-003`
  - `FR-TEN-004`
  - `FR-SUP-001`, `FR-SUP-002`, `FR-SUP-003`, `FR-SUP-004`, `FR-SUP-005`, `FR-SUP-008`
  - `NFR-SEC-005`, `NFR-SEC-006`, `NFR-SEC-008`, `NFR-SEC-013`, `NFR-SEC-016`
  - `NFR-PRV-001`, `NFR-REL-001`, `NFR-REL-004`
  - `ARC-009`, `ARC-014`
  - `TEC-005`, `TEC-007`, `TEC-008`, `TEC-009`
- **Cumulative Status (`177` Total):** **`97` Implemented**, **`21` Partial (`S5`–`S8`)**, **`59` Planned (`S5`–`S8`)**, **`0` remaining `S4` items**. Cleared to proceed to **Stage 5 (`v0.5.0` — Monetization, Quotas & Ad-Policy Simulators)**.
