# Stage 8 Verification Report (`v1.2.0` — Native OS Polish & Store Readiness)

**Date:** 2026-12-10
**Milestone:** Stage 8 (`v1.2.0`) — Domain Extensions, Native OS Integrations, PostGIS Proximity, RFC 5545 Calendar `.ics`, Apple/Android Universal & Deep Links, Store Review & Launch Readiness (`177 / 177` requirements `Implemented`, `0` Partial, `0` Planned).
**Host:** Linux x86_64 Docker Compose (9 base containers, low-spec laptop RAM budget enforced at `2048 MiB`).

---

## 1. Executive Summary

Stage 8 implements the final `28` requirements (`21` Planned + `7` Partial foundations) across `@ffapp/shared`, `linzer-examples-bl`, `linzer-examples-gw`, `linzer-examples-web`, `linzer-examples-desktop`, `linzer-examples-mobile`, and `linzer-examples-ffapp`, bringing the project to **100% completion (`177 / 177` Implemented)** across Functional (`97 FR`), Non-Functional (`37 NFR`), Architectural (`18 ARC`), and Technical (`25 TEC`) categories.

All unit tests, integration tests, Next.js SSR build, Electron desktop Vite build, dependency-boundary checks (`dependency-cruiser`), Helm/Kubernetes manifests, shell script linting, idempotent PostgreSQL + PostGIS migrations (`0009_stage8_extensions.sql`), live HTTPS end-to-end checks (`https://localhost:8443`), audit-log immutability checks, and Docker Compose RSS budget checks passed with zero errors.

---

## 2. Automated Test Suite & Dependency Boundaries (`./run.sh test`)

Executed `./linzer-examples-ffapp/run.sh test` across all packages and applications:

| Repository / Package               | Test Command / Suite           | Observed Result                          | Boundary & Build Verification                                                                                                        |
| :--------------------------------- | :----------------------------- | :--------------------------------------- | :----------------------------------------------------------------------------------------------------------------------------------- |
| **`linzer-examples-ffapp-shared`** | Vitest (`packages/*`)          | `5` test files, `37 / 37` tests passed   | `dependency-cruiser`: `0` violations (`129` modules, `267` dependencies)                                                             |
| **`linzer-examples-bl`**           | Vitest (`test/*`)              | `11` test files, `43 / 43` tests passed  | `dependency-cruiser`: `0` violations (`98` modules, `275` dependencies)                                                              |
| **`linzer-examples-gw`**           | Vitest (`test/*`)              | `10` test files, `25 / 25` tests passed  | `dependency-cruiser`: `0` violations (`50` modules, `159` dependencies); OpenAPI export & `@ffapp/api-client` codegen passed         |
| **`linzer-examples-desktop`**      | Vitest + `electron-vite build` | `1` test file, `4 / 4` tests passed      | Main `7.88 kB`, preload `1.43 kB`, renderer `1,099.70 kB`                                                                            |
| **`linzer-examples-mobile`**       | Vitest (`test/mobile.test.ts`) | `1` test file, `6 / 6` tests passed      | Hardened iOS `Info.plist` / `SKAdNetworkItems` / `UIBackgroundModes`, Android R8 & foreground service, `mobile-release.yml` verified |
| **`linzer-examples-web`**          | Vitest + `next build`          | `2` test files, `3 / 3` tests passed     | Production `next build` passed (`/` `178 kB`, `10` static + SSR/API routes)                                                          |
| **Workspace Total**                | `./run.sh test`                | **`30` files, `118 / 118` tests passed** | Zero failing, skipped, or relaxed assertions                                                                                         |

---

## 3. Infrastructure, Helm/Kubernetes & Shell Validation

- **Shell Script Validation (`./run.sh validate-sh`):** POSIX `sh -n` syntax validation passed across all `18` shell scripts (`0` errors).
- **Kubernetes & Helm Validation (`./run.sh deploy-lint`):**
  - `helm lint`: `1` chart linted, `0` failed.
  - `kubeconform`: `13` valid (`0` errors) on base manifests; `23` valid, `1` skipped, `0` errors on rendered chart manifests.
