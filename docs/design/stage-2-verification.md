# Stage 2 Verification Report (`v0.2.0` Identity, Sessions, RBAC & Account Lifecycle)

This document records all automated build, boundary, unit/integration test, and live Docker Compose end-to-end verification results for **Stage 2 (`v0.2.0` — Identity, Sessions, RBAC & Account Lifecycle)** across **Linzer Examples Full Featured Application** (**Linzer Hub**).

---

## 1. Automated Repository Test & Boundary Matrix (`./run.sh test`)

Executed `./run.sh test` across all 6 TypeScript repositories (`6` builds/typechecks, `3` `dependency-cruiser` boundary audits, and `15` Vitest suites totaling `45` passing tests):

| Repository                          | Structural / Boundary Check                                                               | Build / Typecheck                                                          | Unit / Integration Tests                                                                                 | Status |
| ----------------------------------- | ----------------------------------------------------------------------------------------- | -------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------- | ------ |
| **`linzer-examples-ffapp-shared`**  | `depcruise`: `0` violations (`72` modules, `90` deps across Layers 0, 1, 2)               | `tsc` build + `--noEmit` across all 5 `@ffapp/*` packages                  | `5` files, `16 / 16` tests (`contrast`, `contracts`, `api-client`, `core` store/redirect, `ui-web` auth) | `Pass` |
| **`linzer-examples-ffapp-bl`**      | `depcruise`: `0` Hexagonal violations (`49` modules, `91` deps; domain/ports pure TS)     | `tsc -p tsconfig.build.json` + `tsc --noEmit`                              | `4` files, `16 / 16` tests (`domain` 3, `env` 2, `internal-guard` 3, `auth-domain` 8)                    | `Pass` |
| **`linzer-examples-ffapp-gw`**      | `depcruise`: `0` DB-driver violations (`31` modules, `69` deps; zero `pg`/`drizzle`)      | `tsc` + `--noEmit` + `openapi.json` (`3.1.0`, `38` paths)                  | `3` files, `7 / 7` tests (`env` 2, `auth-edge.integration` 3, `gw.integration` 2)                        | `Pass` |
| **`linzer-examples-ffapp-desktop`** | Electron `safeStorage` + scoped purge + `NFR-SEC-017` locked `BrowserWindow` & 7 IPCs     | `tsc --noEmit` + `electron-vite build` (main, preload, renderer)           | `1` file, `3 / 3` security tests (`security.test.ts`)                                                    | `Pass` |
| **`linzer-examples-ffapp-mobile`**  | Hardened iOS/Android config plugin + `@ffapp/core` session store                          | `tsc --noEmit`                                                             | `1` file, `2 / 2` tests (`mobile.test.ts`)                                                               | `Pass` |
| **`linzer-examples-ffapp-web`**     | Same-origin proxy auth dashboard + `/account-deletion` SSR/static route + health endpoint | `tsc --noEmit` + `next build` (`/` `144 kB`, `/account-deletion` `126 kB`) | `1` file, `1 / 1` test (`web.test.tsx`)                                                                  | `Pass` |

---

## 2. Live Docker Compose & End-to-End Integration Checks

### 2.1 Migrations, Idempotent Seed & Stack Health (`./run.sh start` & `./run.sh seed`)

- **All `9` `base` containers healthy:** `nginx`, `postgres`, `pgbouncer`, `redis`, `minio`, `mailpit`, `bl`, `gw`, and `web`.
- **Migrations & Seed:** `0001_stage1_init.sql` and `0002_stage2_identity.sql` applied; re-running `./run.sh seed` skipped both cleanly and verified `Seed complete: 6 personas and 2 workspaces verified idempotently.`
- **Live Metadata Check (`GET https://localhost:8443/api/v1/meta`):** Returned `version: "0.2.0"`, `stage: "stage-2"`, `seeded_personas: 6`, `seeded_workspaces: 2` (`isNull(deletedAt)` keeps soft-deleted users excluded from active counts).

### 2.2 Live Stage 2 End-to-End Auth & Lifecycle Assertions (`https://localhost:8443`)

