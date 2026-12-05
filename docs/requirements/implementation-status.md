# Requirements Implementation Status (`v0.1.0`) — Linzer Examples Full Featured Application

This document tracks per-requirement implementation status across all **177 implementation requirements** (`97 FR`, `37 NFR`, `18 ARC`, `25 TEC`) mapped to **18 stakeholder needs** (`STK-001`–`STK-018`) at **Stage 1 (`v0.1.0` — Walking Skeleton & Core DevEx Foundation)**.

It mirrors the `Status` column inside [functional-requirements.md](./functional-requirements.md), [non-functional-requirements.md](./non-functional-requirements.md), and [architectural-technical-requirements.md](./architectural-technical-requirements.md), backed by verified code artifacts, tests, and probes recorded in [stage-1-verification.md](../design/stage-1-verification.md).

---

## Executive Scorecard (`v0.1.0`)

| Requirement Category         |   Total | `Implemented (v0.1.0)` | `Partial (v0.1.0 -> SX)` | `Planned (S2–S8)` | Spec Source                                                                                                                                 |
| ---------------------------- | ------: | ---------------------: | -----------------------: | ----------------: | ------------------------------------------------------------------------------------------------------------------------------------------- |
| **Functional (`FR-*`)**      |      97 |                      1 |                        4 |                92 | [functional-requirements.md](./functional-requirements.md)                                                                                  |
| **Non-Functional (`NFR-*`)** |      37 |                      2 |                       19 |                16 | [non-functional-requirements.md](./non-functional-requirements.md)                                                                          |
| **Architectural (`ARC-*`)**  |      18 |                      6 |                        6 |                 6 | [architectural-technical-requirements.md](./architectural-technical-requirements.md#2-architectural-requirements-arc-001--arc-018)          |
| **Technical (`TEC-*`)**      |      25 |                      5 |                       13 |                 7 | [architectural-technical-requirements.md](./architectural-technical-requirements.md#3-technical--operational-requirements-tec-001--tec-025) |
| **Total**                    | **177** |                 **14** |                   **42** |           **121** | **All 3 Requirement Suites (100% Tracked)**                                                                                                 |

### Delivery Stages Breakdown ([roadmap.md](../plans/roadmap.md))

| Stage        | Target Tag | Status at `v0.1.0`    | Requirements Completed at Exit / Scheduled                                                    |
| ------------ | ---------- | --------------------- | --------------------------------------------------------------------------------------------- |
| **Stage 0**  | `v0.0.1`   | `Verified Complete`   | ADRs (`ADR-001`–`008`), 7 submodules initialized                                              |
| **Stage 1**  | `v0.1.0`   | `Verified Complete`   | `14` `Implemented (v0.1.0)` + `42` active `Partial` foundations                               |
| **Stage 2**  | `v0.2.0`   | `Scheduled Next`      | Identity, Sessions, RBAC, Account Lifecycle (`18` Planned + S2 Partial closures)              |
| **Stage 3**  | `v0.3.0`   | `Scheduled`           | Core Workspace UX, Multi-Tenancy, Media & Real-Time (`24` Planned + S3 Partial closures)      |
| **Stage 4**  | `v0.4.0`   | `Scheduled`           | Security Hardening, Notifications, Compliance, SEO & PWA (`18` Planned + S4 Partial closures) |
| **Stage 5**  | `v0.5.0`   | `Scheduled`           | Monetization, Quotas & Ad-Policy Simulators (`13` Planned + S5 Partial closures)              |
| **Stage 6**  | `v1.0.0`   | `Scheduled`           | Observability, Resilience, WAF, Backups & Ops (`10` Planned + S6 Partial closures)            |
| **Stage 7A** | `v1.1.0`   | `Scheduled (Phase 2)` | AI Assistant & Tenant RAG (`10` Planned + S7A Partial closure)                                |
| **Stage 7B** | `v1.1.0`   | `Scheduled (Phase 2)` | WebRTC Real-Time Rooms (`6` Planned)                                                          |
| **Stage 8**  | `v1.2.0`   | `Scheduled (Phase 2)` | Native OS Polish & Store Readiness (`22` Planned + S8 Partial closures)                       |

---

## 1. Fully Implemented Requirements (`14` IDs — `v0.1.0`)

Every requirement below meets its Stage 0–1 acceptance criteria cleanly and is verified by automated tests or live container checks.

| ID               | Category | Status                 | Implemented Artifacts / Code                                                                                                               | Verification Evidence                                                                                                 |
| ---------------- | -------- | ---------------------- | ------------------------------------------------------------------------------------------------------------------------------------------ | --------------------------------------------------------------------------------------------------------------------- |
| **FR-COMP-009**  | `FR`     | `Implemented (v0.1.0)` | `-web/src/components/ClientHome.tsx`, `-desktop/src/renderer/src/App.tsx`, `-mobile/app/index.tsx`, `-bl/scripts/seed.ts`                  | Zero placeholder screens or "Coming Soon" stubs; unimplemented feature flags seeded disabled                          |
| **NFR-SEC-017**  | `NFR`    | `Implemented (v0.1.0)` | `-desktop/src/main/security.ts`, `-desktop/src/main/window.ts`, `-desktop/src/preload/channels.ts`, `index.ts`                             | `3/3` security tests in `-desktop/test/security.test.ts` + `electron-vite build`                                      |
| **NFR-PERF-002** | `NFR`    | `Implemented (v0.1.0)` | `docker-compose.yml` (`9` base services with `mem_limit` sum `1,952 MiB`), `scripts/verify-ram.sh`                                         | `./run.sh verify-ram` measured **`292.59 MiB`** total live base RSS (`<= 2,048 MiB`)                                  |
| **ARC-001**      | `ARC`    | `Implemented (v0.1.0)` | Root `.gitmodules` + 7 independent public submodules (`-shared`, `-bl`, `-gw`, `-web`, `-desktop`, `-mobile`, `-deploy`)                   | Recursive clone & `.github/workflows/ci.yml` live across root + all 7 repos on `main`/`dev`                           |
| **ARC-003**      | `ARC`    | `Implemented (v0.1.0)` | `-gw/src/openapi.ts`, `scripts/export-openapi.ts`, `openapi.json`, `common/problem-details.filter.ts`, `@ffapp/api-client`                 | `openapi.json` (`3.1.0`) exported; `@ffapp/api-client` generated; `404` `application/problem+json` live               |
| **ARC-004**      | `ARC`    | `Implemented (v0.1.0)` | `-shared/packages/tokens/` (`tokens/primitives.json`, `semantic.json`, `scripts/build-tokens.mjs`, `rn-theme.ts`)                          | `@ffapp/tokens` build + WCAG AA contrast unit tests pass in `-shared`                                                 |
| **ARC-015**      | `ARC`    | `Implemented (v0.1.0)` | `docker-compose.yml` (`base` vs. `observability`, `ai`, `rtc`, `security` profiles) + standalone `linzer-examples-ffapp-deploy`            | `docker compose config` passes for all profiles; `./run.sh deploy-lint` validates `-deploy` separately                |
| **ARC-017**      | `ARC`    | `Implemented (v0.1.0)` | `-shared/.dependency-cruiser.cjs` + 5 packages (`contracts`, `tokens`, `api-client`, `core`, `ui-web`) + `-mobile/src/ui/primitives.tsx`   | `depcruise`: `0` violations across `63` modules (`70` deps); consumed in `-bl`, `-gw`, `-web`, `-desktop`, `-mobile`  |
| **ARC-018**      | `ARC`    | `Implemented (v0.1.0)` | `-gw/.dependency-cruiser.cjs`, `-gw/src/client/bl.client.ts`, `-bl/src/internal/guards/internal-token.guard.ts`, `docker-compose.yml`      | `depcruise`: `0` DB drivers in `-gw` (`25` modules); `-bl` isolated on `ffapp_internal` (`4100` refused from host)    |
| **TEC-001**      | `TEC`    | `Implemented (v0.1.0)` | All 8 repositories on `main`/`dev` with `README.md`, MIT `LICENSE`, `.gitignore`, `.env.example`, `docs/`, Conventional Commits            | Verified across root + 7 submodules via `git status -sb` & `./run.sh validate-md`                                     |
| **TEC-002**      | `TEC`    | `Implemented (v0.1.0)` | `docker-compose.yml` (`name: linzer-ffapp`), `127.0.0.1` port bindings, `${VAR:-default}`, healthchecks, non-root Dockerfiles              | Clean boot via `./run.sh start` (`9/9` healthy) + `./run.sh test` passes                                              |
| **TEC-004**      | `TEC`    | `Implemented (v0.1.0)` | `-gw/src/modules/health/health.controller.ts`, `-bl/src/internal/controllers/system.controller.ts`, `env.schema.ts`                        | Live `/healthz` + `/readyz` (`200` / `503`); fail-fast Zod env unit tests pass in `-bl` & `-gw`                       |
| **TEC-024**      | `TEC`    | `Implemented (v0.1.0)` | `-shared/package.json` (`workspaces`), dual ESM+CJS `@ffapp/contracts`, standalone submodule CI checkouts                                  | Standalone `verify` & Docker image builds pass with `-shared` workspaces cleanly                                      |
| **TEC-025**      | `TEC`    | `Implemented (v0.1.0)` | `-deploy/Chart.yaml`, `values*.yaml`, 8 subcharts (`gw`, `bl`, `worker`, `web`, `infrastructure`, `observability`, `ai`, `rtc`), `gitops/` | `./run.sh deploy-lint`: `helm lint --strict` (`0` failed) + `kubeconform` (`13/13` local-k3s, `23/23` prod + `1` CRD) |

---

## 2. Partially Implemented Foundations (`42` IDs — `v0.1.0 -> S2–S8`)

These requirements have live Stage 1 working foundations (code, schema, configuration, or tests) already present in `v0.1.0`, while remaining acceptance criteria are scheduled in the indicated stage:

| ID               | Status                    | Live in `v0.1.0` (Code & Tests)                                                                                           | Remaining Work & Target Stage                                                                            |
| ---------------- | ------------------------- | ------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------- |
| **FR-UX-008**    | `Partial (v0.1.0 -> S3)`  | Zero-flash inline theme script (`-web/src/app/layout.tsx`) + Light/Dark toggle in `-web`, `-desktop`, `-mobile`           | `BroadcastChannel` cross-tab theme sync (`Stage 3`)                                                      |
| **FR-UX-027**    | `Partial (v0.1.0 -> S3)`  | `users.regional_prefs` column & seed + `@ffapp/core/src/formatters/` Intl unit/currency/clock helpers                     | User regional settings UI & calendar week-start wiring (`Stage 3`)                                       |
| **FR-SUP-003**   | `Partial (v0.1.0 -> S4)`  | `SystemStatusDashboard` rendering live `/readyz` Gateway/BL/DB/Redis/MinIO checks across clients                          | Public `/status` route & incident notice management (`Stage 4`)                                          |
| **FR-SUP-005**   | `Partial (v0.1.0 -> S4)`  | RFC 9457 HTTP error envelopes (`404`/`500`) + `maintenance_mode` flag stored & served in `/api/v1/config`                 | Branded client error/maintenance screens (`401`–`504`, `Stage 4`)                                        |
| **NFR-SEC-001**  | `Partial (v0.1.0 -> S2)`  | OWASP Argon2id parameters & hash utility in `-bl/src/domain/auth/password.policy.ts` (`domain.test.ts`, `seed.ts`)        | Login/signup lockout (`5` failures/`15 min`) & breached-password check (`Stage 2`)                       |
| **NFR-SEC-003**  | `Partial (v0.1.0 -> S2)`  | Explicit `CORS_ALLOWED_ORIGINS` allowlist with credentials in `-gw/src/main.ts`                                           | CSRF double-submit/token enforcement on cookie writes (`Stage 2`)                                        |
| **NFR-SEC-005**  | `Partial (v0.1.0 -> S2)`  | Zod validation (`@ffapp/contracts`, `env.schema.ts`) & Drizzle/pg parameterized queries in `-bl`                          | Mutation validation, HTML sanitization & SSRF security tests (`Stage 2–4`)                               |
| **NFR-SEC-006**  | `Partial (v0.1.0 -> S4)`  | `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Referrer-Policy` in `infra/nginx/conf.d/` & Helmet           | Nonce/hash strict `Content-Security-Policy` & `HSTS` (`Stage 4`)                                         |
| **NFR-SEC-007**  | `Partial (v0.1.0 -> S2)`  | Fastify `bodyLimit: 1_048_576` (`1 MiB`) enforced in `-gw/src/main.ts`                                                    | Redis per-IP & per-user rate limiter returning `429` (`Stage 2`)                                         |
| **NFR-SEC-008**  | `Partial (v0.1.0 -> S4)`  | `-mobile/plugins/withHardenedSecurity.ts` enforces iOS ATS & Android `cleartextTrafficPermitted="false"`                  | Release manifest prebuild verification in mobile CI (`Stage 4`)                                          |
| **NFR-SEC-009**  | `Partial (v0.1.0 -> S2)`  | Zero hardcoded prod secrets; `.env` gitignored; DB/MinIO secrets isolated inside `-bl`                                    | Automated Gitleaks CI secret-scanning job (`Stage 2`)                                                    |
| **NFR-SEC-010**  | `Partial (v0.1.0 -> S2)`  | Committed `package-lock.json` lockfiles & `npm ci` builds across submodules & Dockerfiles                                 | Automated Trivy & Dependabot SCA/container scans in CI (`Stage 2`)                                       |
| **NFR-SEC-011**  | `Partial (v0.1.0 -> S8)`  | `-mobile/plugins/withHardenedSecurity.ts` sets `android:allowBackup="false"` (`mobile.test.ts`)                           | R8/ProGuard shrinking rules & WebView allowlist tests (`Stage 8`)                                        |
| **NFR-SEC-012**  | `Partial (v0.1.0 -> S6)`  | Separate `ffapp`, `ffapp_app` (`GRANT`), and `ffapp_retention` DB roles created in `infra/postgres/init/01-init.sql`      | Audit table role-isolation tests & encrypted `age` backups (`Stage 3–6`)                                 |
| **NFR-PRV-001**  | `Partial (v0.1.0 -> S4)`  | `@ffapp/core/src/stores/consent.store.ts` default-off consent state wired in `-mobile`, zero pre-consent telemetry        | CMP opt-in/reject UI & Playwright pre-consent assertions (`Stage 4`)                                     |
| **NFR-PRV-003**  | `Partial (v0.1.0 -> S6)`  | `nestjs-pino` log redaction paths (`authorization`, `cookie`, `*.password`, `*.secret`, `*.token`) in `-gw`/`-bl`         | OTel attribute & `rrweb` session-replay scrubbing tests (`Stage 6`)                                      |
| **NFR-A11Y-001** | `Partial (v0.1.0 -> S3)`  | WCAG AA `>= 4.5:1` contrast unit checks in `@ffapp/tokens` + `allowFontScaling` in `-mobile`                              | Semantic landmarks, keyboard navigation & `axe-core` E2E (`Stage 3`/`6`)                                 |
| **NFR-I18N-001** | `Partial (v0.1.0 -> S3)`  | Externalized `en` (LTR) & `he` (RTL) catalogs (`@ffapp/core/src/i18n/`) + live interactive switch on all 3 clients        | Full product copy externalization & UTC timezone E2E (`Stage 3`)                                         |
| **NFR-PERF-003** | `Partial (v0.1.0 -> S6)`  | `PgBouncer` transaction pooling (`:6432`) & `statement_timeout = '10s'` on `ffapp_app` (`01-init.sql`)                    | Nginx Brotli/Gzip, immutable `Cache-Control` & Redis cache busting (`Stage 6`)                           |
| **NFR-REL-001**  | `Partial (v0.1.0 -> S4)`  | `app.enableShutdownHooks()` graceful draining configured in `-gw` and `-bl`                                               | Durable DLQ replay worker & distributed cron locks (`Stage 4`)                                           |
| **NFR-REL-004**  | `Partial (v0.1.0 -> S2)`  | `/api/v1` namespacing, OpenAPI `3.1.0` contract client, additive SQL migration runner (`scripts/migrate.ts`)              | Automated forward minor-version compatibility tests (`Stage 2+`)                                         |
| **NFR-OBS-001**  | `Partial (v0.1.0 -> S6)`  | `RequestIdInterceptor` propagates `x-request-id` & `traceparent` (`-gw` -> `-bl`) + `--profile observability` stack       | OTel trace exporter SDK & Prometheus SLO dashboards/alerts (`Stage 6`)                                   |
| **NFR-OBS-002**  | `Partial (v0.1.0 -> S6)`  | `nestjs-pino` structured JSON logs in `-gw` & `-bl` with request context                                                  | Crash symbolication source-map/dSYM/R8 archive pipeline (`Stage 6`)                                      |
| **ARC-002**      | `Partial (v0.1.0 -> S5)`  | All 11 typed port interfaces (`-bl/src/ports/index.ts`), DI `tokens.ts`, pure `src/domain/`, `depcruise` (`0` violations) | Concrete sandbox adapters & adapter contract suites across `Stage 2–7`                                   |
| **ARC-005**      | `Partial (v0.1.0 -> S2)`  | `-gw` CORS/Helmet edge, `-bl` timing-safe `InternalTokenGuard`, internal DB isolation & Argon2id policy                   | JWT verification, RBAC/ABAC guards & JWKS `kid` signing (`Stage 2`)                                      |
| **ARC-008**      | `Partial (v0.1.0 -> S4)`  | Unified `@ffapp/core` default-off consent store live across `@ffapp/core` and `-mobile`                                   | Backend consent audit sync, CMP UI & ad SSV gating (`Stage 4–5`)                                         |
| **ARC-011**      | `Partial (v0.1.0 -> S3)`  | `@ffapp/core/src/stores/outbox.store.ts` offline queue store + Nginx `/ws` upgrade proxy (`default.conf`)                 | Live WS/SSE gateway, `Idempotency-Key` & `ETag` `412` sync (`Stage 3`)                                   |
| **ARC-014**      | `Partial (v0.1.0 -> S4)`  | Next.js 15 App Router SSR (`output: 'standalone'`, zero `react-native-web`) live in `-web`                                | `generateMetadata` JSON-LD & PWA Service Worker (`Stage 4`)                                              |
| **ARC-016**      | `Partial (v0.1.0 -> S6)`  | Live `GET /api/v1/config` served from `feature_flags` & `legal_documents` tables (`-bl` -> `-gw`)                         | Redis cache layer, percentage rollouts & force-update gate (`Stage 6`)                                   |
| **TEC-003**      | `Partial (v0.1.0 -> S5)`  | Idempotent 6-persona & 2-workspace seed (`-bl/scripts/seed.ts`, `./run.sh seed`)                                          | Mock OIDC, SMS/Push dev sink & billing webhook simulator (`Stage 2–5`)                                   |
| **TEC-005**      | `Partial (v0.1.0 -> S2)`  | `/api/v1` prefix, RFC 9457 global exception filters (`-gw` & `-bl`) & additive SQL migrations                             | `Deprecation`/`Sunset` headers & multi-step migration CI (`Stage 2+`)                                    |
| **TEC-006**      | `Partial (v0.1.0 -> S6)`  | `.github/workflows/ci.yml` across all 8 repos (`validate-sh`, `validate-md`, `deploy-lint`, `verify` & Vitest)            | Gitleaks, Trivy/Dependabot, Playwright E2E, CWV & `axe-core` (`Stage 2–6`)                               |
| **TEC-007**      | `Partial (v0.1.0 -> S4)`  | `/.well-known/jwks.json` and `/.well-known/security.txt` served live from `-gw`                                           | `/robots.txt`, `/sitemap.xml` & `/manifest.webmanifest` (`Stage 4`)                                      |
| **TEC-009**      | `Partial (v0.1.0 -> S4)`  | `mailpit` (`:1025` SMTP / `:8025` UI) running in `base` Compose stack                                                     | `SPF`/`DKIM`/`DMARC` docs, bounce suppression & RFC 8058 headers (`Stage 4`)                             |
| **TEC-010**      | `Partial (v0.1.0 -> S8)`  | `-mobile/plugins/withHardenedSecurity.ts` injects `PrivacyInfo.xcprivacy` & iOS encryption/tracking plist keys            | App Privacy / Data Safety inventory tables & review notes (`Stage 8`)                                    |
| **TEC-011**      | `Partial (v0.1.0 -> S8)`  | `-mobile/plugins/withHardenedSecurity.ts` sets `android:allowBackup="false"`                                              | R8 rules, foreground services & CallKit/WidgetKit targets (`Stage 8`)                                    |
| **TEC-012**      | `Partial (v0.1.0 -> S3)`  | `@ffapp/core` storage adapter interfaces + `-desktop` preload IPC `auth`/`storage` channels (`security.test.ts`)          | `HttpOnly` cookie sessions, Keychain/Keystore, IndexedDB/SQLite purge & `BroadcastChannel` (`Stage 2–3`) |
| **TEC-014**      | `Partial (v0.1.0 -> S6)`  | `nginx:1.27-alpine` HTTPS `:8443`, security headers, unbuffered `/api/` & `/ws` + `crs-setup.conf` scaffold               | `owasp/modsecurity-crs:4-nginx-alpine` WAF blocking & Brotli/Gzip (`Stage 6`)                            |
| **TEC-016**      | `Partial (v0.1.0 -> S8)`  | `-mobile/plugins/withHardenedSecurity.ts` configures iOS ATS & `network_security_config.xml` (`cleartext: false`)         | Prebuild & iOS release ATS CI verification (`Stage 4`/`8`)                                               |
| **TEC-021**      | `Partial (v0.1.0 -> S8)`  | `-desktop` Zod-validated IPC channels for `dialog`, `notify`, `updater`, `deeplink` (`src/preload/channels.ts`)           | Live Electron auto-update feed, WebOTP & Expo native bindings (`Stage 8`)                                |
| **TEC-022**      | `Partial (v0.1.0 -> S7A)` | `pgvector` container image + `CREATE EXTENSION vector` in `infra/postgres/init/01-init.sql`                               | `VECTOR(768)` HNSW tables & Reciprocal Rank Fusion RAG (`Stage 7A`)                                      |
| **TEC-023**      | `Partial (v0.1.0 -> S8)`  | `PostGIS` installed (`postgresql-17-postgis-3`) + `CREATE EXTENSION postgis` in `01-init.sql`                             | MapLibre spatial queries, `.ics`/RRULE, QR & Whisper STT (`Stage 8`)                                     |

---

## 3. Planned Requirements by Stage (`121` IDs — `S2` through `S8`)

All remaining requirements below are `100%` specified in `docs/requirements/` and designed in [`docs/design/`](../design/README.md), scheduled across Stages 2–8 in [roadmap.md](../plans/roadmap.md):

| ID               | Category | Priority | Status          | Target Stage & Multi-Stage Notes                                          |
| ---------------- | -------- | -------- | --------------- | ------------------------------------------------------------------------- |
| **FR-AUTH-001**  | `FR`     | `Must`   | `Planned (S2)`  | Stage 2 (`v0.2.0`) — Auth, lockout & breached-password check              |
| **FR-AUTH-002**  | `FR`     | `Must`   | `Planned (S2)`  | Stage 2 (`v0.2.0`) — Pluggable OAuth 2.0 / OIDC + Mock OIDC               |
| **FR-AUTH-003**  | `FR`     | `Must`   | `Planned (S2)`  | Stage 2 (`v0.2.0`) — Server-side RBAC/ABAC & auth matrix tests            |
| **FR-AUTH-004**  | `FR`     | `Must`   | `Planned (S2)`  | Stage 2 (`v0.2.0`) — TOTP MFA, WebAuthn Passkeys & recovery               |
| **FR-AUTH-005**  | `FR`     | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — Mobile biometric / PIN app lock                      |
| **FR-AUTH-006**  | `FR`     | `Should` | `Planned (S2)`  | Stage 2 (`v0.2.0`) — E.164 phone normalization & SMS OTP caps             |
| **FR-AUTH-007**  | `FR`     | `Must`   | `Planned (S2)`  | Stage 2 (`v0.2.0`) — Guest mode & atomic sign-up migration                |
| **FR-AUTH-008**  | `FR`     | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — Native OS credential AutoFill & OTP read             |
| **FR-AUTH-009**  | `FR`     | `Must`   | `Planned (S2)`  | Stage 2 (`v0.2.0`) — Safe `redirect_to` route/deep-link return            |
| **FR-AUTH-010**  | `FR`     | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — Sign in with Apple iOS parity                        |
| **FR-ACCT-001**  | `FR`     | `Must`   | `Planned (S2)`  | Stage 2 (`v0.2.0`) — Bounded JWT & rotating refresh families              |
| **FR-ACCT-002**  | `FR`     | `Must`   | `Planned (S2)`  | Stage 2 (`v0.2.0`) — Active sessions list & Sign Out Everywhere           |
| **FR-ACCT-003**  | `FR`     | `Must`   | `Planned (S2)`  | Stage 2 (`v0.2.0`) — Email/phone verification & password reset            |
| **FR-ACCT-004**  | `FR`     | `Must`   | `Planned (S2)`  | Stage 2 (`v0.2.0`) — In-app & public URL self-service deletion            |
| **FR-ACCT-005**  | `FR`     | `Must`   | `Planned (S2)`  | Stage 2 (`v0.2.0`) — Async GDPR JSON/CSV portability export               |
| **FR-ACCT-006**  | `FR`     | `Must`   | `Planned (S2)`  | Stage 2 (`v0.2.0`) — Profile edits & notification opt-in prefs            |
| **FR-ACCT-007**  | `FR`     | `Should` | `Planned (S2)`  | Stage 2 (`v0.2.0`) — Multi-provider account linking                       |
| **FR-ACCT-008**  | `FR`     | `Must`   | `Planned (S2)`  | Stage 2 (`v0.2.0`) — Sensitive security event alerts                      |
| **FR-ACCT-009**  | `FR`     | `Must`   | `Planned (S2)`  | Stage 2 (`v0.2.0`) — Cross-tab Web logout synchronization                 |
| **FR-COMP-001**  | `FR`     | `Must`   | `Planned (S4)`  | Stage 4 (`v0.4.0`) — Equal-weight opt-in cookie consent banner            |
| **FR-COMP-002**  | `FR`     | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — Mobile iOS ATT prompt & Android `AD_ID`              |
| **FR-COMP-003**  | `FR`     | `Must`   | `Planned (S4)`  | Stage 4 (`v0.4.0`) — Pre-signup & public Privacy/ToS routes               |
| **FR-COMP-004**  | `FR`     | `Should` | `Planned (S4)`  | Stage 4 (`v0.4.0`) — Age gating (COPPA/GDPR-K) & legal imprint            |
| **FR-COMP-005**  | `FR`     | `Must`   | `Planned (S4)`  | Stage 4 (`v0.4.0`) — In-app OSS licenses & SBOM screen                    |
| **FR-COMP-006**  | `FR`     | `Must`   | `Planned (S4)`  | Stage 4 (`v0.4.0`) — Legal version tracking & re-acceptance               |
| **FR-COMP-007**  | `FR`     | `Should` | `Planned (S4)`  | Stage 4 (`v0.4.0`) — Just-in-time permission rationale UX                 |
| **FR-COMP-008**  | `FR`     | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — Universal/App Links & deferred attribution           |
| **FR-BILL-001**  | `FR`     | `Should` | `Planned (S5)`  | Stage 5 (`v0.5.0`) — Stripe Test / StoreKit / Play adapters               |
| **FR-BILL-002**  | `FR`     | `Should` | `Planned (S5)`  | Stage 5 (`v0.5.0`) — Authoritative receipts & cross-app sync              |
| **FR-BILL-003**  | `FR`     | `Should` | `Planned (S5)`  | Stage 5 (`v0.5.0`); native mobile manage sheet polished in S8             |
| **FR-BILL-004**  | `FR`     | `Should` | `Planned (S5)`  | Stage 5 (`v0.5.0`) — Transparent pricing, VAT/tax & refund copy           |
| **FR-BILL-005**  | `FR`     | `Should` | `Planned (S5)`  | Stage 5 (`v0.5.0`) — Promo coupons, offer codes & referrals               |
| **FR-BILL-006**  | `FR`     | `Should` | `Planned (S5)`  | Stage 5 (`v0.5.0`) — Grace periods, dunning & account hold UX             |
| **FR-BILL-007**  | `FR`     | `Should` | `Planned (S5)`  | Stage 5 (`v0.5.0`) — Extensible tier quota engine (`80%`/`100%`)          |
| **FR-BILL-008**  | `FR`     | `Should` | `Planned (S5)`  | Stage 5 (`v0.5.0`) — 48h trial expiry reminders & lifecycle drip          |
| **FR-BILL-009**  | `FR`     | `Should` | `Planned (S5)`  | Stage 5 (`v0.5.0`) — Refund, dispute & Family Sharing revocation          |
| **FR-BILL-010**  | `FR`     | `Should` | `Planned (S5)`  | Stage 5 (`v0.5.0`) — Dynamic catalog SKUs & localized pricing             |
| **FR-BILL-011**  | `FR`     | `Could`  | `Planned (S5)`  | Stage 5 (`v0.5.0`) test ad units; mobile CMP binding in S8                |
| **FR-BILL-012**  | `FR`     | `Could`  | `Planned (S5)`  | Stage 5 (`v0.5.0`) — Rewarded SSV, fixed bounds & ad-free Pro             |
| **FR-NOTF-001**  | `FR`     | `Must`   | `Planned (S4)`  | Stage 4 (`v0.4.0`) — Push token lifecycle & Web Push (VAPID)              |
| **FR-NOTF-002**  | `FR`     | `Must`   | `Planned (S4)`  | Stage 4 (`v0.4.0`) — In-app notification inbox & unread badges            |
| **FR-NOTF-003**  | `FR`     | `Must`   | `Planned (S4)`  | Stage 4 (`v0.4.0`) — Channel fallback, DND & RFC 8058 unsubscribe         |
| **FR-NOTF-004**  | `FR`     | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — Live APNs & FCM mobile provider bindings             |
| **FR-UX-001**    | `FR`     | `Must`   | `Planned (S3)`  | Stage 3 (`v0.3.0`) — Onboarding checklist, templates & coach marks        |
| **FR-UX-002**    | `FR`     | `Should` | `Planned (S3)`  | Stage 3 (`v0.3.0`) — In-app What's New release changelog                  |
| **FR-UX-003**    | `FR`     | `Must`   | `Planned (S3)`  | Stage 3 (`v0.3.0`) — Presigned uploads, crop, EXIF strip & BlurHash       |
| **FR-UX-004**    | `FR`     | `Must`   | `Planned (S3)`  | Stage 3 (`v0.3.0`) — Upload quarantine & async malware scan               |
| **FR-UX-005**    | `FR`     | `Must`   | `Planned (S3)`  | Stage 3 (`v0.3.0`) — Cursor pagination, virtualized list & offline sync   |
| **FR-UX-006**    | `FR`     | `Must`   | `Planned (S3)`  | Stage 3 (`v0.3.0`) — FTS search, facets, saved presets & URL state        |
| **FR-UX-007**    | `FR`     | `Must`   | `Planned (S3)`  | Stage 3 (`v0.3.0`) — Live WS/SSE events, presence & reconnect             |
| **FR-UX-009**    | `FR`     | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — Native Share Sheets, Targets & Shortcuts             |
| **FR-UX-010**    | `FR`     | `Must`   | `Planned (S3)`  | Stage 3 (`v0.3.0`) — CSV/JSON bulk import preview & async jobs            |
| **FR-UX-011**    | `FR`     | `Must`   | `Planned (S3)`  | Stage 3 (`v0.3.0`) — Soft-delete trash restore & Undo toasts              |
| **FR-UX-012**    | `FR`     | `Should` | `Planned (S3)`  | Stage 3 (`v0.3.0`) — Server-side localized PDF document export            |
| **FR-UX-013**    | `FR`     | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — Geolocation, PostGIS radius search & maps            |
| **FR-UX-014**    | `FR`     | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — RFC 5545 `.ics` export, RRULE & reminders            |
| **FR-UX-015**    | `FR`     | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — WidgetKit, Android Glance & rich push actions        |
| **FR-UX-016**    | `FR`     | `Must`   | `Planned (S3)`  | Stage 3 (`v0.3.0`) — `Cmd/Ctrl+K` command palette & shortcuts             |
| **FR-UX-017**    | `FR`     | `Must`   | `Planned (S3)`  | Stage 3 (`v0.3.0`) — Rich Markdown editor, `@mentions` & DOMPurify        |
| **FR-UX-018**    | `FR`     | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — QR generation & native camera scanner                |
| **FR-UX-019**    | `FR`     | `Must`   | `Planned (S3)`  | Stage 3 (`v0.3.0`) — Item visibility ACLs & follow graphs                 |
| **FR-UX-020**    | `FR`     | `Must`   | `Planned (S3)`  | Stage 3 (`v0.3.0`) — Optimistic `ETag` `412` conflict UI                  |
| **FR-UX-021**    | `FR`     | `Must`   | `Planned (S3)`  | Stage 3 (`v0.3.0`) — Draft autosave & unsaved-exit guards                 |
| **FR-UX-022**    | `FR`     | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — Adaptive HLS/DASH playback, PiP & lock media         |
| **FR-UX-023**    | `FR`     | `Must`   | `Planned (S3)`  | Stage 3 (`v0.3.0`) — File downloads, Desktop dialogs & drag-drop          |
| **FR-UX-024**    | `FR`     | `Must`   | `Planned (S3)`  | Stage 3 (`v0.3.0`) — Threaded comments, reactions & activity feed         |
| **FR-UX-025**    | `FR`     | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — Platform-native haptic feedback patterns             |
| **FR-UX-026**    | `FR`     | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — Voice dictation & local Whisper STT                  |
| **FR-UX-028**    | `FR`     | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — Mobile nav stack & draft state restoration           |
| **FR-UX-029**    | `FR`     | `Must`   | `Planned (S3)`  | Stage 3 (`v0.3.0`) — Skeleton loaders & actionable empty states           |
| **FR-RTC-001**   | `FR`     | `Could`  | `Planned (S7B)` | Stage 7B (`v1.1.0`) — Pre-call device lobby & audio fallback              |
| **FR-RTC-002**   | `FR`     | `Could`  | `Planned (S7B)` | Stage 7B (`v1.1.0`) Web/Desktop in-call; mobile screen-share S8           |
| **FR-RTC-003**   | `FR`     | `Could`  | `Planned (S7B)` | Stage 7B (`v1.1.0`) — Multi-party SFU rooms & ICE restart                 |
| **FR-RTC-004**   | `FR`     | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — iOS CallKit/PushKit & Android ConnectionService      |
| **FR-RTC-005**   | `FR`     | `Could`  | `Planned (S7B)` | Stage 7B (`v1.1.0`) — Call recording consent & active banner              |
| **FR-AI-001**    | `FR`     | `Should` | `Planned (S7A)` | Stage 7A (`v1.1.0`) — EU AI Act Art. 50 disclosure & provenance           |
| **FR-AI-002**    | `FR`     | `Should` | `Planned (S7A)` | Stage 7A (`v1.1.0`) — Inference subprocessor disclosure & purge           |
| **FR-AI-003**    | `FR`     | `Should` | `Planned (S7A)` | Stage 7A (`v1.1.0`) — HITL approval gate for AI write tool calls          |
| **FR-AI-004**    | `FR`     | `Should` | `Planned (S7A)` | Stage 7A (`v1.1.0`) — Tenant/ACL RAG citations & floor refusal            |
| **FR-AI-005**    | `FR`     | `Should` | `Planned (S7A)` | Stage 7A (`v1.1.0`) — SSE token streaming, stop/regen & feedback          |
| **FR-AI-006**    | `FR`     | `Should` | `Planned (S7A)` | Stage 7A (`v1.1.0`) — AI token/rate meters on `FR-BILL-007`               |
| **FR-TEN-001**   | `FR`     | `Must`   | `Planned (S3)`  | Stage 3 (`v0.3.0`) — Multi-tenant orgs, invites, roles & seats            |
| **FR-TEN-002**   | `FR`     | `Must`   | `Planned (S3)`  | Stage 3 (`v0.3.0`) — Partitioned hash-chained `audit_logs`                |
| **FR-TEN-003**   | `FR`     | `Must`   | `Planned (S6)`  | Incremental: Users/Audit S3 -> Moderation/DLQ S4 -> Flags/Replay S6       |
| **FR-TEN-004**   | `FR`     | `Must`   | `Planned (S4)`  | Stage 4 (`v0.4.0`) — Scoped API keys & HMAC outbound webhooks             |
| **FR-SUP-001**   | `FR`     | `Must`   | `Planned (S4)`  | Stage 4 (`v0.4.0`) — UGC reporting, user blocking & mod queue             |
| **FR-SUP-002**   | `FR`     | `Must`   | `Planned (S4)`  | Stage 4 (`v0.4.0`) — In-app support/bug tickets with trace context        |
| **FR-SUP-004**   | `FR`     | `Must`   | `Planned (S4)`  | Stage 4 (`v0.4.0`) — Searchable help center & FAQ knowledge base          |
| **FR-SUP-006**   | `FR`     | `Must`   | `Planned (S6)`  | Stage 6 (`v1.0.0`) — Backend-driven minimum client force-update           |
| **FR-SUP-007**   | `FR`     | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — Throttled SKStoreReview / Play In-App Review         |
| **FR-SUP-008**   | `FR`     | `Must`   | `Planned (S4)`  | Stage 4 (`v0.4.0`) — Non-disruptive Web Service Worker reload toast       |
| **FR-SUP-009**   | `FR`     | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — Signed Desktop update feed & prompt                  |
| **NFR-SEC-002**  | `NFR`    | `Must`   | `Planned (S2)`  | Stage 2 (`v0.2.0`) — Secure token storage & logout cache/draft purge      |
| **NFR-SEC-004**  | `NFR`    | `Must`   | `Planned (S2)`  | Stage 2 (`v0.2.0`) — Zero-downtime JWKS `kid` & webhook rollover          |
| **NFR-SEC-013**  | `NFR`    | `Must`   | `Planned (S4)`  | Stage 4 (`v0.4.0`) — Inbound webhook HMAC verification & dedup            |
| **NFR-SEC-014**  | `NFR`    | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — Mobile switcher blur & Android `FLAG_SECURE`         |
| **NFR-SEC-015**  | `NFR`    | `Should` | `Planned (S7A)` | Stage 7A (`v1.1.0`) — AI prompt-injection & output safety suite           |
| **NFR-SEC-016**  | `NFR`    | `Should` | `Planned (S4)`  | Stage 4 (`v0.4.0`) — `AttestationProvider` (Turnstile/App Attest)         |
| **NFR-PRV-002**  | `NFR`    | `Should` | `Planned (S7A)` | Stage 7A (`v1.1.0`) — PII redaction & zero third-party AI training        |
| **NFR-PRV-004**  | `NFR`    | `Must`   | `Planned (S6)`  | Stage 6 (`v1.0.0`) — Scheduled TTL purge & `ffapp_retention` drops        |
| **NFR-PRV-005**  | `NFR`    | `Must`   | `Planned (S3)`  | Stage 3 (`v0.3.0`) — Automated EXIF/GPS media metadata stripping          |
| **NFR-PERF-001** | `NFR`    | `Should` | `Planned (S6)`  | Stage 6 (`v1.0.0`) — Web CWV Lighthouse CI, virtual list & mobile RSS     |
| **NFR-PERF-004** | `NFR`    | `Could`  | `Planned (S7B)` | Stage 7B (`v1.1.0`) — WebRTC `getStats()` QoS & adaptive bitrate          |
| **NFR-REL-002**  | `NFR`    | `Must`   | `Planned (S6)`  | Stage 6 (`v1.0.0`) — Outbound timeouts, jittered backoff & breakers       |
| **NFR-REL-003**  | `NFR`    | `Must`   | `Planned (S6)`  | Stage 6 (`v1.0.0`) — Encrypted backups & `< 60s` restore drill            |
| **NFR-REL-005**  | `NFR`    | `Should` | `Planned (S6)`  | Stage 6 (`v1.0.0`) — ModSecurity OWASP CRS WAF & DDoS flood tests         |
| **NFR-OBS-003**  | `NFR`    | `Should` | `Planned (S6)`  | Stage 6 (`v1.0.0`) — Product analytics taxonomy, masked replay & flags    |
| **NFR-OBS-004**  | `NFR`    | `Should` | `Planned (S7A)` | Stage 7A (`v1.1.0`) — AI retrieval `Recall@k`/MRR & safety CI evals       |
| **ARC-006**      | `ARC`    | `Must`   | `Planned (S3)`  | Stage 3 (`v0.3.0`) — Multi-tenant query/RLS & hash-chained audits         |
| **ARC-007**      | `ARC`    | `Should` | `Planned (S5)`  | Stage 5 (`v0.5.0`) — Unified cross-platform entitlement state machine     |
| **ARC-009**      | `ARC`    | `Must`   | `Planned (S4)`  | Incremental: Redis/BullMQ queue in S2 -> media jobs S3 -> DLQ/webhooks S4 |
| **ARC-010**      | `ARC`    | `Must`   | `Planned (S3)`  | Stage 3 (`v0.3.0`) — Direct-to-S3 quarantine, transcode & AV scan         |
| **ARC-012**      | `ARC`    | `Could`  | `Planned (S7B)` | Stage 7B (`v1.1.0`) — WebRTC signaling, `coturn` & LiveKit SFU            |
| **ARC-013**      | `ARC`    | `Should` | `Planned (S7A)` | Stage 7A (`v1.1.0`) — Tenant-isolated AI/RAG & tool-call firewall         |
| **TEC-008**      | `TEC`    | `Should` | `Planned (S4)`  | Stage 4 (`v0.4.0`) — Next.js `generateMetadata`, JSON-LD & SW tooling     |
| **TEC-013**      | `TEC`    | `Must`   | `Planned (S3)`  | Incremental: `libphonenumber` in S2 -> DOMPurify/FTS/BlurHash/PDF in S3   |
| **TEC-015**      | `TEC`    | `Must`   | `Planned (S6)`  | Incremental: `rotate-jwks` runbook S4 -> encrypted backup/restore S6      |
| **TEC-017**      | `TEC`    | `Must`   | `Planned (S6)`  | Stage 6 (`v1.0.0`) — Crash symbolication maps/dSYM/R8 pipeline            |
| **TEC-018**      | `TEC`    | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — TestFlight & Google Play CI release templates        |
| **TEC-019**      | `TEC`    | `Could`  | `Planned (S8)`  | Incremental: `/ads.txt` S5 -> Apple AASA & Android `assetlinks.json` S8   |
| **TEC-020**      | `TEC`    | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — ASO metadata & dev cert renewal checklist            |

---

## 4. Maintenance Rule (Per-Stage Exit Gate)

At the close of every roadmap stage (`S2`–`S8`), update **both**:

1. The `Status` column in [functional-requirements.md](./functional-requirements.md), [non-functional-requirements.md](./non-functional-requirements.md), and [architectural-technical-requirements.md](./architectural-technical-requirements.md).
2. This tracker (`docs/requirements/implementation-status.md`) alongside the stage verification report in [`docs/design/`](../design/README.md).
