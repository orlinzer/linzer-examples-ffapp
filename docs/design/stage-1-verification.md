# Stage 0 & Stage 1 Verification Report (`v0.1.0` Walking Skeleton)

This document records all automated test, boundary, Helm/Kubernetes, and live end-to-end Docker Compose verification results for **Stage 0 (`v0.0.1`)** and **Stage 1 (`v0.1.0` — Walking Skeleton & Core DevEx Foundation)** across all 8 repositories of **Linzer Examples Full Featured Application** (**Linzer Hub**).

---

## 1. Automated Repository Test & Boundary Matrix (`./run.sh test`)

Executed `./run.sh test` across all 6 TypeScript repositories (`6` builds/typechecks, `3` `dependency-cruiser` structural checks, and `13` Vitest suites totaling `30` passing tests):

| Repository                          | Structural / Boundary Check                                                              | Build / Typecheck                                         | Unit / Integration Tests                                                                        | Status |
| ----------------------------------- | ---------------------------------------------------------------------------------------- | --------------------------------------------------------- | ----------------------------------------------------------------------------------------------- | ------ |
| **`linzer-examples-ffapp-shared`**  | `depcruise`: `0` violations (`63` modules, `70` deps across Layers 0, 1, 2)              | `tsc` across all 5 `@ffapp/*` packages                    | `5` files, `12 / 12` tests (contracts, WCAG AA tokens, API client, i18n/consent/Intl, `ui-web`) | `Pass` |
| **`linzer-examples-ffapp-bl`**      | `depcruise`: `0` Hexagonal violations (`src/domain` & `src/ports` pure TS, `31` modules) | `tsc` build + `--noEmit`                                  | `3` files, `8 / 8` tests (domain policies, fail-fast env, timing-safe internal token guard)     | `Pass` |
| **`linzer-examples-ffapp-gw`**      | `depcruise`: `0` DB-driver violations (`25` modules; zero `pg`/`drizzle`)                | `tsc` build + `--noEmit` + `openapi.json` (`3.1.0`)       | `2` files, `4 / 4` tests (fail-fast env, live Fastify <-> mock `-bl` routes & RFC 9457 `404`)   | `Pass` |
| **`linzer-examples-ffapp-desktop`** | Locked `NFR-SEC-017` `BrowserWindow` + 7-channel Zod IPC allowlist verified              | `tsc` + `electron-vite build` (main + preload + renderer) | `1` file, `3 / 3` security tests (`contextIsolation`/`sandbox`, URL blocks, IPC schemas)        | `Pass` |
| **`linzer-examples-ffapp-mobile`**  | iOS ATS/PrivacyInfo + Android `allowBackup=false`/NSC Config Plugin verified             | `tsc --noEmit` (Expo 52 + RN 0.76)                        | `1` file, `2 / 2` tests (hardened security plugin outputs, RN tokens & `@ffapp/core`)           | `Pass` |
| **`linzer-examples-ffapp-web`**     | Zero-flash theme script + SSR `<->` Gateway + interactive LTR/RTL toggle                 | `tsc --noEmit` + `next build` (`137 kB` First Load JS)    | `1` file, `1 / 1` test (`ClientHome` SSR + `en`/`he` RTL + dark/light switch)                   | `Pass` |

---

## 2. Live Docker Compose & End-to-End Integration Checks

### 2.1 Container Health & Idempotent Seeding (`./run.sh start` & `./run.sh seed`)

- **All `9` `base` containers healthy:** `nginx`, `postgres` (`pgvector/pgvector:pg17` + PostGIS), `pgbouncer` (`v1.23.1-p3`, `scram-sha-256`, transaction pool), `redis` (`7.4-alpine`), `minio` (`cgr.dev/chainguard/minio:latest` via `infra/minio/Dockerfile`), `mailpit` (`v1.22`), `bl` (internal `:4100` on `ffapp_internal`), `gw` (`:4000`), and `web` (`:3000`).
- **Database Migrations & Deterministic Seed (`./run.sh seed` executed twice sequentially):**
  - Run 1: `Applied migration 0001_stage1_init.sql` -> `Seed complete: 6 personas and 2 workspaces verified idempotently.`
  - Run 2: `Migration 0001_stage1_init.sql already applied (skipping)` -> `Seed complete: 6 personas and 2 workspaces verified idempotently.`
- **Network Isolation Verified:** Direct host connection to `http://127.0.0.1:4100/internal/v1/healthz` (`-bl`) refused cleanly; `-bl` is reachable exclusively over `ffapp_internal` from `-gw` with valid `X-Internal-Service-Token`.

### 2.2 Live HTTPS Endpoint Probes (`https://localhost:8443` via Nginx TLS Edge)