| Capability Verified Over Live TLS Proxy (`nginx` -> `gw` -> `bl`)      | Method & Route                                                  | HTTP Status & Verified Behavior                                                                                       |
| ---------------------------------------------------------------------- | --------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------- |
| **Live Ed25519 JWKS Publication (`NFR-SEC-004`)**                      | `GET /.well-known/jwks.json`                                    | `200` — Live active `Ed25519` JWK (`keys.length >= 1`) served from `-gw`                                              |
| **Account Registration + Mailpit SMTP (`FR-ACCT-003`, `TEC-009`)**     | `POST /api/v1/auth/register` -> Mailpit -> `verify-email`       | `201` signup -> Mailpit container captured verification email -> `200` email verification sets `email_verified: true` |
| **TOTP MFA Enrollment & Login Enforcement (`FR-AUTH-004`)**            | `POST /api/v1/auth/mfa/totp/setup`, `verify`, `/auth/login`     | `200` setup (`8` recovery codes) -> `200` verify -> `401` login without code -> `200` login with valid TOTP code      |
| **Refresh Token Rotation & Family Revocation (`FR-ACCT-001`)**         | `POST /api/v1/auth/refresh`                                     | `200` rotation (`rt1` -> `rt2`) -> replaying stale `rt1` returns `401` and revokes entire family (`rt2` -> `401`)     |
| **Async BullMQ GDPR Export + MinIO (`FR-ACCT-005`, `ARC-009`)**        | `POST /api/v1/me/export` -> poll `GET /api/v1/me/export/:id`    | `201` enqueued -> completed worker job with inline CSV containing user email and `exports/` MinIO `object_key`        |
| **Self-Service Account Deletion (`FR-ACCT-004`)**                      | `GET /account-deletion` & `DELETE /api/v1/me`                   | `200` public deletion page + `200` soft-delete (`seeded_personas` remains `6`)                                        |
| **Cookie Auth & CSRF Enforcement (`NFR-SEC-003`)**                     | `POST /api/v1/auth/login` -> `POST /api/v1/auth/logout`         | `200` sets `ffapp_access` + `ffapp_csrf`; mismatched `x-csrf-token` returns `403`                                     |
| **Server-Side RBAC Check (`FR-AUTH-003`)**                             | `GET /api/v1/workspaces/:id/rbac-check?action=workspace:manage` | `200` (`allowed: true`) for `pro@linzerhub.local` owner; `403` for non-member `free@linzerhub.local`                  |
| **Guest Session & Atomic Migration (`FR-AUTH-007`)**                   | `POST /api/v1/auth/guest` -> `POST /api/v1/auth/guest/migrate`  | `201` (`is_guest: true`) -> `200` (`is_guest: false`) preserving user record                                          |
| **Mock OIDC PKCE + Safe `redirect_to` (`FR-AUTH-002`, `FR-AUTH-009`)** | `GET /auth/oauth/mock_oidc/start` -> `POST .../callback`        | `200` with PKCE `code_verifier` validation and safe relative `redirect_to` (`/w/linzer-public-showcase`)              |
| **SMS E.164 & Country Allowlist (`FR-AUTH-006`)**                      | `POST /api/v1/auth/sms-otp/request`                             | `200` normalizes `+1 (415) 555-2671` -> `+14155552671`; disallowed country (`+81 3-5555-0100`) rejected with `403`    |
| **Direct Web Health Probe**                                            | `GET http://127.0.0.1:3000/api/health`                          | `200` OK                                                                                                              |

### 2.3 Live Memory Budget Audit (`./run.sh verify-ram`, `NFR-PERF-002`)

| Container                  |   Live RSS Usage |                Compose Hard Limit |
| -------------------------- | ---------------: | --------------------------------: |
| `linzer-ffapp-bl-1`        |      `66.70 MiB` |                         `384 MiB` |
| `linzer-ffapp-minio-1`     |      `52.94 MiB` |                         `224 MiB` |
| `linzer-ffapp-postgres-1`  |      `50.06 MiB` |                         `448 MiB` |
| `linzer-ffapp-gw-1`        |      `45.97 MiB` |                         `256 MiB` |
| `linzer-ffapp-web-1`       |      `42.96 MiB` |                         `320 MiB` |
| `linzer-ffapp-mailpit-1`   |      `40.57 MiB` |                          `64 MiB` |
| `linzer-ffapp-nginx-1`     |      `21.40 MiB` |                          `96 MiB` |
| `linzer-ffapp-redis-1`     |       `5.15 MiB` |                          `96 MiB` |
| `linzer-ffapp-pgbouncer-1` |       `1.88 MiB` |                          `64 MiB` |
| **Total Live `base` RSS**  | **`327.63 MiB`** | **`2,048 MiB` (`1,952 MiB` sum)** |

---

## 3. Stage 2 Requirement Exit Gate (`v0.2.0`)

All **177** implementation requirements are tracked individually in [implementation-status.md](../requirements/implementation-status.md) and inside each specification suite in [`docs/requirements/`](../requirements/README.md):

- **Baseline `v0.1.0` Implemented (`14` requirements):** `FR-COMP-009`, `NFR-SEC-017`, `NFR-PERF-002`, `ARC-001`, `ARC-003`, `ARC-004`, `ARC-015`, `ARC-017`, `ARC-018`, `TEC-001`, `TEC-002`, `TEC-004`, `TEC-024`, `TEC-025`.
- **Newly Completed in Stage 2 (`24` requirements — `Implemented (v0.2.0)`):**
  - `FR-AUTH-001`, `FR-AUTH-002`, `FR-AUTH-003`, `FR-AUTH-004`, `FR-AUTH-006`, `FR-AUTH-007`, `FR-AUTH-009`
  - `FR-ACCT-001`, `FR-ACCT-002`, `FR-ACCT-003`, `FR-ACCT-004`, `FR-ACCT-005`, `FR-ACCT-006`, `FR-ACCT-007`, `FR-ACCT-008`, `FR-ACCT-009`
  - `NFR-SEC-001`, `NFR-SEC-002`, `NFR-SEC-003`, `NFR-SEC-004`, `NFR-SEC-007`, `NFR-SEC-009`, `NFR-SEC-010`
  - `ARC-005`
- **Active Partial Foundations (`38` requirements — `v0.1.0`/`v0.2.0 -> S3–S8`)** & **Planned Remaining Stages (`101` requirements — `S3–S8`):** Zero Stage 2 items remain open (`0` remaining `S2`). Ready for **Stage 3 (`v0.3.0` — Core Workspace UX, Multi-Tenancy, Media & Real-Time)**.