- **Database Migration & Idempotency (`./run.sh seed` run twice):**
  - Run 1 applied `0009_stage8_extensions.sql` (`items.geo_label`, `items.geo_location geography(Point, 4326)`, GIST index `idx_items_geo_location`, `deferred_attributions` table + grants) and seeded `San Francisco HQ` PostGIS coordinates on item `...401`.
  - Run 2 skipped `0001` through `0009` idempotently with zero duplicate-row errors.
- **Audit Log Immutability Check:** Executing `DELETE FROM audit_logs;` as application role `ffapp_app` returned `ERROR: permission denied for table audit_logs` (`NFR-SEC-014`).

---

## 4. Live Stack End-to-End Verification (`https://localhost:8443`)

Verified live running Docker Compose stack (`v1.2.0`, `stage-8`) via end-to-end suite against the Nginx TLS ingress (`https://localhost:8443`):

| Assertion                            | Verified Behaviour                                                                           | Result |
| :----------------------------------- | :------------------------------------------------------------------------------------------- | :----- |
| **Version & Stage Health**           | `/health` reports app version `1.2.0` and stage `stage-8` across all `9/9` base containers   | Passed |
| **Apple Universal Links (`AASA`)**   | `GET /.well-known/apple-app-site-association` returns `200 application/json`                 | Passed |
| **Android App Links**                | `GET /.well-known/assetlinks.json` returns `200 application/json`                            | Passed |
| **PostGIS Proximity Search & RBAC**  | Geo search returns seeded entity within `< 500 m`; cross-tenant request returns `403`        | Passed |
| **RFC 5545 Calendar `.ics` & RRULE** | Calendar export generates valid `.ics` payload and expands `3` recurring `RRULE` occurrences | Passed |
| **Sign in with Apple OIDC**          | Sign in with Apple start endpoint issues OIDC authorization redirect/state cleanly           | Passed |
| **Local Whisper Voice STT**          | Audio transcription endpoint returns verified text (`Stage 8 voice memo verified`)           | Passed |
| **Deferred Attribution Link Claim**  | Idempotent create/claim flow persists & claims attribution token without duplicates          | Passed |

---

## 5. Memory Budget Verification (`./run.sh verify-ram`)

Total live RSS across all `9` healthy base containers: **`425.26 MiB`** (budget ceiling: `2048 MiB`).

| Container            | Live RSS Usage   | Container Memory Limit            |
| :------------------- | :--------------- | :-------------------------------- |
| `postgres`           | `114.8 MiB`      | `448 MiB`                         |
| `bl`                 | `71.63 MiB`      | `384 MiB`                         |
| `minio`              | `54.15 MiB`      | `224 MiB`                         |
| `gw`                 | `52.11 MiB`      | `256 MiB`                         |
| `web`                | `49.86 MiB`      | `320 MiB`                         |
| `mailpit`            | `43.52 MiB`      | `64 MiB`                          |
| `nginx`              | `26.65 MiB`      | `96 MiB`                          |
| `redis`              | `9.398 MiB`      | `96 MiB`                          |
| `pgbouncer`          | `3.137 MiB`      | `64 MiB`                          |
| **Total Base Stack** | **`425.26 MiB`** | **`2048 MiB` (`20.8%` utilized)** |

---

## 6. Store & Commercial Readiness Deliverables

- **Store Review Notes:** [docs/store/store-review-notes.md](../store/store-review-notes.md) (`TEC-010` — App Store & Google Play reviewer credentials, biometric/passkey & ATT notes, background modes justification).
- **Commercial Launch Checklist:** [docs/store/commercial-launch-checklist.md](../store/commercial-launch-checklist.md) (`TEC-020` — signing keys, release automation, observability alerts, legal/compliance sign-offs).
