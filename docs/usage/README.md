# Usage & Getting Started — Linzer Hub (`linzer-examples-ffapp`)

This guide explains how to clone, configure, start, inspect, seed, verify, and operate **Linzer Hub** (`linzer-examples-ffapp`) locally using Docker Compose and the root `./run.sh` workflow.

For multi-submodule TypeScript development, native Electron/Expo clients, OpenAPI codegen, and Kubernetes/Helm deployment, see [Local Development, Clients & Deployment](./local-development.md).

---

## Table of Contents

1. [What Is Available Today (`v1.2.0`)](#1-what-is-available-today-v120)
2. [Prerequisites](#2-prerequisites)
3. [Quickstart (5 Minutes)](#3-quickstart-5-minutes)
4. [Services, Ports & Endpoints Reference](#4-services-ports--endpoints-reference)
5. [Live Smoke Tests & API Discovery](#5-live-smoke-tests--api-discovery)
6. [Seeded Data & Test Personas](#6-seeded-data--test-personas)
7. [CLI Reference (`./run.sh`) & Optional Compose Profiles](#7-cli-reference-runsh--optional-compose-profiles)
8. [Environment Configuration (`.env`)](#8-environment-configuration-env)
9. [Troubleshooting FAQ](#9-troubleshooting-faq)

---

## 1. What Is Available Today (`v1.2.0`)

The project is currently at **Stage 8 (`v1.2.0` — Native OS Polish & Store Readiness; `177 / 177` requirements `Implemented`)**:

- **Live End-to-End Stack:** Nginx TLS edge (`https://localhost:8443` with `/.well-known/apple-app-site-association` & `/.well-known/assetlinks.json`, unbuffered `/api/v1/workspaces/*/ai/chat` SSE streaming, HSTS + `Permissions-Policy`, Gzip, `limit_req` rate limiting, OWASP edge WAF blocking SQLi/XSS/LFI, `/_next/static/` immutable caching, and `wss://localhost:8443/ws` WebSocket + `rtc.signal` signaling relay), Next.js 15 App Router SSR Web UI & PWA (`-web` with per-request nonce `Content-Security-Policy`, disabled public source maps, `/billing`, `/sw.js`, `/robots.txt`, `/sitemap.xml`, `/manifest.webmanifest`), public NestJS + Fastify Gateway (`-gw` with extensions/well-known controllers, WebRTC room & signaling relay, SSE AI chat proxy, Ed25519 JWKS verification, Prometheus `/metrics`, `426` force-update gate, outbound circuit breaker, `Idempotency-Key`, `ETag`/`If-Match`, WebSocket/SSE fanout, billing/webhook/SSV routes, `/ads.txt` & `/app-ads.txt`, RFC 8594 deprecation headers, CSRF & Redis rate limits), isolated internal Business Logic (`-bl` with PostGIS `ST_DWithin` geo search, RFC 5545 `.ics`/RRULE export, local Whisper voice STT, APNs/FCM push payload adapter, Sign in with Apple private-relay OIDC, idempotent deferred attribution, LiveKit HS256 JWT + ephemeral `coturn` HMAC credentials, `409 CONSENT_REQUIRED` recording consent gates & `getStats()` QoS adaptive bitrate policy, tenant-isolated `pgvector` HNSW + FTS RRF hybrid RAG, prompt-injection & PII redaction firewall, HITL write-tool approval, `ai_tokens` metering on `BillingService`, feature flags & percentage rollouts, consent-gated analytics & PII-masked replays, `ffapp_retention` purge jobs, unified 9-state billing machine, signed test ad SSV, BullMQ workers, Postgres RLS, Argon2id, Mailpit SMTP with RFC 8058 headers & AES-256-GCM encryption), PgBouncer + PostgreSQL 17, Redis 7.4, MinIO, Mailpit, and opt-in OTel/Prometheus/Grafana/Ollama/LiveKit+coturn profiles (`--profile observability`, `--profile ai`, `--profile rtc`).
- **Interactive Web & Desktop Capabilities Today:** Plans & Billing Policy ([https://localhost:8443/billing](https://localhost:8443/billing)), Public showcase ([https://localhost:8443/hub/linzer-public-showcase](https://localhost:8443/hub/linzer-public-showcase)), Help & FAQ ([https://localhost:8443/help](https://localhost:8443/help)), Public Status ([https://localhost:8443/status](https://localhost:8443/status)), Legal & OSS routes (`/privacy`, `/terms`, `/imprint`, `/licenses`), System Admin Console ([https://localhost:8443/admin](https://localhost:8443/admin) with Users/Workspaces, Audit Logs, Moderation Queue, DLQ Replay, Feature Flags, Min Client Versions, Retention Purge & PII-masked Replays), **Domain Extensions & Native OS Polish (`DomainExtensionsPanel` with PostGIS proximity search, RFC 5545 `.ics` / RRULE export, QR generator, local Whisper STT, adaptive media/PiP, haptic patterns & deferred attribution)**, **WebRTC Real-Time Rooms (`RtcRoomsPanel` with pre-call device lobby, mic meter, AEC/NS, audio-only fallback, mute/camera/screen-share/blur controls, `getStats()` QoS adaptive simulcast & recording-consent banner)**, **AI Assistant & Tenant RAG (`AiAssistantPanel` with EU AI Act Art. 50 disclosure, SSE token stream + stop/regenerate, inline RAG citations, low-confidence refusal, HITL tool approvals & `+1`/`-1` feedback)**, **Plans, Quotas & Monetization (`BillingMonetizationPanel`)**, **Workspace Hub (`WorkspaceHubPanel`)**, **Notification Center**, **Compliance & Support Panel**, **Equal-Weight Cookie Consent Banner**, **Identity & Account Panel (`AuthAccountPanel` with WebAuthn / WebOTP AutoFill)**, and `/account-deletion`.
- **Native Desktop, Mobile, Ops & Store Ready:** Hardened Electron 35 desktop client (`-desktop` with `linzerhub://` protocol handler & signed auto-updater feed), Expo SDK 52 React Native mobile client (`-mobile` with biometric lock, ATT/SKAdNetwork, R8 rules, CallKit/WidgetKit extension targets, `FLAG_SECURE` & snapshot blur, TestFlight & Play CI workflow), [Store Review Notes](../store/store-review-notes.md), [Commercial Launch Checklist](../store/commercial-launch-checklist.md), encrypted backup/restore drill (`./scripts/backup-restore-drill.sh` `< 60s`), private sourcemap archival (`./scripts/archive-sourcemaps.sh`), break-glass JWKS rotation ([break-glass-key-rotation.md](../operations/break-glass-key-rotation.md)), email deliverability docs ([email-deliverability.md](../operations/email-deliverability.md)), and Helm 3 umbrella chart + ArgoCD/Flux GitOps manifests (`-deploy`).
- **Roadmap Status:** All Phases & Stages (**Stages 0–8**, `v0.0.1`–`v1.2.0`) are **`100%` complete (`177 / 177` Implemented)** per [the Staged Roadmap](../plans/roadmap.md).

---

## 2. Prerequisites

| Tool                   | Minimum / Expected Version               | Required For                                                                                     |
| ---------------------- | ---------------------------------------- | ------------------------------------------------------------------------------------------------ |
| **Git**                | `2.38+`                                  | Cloning the root repository and initializing all 7 submodules                                    |
| **Docker Engine**      | `24+` with Compose v2 (`v2.20+` / `v5+`) | Running the containerized local stack (`./run.sh start`, `./run.sh seed`, `./run.sh verify-ram`) |
| **Node.js & npm**      | Node.js `24` LTS (`.nvmrc`)              | Running `./run.sh test`, building `@ffapp/*`, local client dev (`-web`, `-desktop`, `-mobile`)   |
| **OpenSSL**            | `3.x`                                    | Auto-generating `localhost` self-signed TLS certs during `./run.sh start`                        |
| **Helm / kubeconform** | Optional locally                         | If absent locally, `./run.sh deploy-lint` automatically runs official Docker containers          |
| **ShellCheck**         | Optional locally                         | Deep shell linting in `./run.sh validate-sh` (always runs POSIX `sh -n` syntax validation)       |

---

## 3. Quickstart (5 Minutes)

### 3.1 Clone With All Submodules

```sh
git clone --recurse-submodules -b dev https://github.com/orlinzer/linzer-examples-ffapp.git
cd linzer-examples-ffapp
```

If you previously cloned without `--recurse-submodules`, pull all 7 child repositories now:

```sh
git submodule update --init --recursive
```

### 3.2 Optional: Customize `.env`

All services provide working local development defaults in [docker-compose.yml](../../docker-compose.yml), so copying `.env` is optional. To override ports or credentials:

```sh
cp .env.example .env
```

### 3.3 Start the Base Stack

```sh
./run.sh start
```

This runs two steps automatically:

1. Generates a local self-signed X.509 certificate for `localhost` / `127.0.0.1` under `infra/nginx/certs/` (if not already present).
2. Builds all service images and starts the 9 `base` containers with `--wait` until every healthcheck passes.

### 3.4 Run Database Migrations & Idempotent Seed

```sh
./run.sh seed
```

Inside the `-bl` container, this executes `npx tsx scripts/migrate.ts` followed by `npx tsx scripts/seed.ts`, applying `0001_stage1_init.sql` through `0009_stage8_extensions.sql` and seeding the 6 reference personas, 2 workspaces, 3 starter items (with hybrid RAG `document_chunks` & `San Francisco HQ` PostGIS coordinates), 5 localized FAQ articles, status notices, 3 billing plans, feature flags (`ai_rag_enabled` & `rtc_calls_enabled` active), min client version config, and 2 legal documents. Running `./run.sh seed` multiple times is safe and idempotent.

### 3.5 Open the Application

Open the primary TLS entrypoint in your browser:

- **Primary URL:** [https://localhost:8443](https://localhost:8443)
- **Public SSR Showcase Hub:** [https://localhost:8443/hub/linzer-public-showcase](https://localhost:8443/hub/linzer-public-showcase)
- **Help Center & FAQ:** [https://localhost:8443/help](https://localhost:8443/help)
- **Public System Status:** [https://localhost:8443/status](https://localhost:8443/status)
- **Legal & Licenses:** [https://localhost:8443/privacy](https://localhost:8443/privacy), `/terms`, `/imprint`, `/licenses`
- **System Admin Console:** [https://localhost:8443/admin](https://localhost:8443/admin) (sign in with `admin@linzerhub.local` / `Password123!`)
- **Public Account Deletion:** [https://localhost:8443/account-deletion](https://localhost:8443/account-deletion)

Because local development uses a self-signed certificate generated by `infra/nginx/certs/generate-dev-certs.sh`, your browser will show a one-time certificate warning; proceed past the warning to view **Linzer Hub** and sign in with any seeded persona (for example `pro@linzerhub.local` / `Password123!`, or press `Ctrl/Cmd+K` to open the workspace command palette).

> **Important:** Use `https://localhost:8443` rather than `http://localhost:3000` when testing interactive **Refresh** button clicks in the browser. On `https://localhost:8443`, Nginx proxies `/`, `/api/*`, `/readyz`, `/ws`, and `/.well-known/*` on the same origin. On direct `http://127.0.0.1:3000`, server-side rendering works via internal Docker networking (`GATEWAY_INTERNAL_URL=http://gw:4000`), while browser-initiated `GET /api/v1/meta` calls expect a same-origin proxy (or explicit `NEXT_PUBLIC_API_BASE_URL` when running Next.js directly on your host).

### 3.6 Check Memory Usage & Stop Cleanly

Verify that the running 9-container `base` stack stays within the `<= 2,048 MiB` laptop memory ceiling:

```sh
./run.sh verify-ram
```

Stop all running containers when finished:

```sh
./run.sh stop
```

---

## 4. Services, Ports & Endpoints Reference

All host-published ports bind strictly to `127.0.0.1` (`ADR-003`) to avoid accidental LAN exposure and avoid port collisions with common system services.

### 4.1 Base Stack (`9` Containers)

| Service     | Host Address / Port                  | `.env` Override                        | Network Exposure                    | Role                                                        |
| ----------- | ------------------------------------ | -------------------------------------- | ----------------------------------- | ----------------------------------------------------------- |
| `nginx`     | `https://127.0.0.1:8443`             | `HTTPS_PORT`                           | `ffapp_edge` (TLS Edge)             | Primary HTTPS reverse proxy (`/` -> `web`, `/api` -> `gw`)  |
| `web`       | `http://127.0.0.1:3000`              | `WEB_PORT`                             | `ffapp_edge`                        | Next.js 15 App Router SSR Web frontend                      |
| `gw`        | `http://127.0.0.1:4000`              | `GATEWAY_PORT`                         | `ffapp_edge`, `ffapp_internal`      | Stateless public API, OpenAPI `3.1` & WebSocket Gateway     |
| `bl`        | Internal `:4100` only                | —                                      | `ffapp_internal` (`internal: true`) | Hexagonal Business Logic & DB owner (unreachable from host) |
| `postgres`  | `127.0.0.1:5432`                     | `POSTGRES_PORT`                        | `ffapp_internal`                    | PostgreSQL 17 + `pgvector` + PostGIS                        |
| `pgbouncer` | `127.0.0.1:6432`                     | `PGBOUNCER_PORT`                       | `ffapp_internal`                    | Transaction connection pooler (`scram-sha-256`)             |
| `redis`     | `127.0.0.1:6379`                     | `REDIS_PORT`                           | `ffapp_internal`                    | Cache, pub/sub & rate-limit state store                     |
| `minio`     | `127.0.0.1:9000` (API), `9001` (UI)  | `MINIO_API_PORT`, `MINIO_CONSOLE_PORT` | `ffapp_internal`                    | S3-compatible local object store & web console              |
| `mailpit`   | `127.0.0.1:8025` (UI), `1025` (SMTP) | `MAILPIT_UI_PORT`, `MAILPIT_SMTP_PORT` | `ffapp_internal`                    | Local email capture SMTP server & Webmail UI                |

### 4.2 Supporting Browser UIs

- **MinIO Object Storage Console:** [http://127.0.0.1:9001](http://127.0.0.1:9001) — login `minioadmin` / `minioadmin_dev_secret` (or custom `MINIO_ACCESS_KEY` / `MINIO_SECRET_KEY`).
- **Mailpit Email Capture UI:** [http://127.0.0.1:8025](http://127.0.0.1:8025) — view any outbound transactional emails captured locally.

> **Docker Engine `internal: true` Note:** Recent Docker Engine releases (such as Docker `29.x`) do not expose loopback host ports for services attached exclusively to `ffapp_internal` (`internal: true`), including `postgres`, `pgbouncer`, `redis`, `minio`, and `mailpit`. When those host ports are omitted on your Docker host, inspect internal state directly through Docker:
>
> ```sh
> # Query Mailpit captured messages JSON inside ffapp_internal
> docker exec linzer-ffapp-mailpit-1 wget -qO- http://127.0.0.1:8025/api/v1/messages
>
> # Inspect PostgreSQL directly inside ffapp_internal
> docker exec -it linzer-ffapp-postgres-1 psql -U ffapp -d ffapp
> ```

---

## 5. Live Smoke Tests & API Discovery

Once `./run.sh start` and `./run.sh seed` succeed, inspect live API responses through Nginx (`-k` skips self-signed TLS verification for `curl`) or directly against Gateway (`http://127.0.0.1:4000`):

```sh
# 1. Process liveness probe
curl -sk https://localhost:8443/healthz

# 2. Full readiness probe (checks Redis + Business Logic + PostgreSQL/PgBouncer)
curl -sk https://localhost:8443/readyz

# 3. Live architecture, seeded persona/workspace counts & BL connectivity
curl -sk https://localhost:8443/api/v1/meta

# 4. Feature flags, minimum client versions & active legal document versions
curl -sk https://localhost:8443/api/v1/config

# 5. Live OpenAPI 3.1.0 JSON specification
curl -sk https://localhost:8443/api/v1/openapi.json | head -n 40

# 6. Well-known RFC 9116 security contact & active Ed25519 JWKS endpoint
curl -sk https://localhost:8443/.well-known/security.txt
curl -sk https://localhost:8443/.well-known/jwks.json

# 7. Stage 2 Identity & RBAC smoke test (seeded pro owner -> allowed: true)
TOKEN=$(curl -sk -X POST https://localhost:8443/api/v1/auth/login \
  -H 'content-type: application/json' \
  -d '{"email":"pro@linzerhub.local","password":"Password123!"}' | node -e "const d=JSON.parse(require('fs').readFileSync(0,'utf8')); console.log(d.access_token)")
curl -sk "https://localhost:8443/api/v1/workspaces/00000000-0000-7000-8000-000000000201/rbac-check?action=workspace:manage" \
  -H "authorization: Bearer $TOKEN"

# 8. RFC 9457 Problem Details error envelope (expect HTTP 404 application/problem+json)
curl -isk https://localhost:8443/api/v1/does-not-exist

# 9. Stage 3–4 Public Hub SSR, Compliance, SEO/PWA & FAQ smoke checks
curl -sk -I https://localhost:8443/hub/linzer-public-showcase | head -n 8
curl -sk "https://localhost:8443/api/v1/workspaces/00000000-0000-7000-8000-000000000201/items?limit=10" \
  -H "authorization: Bearer $TOKEN"
curl -sk https://localhost:8443/api/v1/faq?q=webhooks | head -n 20
curl -sk https://localhost:8443/robots.txt && curl -sk https://localhost:8443/manifest.webmanifest

# 10. Public Account Deletion page & Direct Next.js Web frontend health probe
curl -sk -I https://localhost:8443/account-deletion | head -n 5
curl -sS http://127.0.0.1:3000/api/health
```

---

## 6. Seeded Data & Test Personas

`./run.sh seed` populates PostgreSQL with deterministic UUIDv7-style fixture records for multi-tenant testing across free, trial, paid, grace-period, admin, and mobile store-review flows.

### 6.1 Seeded Personas (Common Password: `Password123!`)

All seeded accounts share the local development password `Password123!` (hashed with Argon2id per `ARGON2ID_PARAMS`):

| Email                      | Display Name           | System Admin | Intended Persona Role              |
| -------------------------- | ---------------------- | ------------ | ---------------------------------- |
| `free@linzerhub.local`     | Free Owner Persona     | No           | Free-tier workspace owner          |
| `trial@linzerhub.local`    | Trial Owner Persona    | No           | Active 14-day Pro trial owner      |
| `pro@linzerhub.local`      | Pro Owner Persona      | No           | Paid Pro Monthly workspace owner   |
| `grace@linzerhub.local`    | Grace Period Persona   | No           | Billing grace-period owner         |
| `admin@linzerhub.local`    | System Admin Persona   | Yes          | Platform operator / admin console  |
| `reviewer@linzerhub.local` | Store Reviewer Persona | No           | Dedicated Apple/Google review user |

### 6.2 Seeded Workspaces, Plans & Feature Flags

- **Workspaces (`2`):**
  - `linzer-public-showcase` (**Linzer Hub Public Showcase**) — public collaborative hub (`isPublicHub: true`, `pro_monthly`, owned by `pro@linzerhub.local`)
  - `starter-team-ops` (**Starter Team Ops**) — private starter workspace (`isPublicHub: false`, `free`, owned by `free@linzerhub.local`)
- **Billing Plans (`3`):** `free` (`$0/mo`), `pro_monthly` (`$15/mo`, 14-day trial), `pro_yearly` (`$144/yr`, 14-day trial).
- **Feature Flags (`4`):** `maintenance_mode`, `billing_enabled`, `ai_rag_enabled`, `rtc_calls_enabled` (all seeded initially disabled/flagged off until their corresponding stages/profiles are enabled).
- **Legal Documents (`2`):** `terms` (`v1.0.0`) and `privacy` (`v1.0.0`).

---

## 7. CLI Reference (`./run.sh`) & Optional Compose Profiles

All operational tasks go through the root POSIX wrapper `./run.sh <command> [args...]` (see [Scripts Convention](../workflow/scripts-convention.md)).

### 7.1 Available `./run.sh` Commands

| Command          | Usage                             | Description                                                                                |
| ---------------- | --------------------------------- | ------------------------------------------------------------------------------------------ |
| `help`           | `./run.sh help`                   | Dynamically lists all commands in `scripts/` and their summaries                           |
| `version`        | `./run.sh version`                | Prints the current project version from `VERSION.txt`                                      |
| `version-update` | `./run.sh version-update <ver>`   | Updates `VERSION.txt` atomically                                                           |
| `build`          | `./run.sh build [compose-args]`   | Builds `@ffapp/*` packages in `-shared` and all Docker Compose images                      |
| `start`          | `./run.sh start [compose-args]`   | Generates dev TLS certs (if missing) and boots Compose stack with `--build --wait`         |
| `stop`           | `./run.sh stop [compose-args]`    | Stops and removes Compose containers (`down`)                                              |
| `restart`        | `./run.sh restart [compose-args]` | Runs `stop` then `start`                                                                   |
| `seed`           | `./run.sh seed`                   | Runs SQL migrations and idempotent 6-persona seed inside running `bl` container            |
| `test`           | `./run.sh test`                   | Runs `npm run verify` across all 6 TypeScript submodules                                   |
| `verify-ram`     | `./run.sh verify-ram`             | Measures live container RSS and enforces the `<= 2,048 MiB` base budget                    |
| `deploy-lint`    | `./run.sh deploy-lint`            | Runs `helm lint --strict` and `kubeconform -strict` against `linzer-examples-ffapp-deploy` |
| `validate-md`    | `./run.sh validate-md [--fix]`    | Checks (or fixes) Markdown formatting across root docs via Prettier                        |
| `validate-sh`    | `./run.sh validate-sh [files...]` | Validates POSIX syntax (`sh -n`) and `shellcheck` (if installed) on shell scripts          |
| `git-hooks-init` | `./run.sh git-hooks-init`         | Points Git `core.hooksPath` to `.githooks`                                                 |

### 7.2 Opt-In Compose Profiles

Heavy or specialized infrastructure is kept off the default `base` stack so laptop RAM stays under `2 GiB`. Enable profiles individually by passing `--profile <name>` before `start` or directly to `docker compose`:

| Profile         | Included Services                                          | Host Ports (`127.0.0.1`)          | Notes / Memory Cap                                 |
| --------------- | ---------------------------------------------------------- | --------------------------------- | -------------------------------------------------- |
| `observability` | `otel-collector`, `prometheus`, `tempo`, `loki`, `grafana` | Prometheus `9090`, Grafana `3001` | Tracing, metrics & log aggregation (~1.2 GiB caps) |
| `ai`            | `ollama`                                                   | Ollama `11434`                    | Local LLM/embeddings runtime (`mem_limit: 3072m`)  |
| `rtc`           | `livekit`, `coturn`                                        | LiveKit `7880`, TURN `3478`       | WebRTC media & STUN/TURN (`~352 MiB` caps)         |
| `security`      | `clamav`                                                   | Internal only (`ffapp_internal`)  | Antivirus attachment scanner (`mem_limit: 1536m`)  |

Pass `--profile <name>` **after** `start` or `stop`, because `./run.sh` reads its first argument as the script name and forwards remaining flags directly to `docker compose`:

```sh
./run.sh start --profile observability
./run.sh stop --profile observability
```

When complete, check Prometheus at [http://127.0.0.1:9090](http://127.0.0.1:9090) and Grafana at [http://127.0.0.1:3001](http://127.0.0.1:3001).

---

## 8. Environment Configuration (`.env`)

All configurable runtime variables live in [`.env.example`](../../.env.example). Create `.env` in the repository root if you need non-default values:

- **App Runtime:** `NODE_ENV` (`development`), `APP_VERSION` (`1.2.0`), `LOG_LEVEL` (`info`), `MIN_AGE_COPPA` (`13`), `MIN_AGE_GDPR_K` (`16`), `WHISPER_BASE_URL` (local mock/Whisper STT endpoint), `PUSH_PROVIDER` (`mock` / `apns` / `fcm`).
- **Host Port Overrides (bound to `127.0.0.1`):** `HTTPS_PORT` (`8443`), `WEB_PORT` (`3000`), `GATEWAY_PORT` (`4000`), `POSTGRES_PORT` (`5432`), `PGBOUNCER_PORT` (`6432`), `REDIS_PORT` (`6379`), `MINIO_API_PORT` (`9000`), `MINIO_CONSOLE_PORT` (`9001`), `MAILPIT_UI_PORT` (`8025`), `MAILPIT_SMTP_PORT` (`1025`), `GRAFANA_PORT` (`3001`), `PROMETHEUS_PORT` (`9090`), `OLLAMA_PORT` (`11434`), `LIVEKIT_PORT` (`7880`), `TURN_PORT` (`3478`).
- **PostgreSQL & PgBouncer:**
  - `POSTGRES_DB` (`ffapp`), `POSTGRES_USER` (`ffapp`), `POSTGRES_PASSWORD` (`ffapp_dev_secret`) — superuser credentials used for migrations (`DATABASE_ADMIN_URL`).
  - `APP_DB_USER` (`ffapp_app`), `APP_DB_PASSWORD` (`ffapp_app_dev_secret`) — least-privilege runtime role used by `bl` through PgBouncer (`DATABASE_URL`).
- **Object Store:** `MINIO_ACCESS_KEY` (`minioadmin`), `MINIO_SECRET_KEY` (`minioadmin_dev_secret`).
- **Gateway <-> Business Logic Trust, Audit & CORS:**
  - `INTERNAL_SERVICE_TOKEN` — shared service-to-service header secret (min 16 characters; replace outside local dev).
  - `AUDIT_HMAC_SECRET` — HMAC-SHA256 key used to sign chained `audit_logs` rows (`linzer-ffapp-audit-hmac-dev-only` in dev; replace in production).
  - `INBOUND_WEBHOOK_SECRET` — HMAC-SHA256 key used to verify signed inbound webhooks (`linzer-ffapp-inbound-webhook-dev-only` in dev; replace in production).
  - `BILLING_WEBHOOK_SECRET` & `AD_SSV_SECRET` — HMAC-SHA256 secrets for billing webhooks (`Stripe`/`Apple`/`Play`) and rewarded-ad SSV callbacks; `AD_UNIT_ID_WEB` / `AD_UNIT_ID_MOBILE` enforce test ad units in non-production builds.
  - See [Break-Glass Key Rotation](../operations/break-glass-key-rotation.md) and [Email Deliverability](../operations/email-deliverability.md) for operational runbooks.
  - `CORS_ALLOWED_ORIGINS` — comma-separated origins allowed by `-gw` (`https://localhost:8443,http://127.0.0.1:3000,http://127.0.0.1:5173` by default).

---

## 9. Troubleshooting FAQ

### Browser shows a TLS security warning on `https://localhost:8443`

Local development uses an ephemeral self-signed X.509 certificate generated automatically into `infra/nginx/certs/localhost.crt` and `localhost.key` (gitignored). Accept the certificate exception in your browser for local testing. To force certificate regeneration, delete both files and run `./run.sh restart`.

### Clicking "Refresh" fails when visiting `http://localhost:3000` directly

Port `3000` hits Next.js directly without Nginx's reverse proxy rules for `/api/*` and `/readyz`, and `docker-compose.yml` sets `NEXT_PUBLIC_API_BASE_URL=""` so browser requests default to same-origin (`https://localhost:8443`). Always browse [https://localhost:8443](https://localhost:8443) for full Docker Compose usage, or set `NEXT_PUBLIC_API_BASE_URL=http://127.0.0.1:4000` when running `linzer-examples-ffapp-web` locally outside Nginx.

### Port already in use on `127.0.0.1` (e.g., PostgreSQL `5432` or Redis `6379`)

Copy `.env.example` to `.env`, change the colliding port variable (for example `POSTGRES_PORT=5433` or `HTTPS_PORT=9443`), and run `./run.sh start` again. Internal container-to-container ports stay unchanged.

### Submodule directories are empty after cloning

You cloned without `--recurse-submodules`. Run:

```sh
git submodule update --init --recursive
```

### Need a clean database / storage state

Remove containers and named volumes (`pg_data`, `redis_data`, `minio_data`, `ollama_data`), then boot and re-seed fresh:

```sh
docker compose down -v
./run.sh start
./run.sh seed
```

### Container build is slow on first run or after changing `-shared`

Docker builds install npm dependencies per image layer inside `-bl`, `-gw`, and `-web`. When editing shared workspace packages (`linzer-examples-ffapp-shared`), run `npm --prefix linzer-examples-ffapp-shared run build` locally for tests, and re-run `./run.sh start` to rebuild affected container images.