| Route                       | Method | HTTP Status | Verified Result                                                                                                 |
| --------------------------- | ------ | ----------- | --------------------------------------------------------------------------------------------------------------- |
| `/healthz`                  | `GET`  | `200`       | `{"status":"ok","service":"linzer-examples-ffapp-gw","version":"0.1.0",...}`                                    |
| `/readyz`                   | `GET`  | `200`       | `status: "ok"` with `redis`, `business_logic`, `postgres`, and `minio` all reporting `ok`                       |
| `/api/v1/meta`              | `GET`  | `200`       | `product: "Linzer Hub"`, `-gw` -> `-bl` round-trip reporting `seeded_personas: 6`, `seeded_workspaces: 2`       |
| `/api/v1/config`            | `GET`  | `200`       | `maintenance_mode: false`, `legal_versions: { terms: "1.0.0", privacy: "1.0.0" }`, 4 DB flags                   |
| `/api/v1/openapi.json`      | `GET`  | `200`       | Valid `openapi: "3.1.0"` document (`@ffapp/api-client` types regenerated via `openapi-typescript`)              |
| `/.well-known/jwks.json`    | `GET`  | `200`       | `{"keys":[]}`                                                                                                   |
| `/.well-known/security.txt` | `GET`  | `200`       | RFC 9116 contact & canonical URL text payload                                                                   |
| `/api/v1/does-not-exist`    | `GET`  | `404`       | `Content-Type: application/problem+json` RFC 9457 payload (`error_code: "NOT_FOUND"`) + `X-Frame-Options: DENY` |
| `/` (Next.js SSR)           | `GET`  | `200`       | Server-rendered HTML containing `Linzer Hub`, `-gw`/`-bl` metadata, and `Seeded Test Personas`                  |

### 2.3 Live Memory Budget Audit (`./run.sh verify-ram`, `NFR-PERF-002`)

| Container                  |   Live RSS Usage |                Compose Hard Limit |
| -------------------------- | ---------------: | --------------------------------: |
| `linzer-ffapp-postgres-1`  |      `69.93 MiB` |                         `448 MiB` |
| `linzer-ffapp-bl-1`        |      `48.57 MiB` |                         `384 MiB` |
| `linzer-ffapp-gw-1`        |      `44.92 MiB` |                         `256 MiB` |
| `linzer-ffapp-minio-1`     |      `44.55 MiB` |                         `224 MiB` |
| `linzer-ffapp-web-1`       |      `43.69 MiB` |                         `320 MiB` |
| `linzer-ffapp-nginx-1`     |      `28.07 MiB` |                          `96 MiB` |
| `linzer-ffapp-mailpit-1`   |       `6.78 MiB` |                          `64 MiB` |
| `linzer-ffapp-redis-1`     |       `4.11 MiB` |                          `96 MiB` |
| `linzer-ffapp-pgbouncer-1` |       `1.98 MiB` |                          `64 MiB` |
| **Total Live `base` RSS**  | **`292.59 MiB`** | **`2,048 MiB` (`1,952 MiB` sum)** |

---

## 3. Kubernetes, Helm, Nginx & Script Checks

- **Helm 3 & Kubernetes (`./run.sh deploy-lint`):**
  - `helm lint --strict .`: `1 chart(s) linted, 0 chart(s) failed`
  - `kubeconform -strict -ignore-missing-schemas -summary` (`values-local-k3s.yaml`): `Valid: 13, Invalid: 0, Errors: 0, Skipped: 0`
  - `kubeconform -strict -ignore-missing-schemas -summary` (`values-prod.yaml`): `Valid: 23, Invalid: 0, Errors: 0, Skipped: 1` (`ExternalSecret` CRD)
- **Nginx & Compose Config:** `nginx -T` syntax check passed (`nginx:1.27-alpine`), and `docker compose config` passed for `base` plus all 4 opt-in profiles (`observability`, `ai`, `rtc`, `security`).
- **Workspace CLI & Formatting:** `./run.sh validate-sh` passed across all `15` POSIX scripts, and `./run.sh validate-md` passed with Prettier formatting.

---

## 4. Stage 0 & Stage 1 Requirement Exit Gate (`v0.1.0`)

All **177** implementation requirements are tracked individually in [implementation-status.md](../requirements/implementation-status.md) and inside the `Status` column of each specification table in [`docs/requirements/`](../requirements/README.md):

- **Fully Implemented (`14` requirements — `Implemented (v0.1.0)`):**
  - `FR-COMP-009`
  - `NFR-SEC-017`, `NFR-PERF-002`
  - `ARC-001`, `ARC-003`, `ARC-004`, `ARC-015`, `ARC-017`, `ARC-018`
  - `TEC-001`, `TEC-002`, `TEC-004`, `TEC-024`, `TEC-025`
- **Live Stage 1 Foundations (`42` requirements — `Partial (v0.1.0 -> S2–S8)`):** `FR-UX-008`, `FR-UX-027`, `FR-SUP-003`, `FR-SUP-005`; `NFR-SEC-001`, `003`, `005`–`012`, `NFR-PRV-001`, `003`, `NFR-A11Y-001`, `NFR-I18N-001`, `NFR-PERF-003`, `NFR-REL-001`, `004`, `NFR-OBS-001`, `002`; `ARC-002`, `005`, `008`, `011`, `014`, `016`; `TEC-003`, `005`–`007`, `009`–`012`, `014`, `016`, `021`–`023` (see exact code/test evidence and remaining target stages in [implementation-status.md](../requirements/implementation-status.md)).

Cleared to proceed to **Stage 2 (`v0.2.0` — Identity, Sessions, RBAC & Account Lifecycle)**.
