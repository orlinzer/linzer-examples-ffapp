# Linzer Examples Full Featured Application (Linzer Hub)

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](./LICENSE)

Full-featured, multi-platform reference application (**Linzer Hub**) showcasing production software engineering across architecture, hexagonal boundaries, automated verification, security, observability, CI/CD, and developer experience on a **\$0 local budget**.

**Status:** **Stages 0–8 (`v0.0.1` – `v1.2.0` Core + AI/RAG + WebRTC + Native OS Polish & Store Readiness) Complete & Verified (`177/177`)** — [ADRs (`ADR-001`–`008`)](./docs/adr/README.md), [SDLC Workflow](./docs/workflow/sdlc.md), [Planning](./docs/plans/README.md), [Requirements (`195` IDs)](./docs/requirements/README.md), [System Design (`70` `DES-*` specs)](./docs/design/README.md), and the live Stage 8 stack ([Stage 6](./docs/design/stage-6-verification.md) · [Stage 7A](./docs/design/stage-7a-verification.md) · [Stage 7B](./docs/design/stage-7b-verification.md) · [Stage 8](./docs/design/stage-8-verification.md)) are verified green (`425.26 MiB` live base RSS vs. `2,048 MiB` ceiling; **`177 / 177` Implemented**, `0` Partial, `0` Planned across all `177` implementation requirements).

---

## Architecture Overview

```mermaid
flowchart LR
    Clients["Clients\nWeb · Desktop · Mobile"] -->|HTTPS :8443| Nginx["Nginx TLS Edge\nffapp_edge (:8443)"]
    Nginx -->|"/"| Web["Next.js 15 Web\nlinzer-examples-ffapp-web (:3000)"]
    Nginx -->|"/api/* · /ws · /healthz · /readyz"| Gw["Gateway API\nlinzer-examples-ffapp-gw (:4000)"]
    Web -->|"SSR Internal"| Gw
    Gw -->|"Internal HTTP + Service Token (ffapp_internal)"| Bl["Business Logic\nlinzer-examples-ffapp-bl (:4100)"]
    Gw --> Redis["Redis 7.4\n(:6379)"]
    Bl --> PgBouncer["PgBouncer\n(:6432)"] --> Postgres["PostgreSQL 17\npgvector + PostGIS (:5432)"]
    Bl --> Redis
    Bl --> Minio["MinIO S3\n(:9000 / :9001)"]
    Bl --> Mailpit["Mailpit SMTP/UI\n(:1025 / :8025)"]
```

---

## Quickstart (3 Steps)

> Full step-by-step instructions, seeded credentials, API smoke tests, `.env` overrides, and troubleshooting live in **[docs/usage/README.md](./docs/usage/README.md)**.

```sh
# 1. Clone root orchestrator + all 7 submodules
git clone --recurse-submodules -b dev https://github.com/orlinzer/linzer-examples-ffapp.git
cd linzer-examples-ffapp

# 2. Generate dev TLS certs and boot the 9-container base stack (<= 2 GB RAM)
./run.sh start

# 3. Apply SQL migrations and run the idempotent 6-persona database seed
./run.sh seed
```

Open **[https://localhost:8443](https://localhost:8443)** (public showcase Hub at [https://localhost:8443/hub/linzer-public-showcase](https://localhost:8443/hub/linzer-public-showcase), Plans & Billing at [https://localhost:8443/billing](https://localhost:8443/billing), Help Center at [https://localhost:8443/help](https://localhost:8443/help), System Status at [https://localhost:8443/status](https://localhost:8443/status), System Admin Console at [https://localhost:8443/admin](https://localhost:8443/admin), legal pages at `/privacy`, `/terms`, `/imprint`, `/licenses`, and `/account-deletion`, plus `/.well-known/apple-app-site-association`, `/.well-known/assetlinks.json`, `/ads.txt` & `/app-ads.txt`) — accept the auto-generated self-signed local certificate, sign in with `pro@linzerhub.local` / `Password123!` (or `free@linzerhub.local` for `/billing` quota/ad-slot flows and `admin@linzerhub.local` for `/admin`), and explore workspaces (`Ctrl/Cmd+K`), the **AI Assistant & Tenant RAG** (`SSE` streaming, clickable `pgvector` + FTS citations, HITL write-tool approval, EU AI Act Art. 50 disclosure & `ai_tokens` metering), **WebRTC Real-Time Rooms** (pre-call device lobby with audio-only fallback, LiveKit HS256 JWT + ephemeral `coturn` HMAC TURN, explicit recording-consent gate, `getStats()` QoS adaptive simulcast & `wss://` `rtc.signal` relay), **Native OS Extensions** (PostGIS radius search, RFC 5545 `.ics` / RRULE export, QR payload builder, local Whisper voice STT, adaptive media/PiP, haptic & ATT controls, Sign in with Apple, deferred attribution, Electron signed auto-updater + `linzerhub://`, Store Review & Launch docs), billing/quotas/webhook simulator, media EXIF stripping, Notification Center & quiet hours, cookie consent controls, API keys/webhooks, moderation/support, and EN/HE RTL themes.

### Key Local Entry Points

| Endpoint / UI            | Address                                                                                | Purpose                                                           |
| ------------------------ | -------------------------------------------------------------------------------------- | ----------------------------------------------------------------- |
| **Primary App (Nginx)**  | [https://localhost:8443](https://localhost:8443)                                       | Same-origin Web UI + proxied `/api/*`, `/readyz`, `/ws`           |
| **Web (Next.js direct)** | [http://127.0.0.1:3000](http://127.0.0.1:3000)                                         | Direct Next.js server (`/api/health`)                             |
| **Gateway OpenAPI JSON** | [http://127.0.0.1:4000/api/v1/openapi.json](http://127.0.0.1:4000/api/v1/openapi.json) | Live OpenAPI `3.1.0` spec (`/healthz`, `/readyz`, `/api/v1/meta`) |
| **Business Logic**       | Internal `:4100` (`ffapp_internal`)                                                    | Isolated from host & public edge (`ADR-007`)                      |
| **MinIO Console**        | [http://127.0.0.1:9001](http://127.0.0.1:9001)                                         | Local S3 object store UI (`minioadmin` / `minioadmin_dev_secret`) |
| **Mailpit Webmail**      | [http://127.0.0.1:8025](http://127.0.0.1:8025)                                         | Captured local transactional emails                               |

---

## Repository Map (`7` Submodules)

| Submodule                                                                    | Responsibility                                                                                        | Key Tech                                         |
| ---------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------- | ------------------------------------------------ |
| [`linzer-examples-ffapp-shared`](./linzer-examples-ffapp-shared/README.md)   | Full-stack contracts + 3 client layers (`@ffapp/contracts`, `tokens`, `api-client`, `core`, `ui-web`) | TypeScript workspaces, `depcruise`, Vitest       |
| [`linzer-examples-ffapp-bl`](./linzer-examples-ffapp-bl/README.md)           | Internal-only hexagonal Business Logic, DB migrations, 6-persona seed & ports                         | NestJS 11 + Fastify, Drizzle ORM, `pg`, Argon2id |
| [`linzer-examples-ffapp-gw`](./linzer-examples-ffapp-gw/README.md)           | Stateless public Gateway, OpenAPI `3.1.0`, RFC 9457 Problem Details & CORS/Helmet                     | NestJS 11 + Fastify, `undici`, zero DB drivers   |
| [`linzer-examples-ffapp-web`](./linzer-examples-ffapp-web/README.md)         | Next.js 15 App Router SSR web client (`output: 'standalone'`)                                         | Next.js 15, React 19, RTL/LTR & Dark/Light SSR   |
| [`linzer-examples-ffapp-desktop`](./linzer-examples-ffapp-desktop/README.md) | Hardened desktop client with sandboxed window & typed 7-channel preload IPC                           | Electron 35, `electron-vite`, React 19           |
| [`linzer-examples-ffapp-mobile`](./linzer-examples-ffapp-mobile/README.md)   | Cross-platform mobile app (`iOS` & `Android`) with security hardening plugin                          | Expo SDK 52, React Native `0.76`, Expo Router    |
| [`linzer-examples-ffapp-deploy`](./linzer-examples-ffapp-deploy/README.md)   | Umbrella Helm 3 chart (8 subcharts), `k3s`/`prod` values & ArgoCD/Flux GitOps                         | Helm 3, `kubeconform`, ArgoCD, Flux v2           |

---

## Quick Commands (`./run.sh`)

All workspace, Docker Compose, verification, and deployment-lint commands execute through the POSIX `./run.sh` wrapper (see [Scripts Convention](./docs/workflow/scripts-convention.md)):

```sh
./run.sh help          # Dynamically list all commands in scripts/
./run.sh version       # Print current version from VERSION.txt
./run.sh build         # Build @ffapp/* shared packages & Compose Docker images
./run.sh start         # Generate dev TLS certs and boot base Compose stack (--wait)
./run.sh seed          # Run PostgreSQL migrations & idempotent 6-persona seed
./run.sh verify-ram    # Measure live base container RSS and enforce <= 2048 MiB
./run.sh test          # Run build, typecheck, depcruise boundaries & tests across 6 TS repos
./run.sh deploy-lint   # Run helm lint --strict & kubeconform -strict on -deploy
./run.sh validate-md   # Check Markdown formatting with Prettier (--fix to format)
./run.sh validate-sh   # Verify POSIX syntax across run.sh and scripts/*.sh
./run.sh restart       # Clean stop + start of Docker Compose stack
./run.sh stop          # Stop Docker Compose containers cleanly
```

---

## Design Decisions & Trade-offs

Architectural choices are recorded formally in [`docs/adr/`](./docs/adr/README.md) (`ADR-001`–`ADR-008`):

- **Gateway (`-gw`) vs. Business Logic (`-bl`) Security Split (`ADR-007`):** Terminates public HTTP/WebSocket traffic, TLS edge headers, and OpenAPI schema generation in a stateless `-gw` process with **zero database drivers** (enforced by `dependency-cruiser`), while keeping `-bl` unreachable from the host/public network on `ffapp_internal`. _Trade-off:_ Adds one local internal HTTP hop (`undici`) over a monolithic backend in exchange for hard blast-radius isolation.
- **Nginx (+ ModSecurity CRS) & Standalone Port Map (`ADR-003`, `ADR-008`):** Chosen over Caddy/Traefik for deterministic OWASP ModSecurity WAF rules and identical proxy semantics between local Docker Compose and Kubernetes Ingress; all host ports bind exclusively to `127.0.0.1` (`8443`, `3000`, `4000`, `5432`, etc.) to stay isolated from OS services.
- **7-Submodule Multi-Repo + Layered `@ffapp/*` Packages (`ADR-002`, `ADR-005`):** Mirrors real multi-team ownership (`-shared`, `-bl`, `-gw`, `-web`, `-desktop`, `-mobile`, `-deploy`) with strict unidirectional package boundaries (`contracts` -> `tokens`/`api-client` -> `core` -> `ui-web`) verified automatically on every build. _Trade-off:_ Higher Git submodule coordination vs. a single monorepo, mitigated via root `./run.sh` automation.
- **Hexagonal Discipline & Laptop-First Opt-In Profiles (`ADR-004`):** Core domain and port interfaces in `-bl` stay framework-light inside `src/domain` and `src/ports`, while resource-heavy stacks (`observability`, `ai` Ollama, `rtc` LiveKit/coturn, `security` ClamAV) are gated behind Compose `--profile` flags so the `base` stack runs under `~300 MiB` RSS.

---

## Documentation Hub

| Suite                    | Guide                                                                                                         | Focus                                                               |
| ------------------------ | ------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------- |
| **Usage & Operations**   | [Getting Started](./docs/usage/README.md)                                                                     | Clone, quickstart, ports, seeded personas, CLI, troubleshooting     |
| **Local Development**    | [Dev, Clients & Deploy](./docs/usage/local-development.md)                                                    | Submodule workflow, OpenAPI codegen, host dev, Desktop/Mobile, Helm |
| **Workflow & Scripts**   | [SDLC](./docs/workflow/sdlc.md) · [Scripts](./docs/workflow/scripts-convention.md)                            | 7-stage SDLC model and `./run.sh` CLI contract                      |
| **Planning & Reqs**      | [Plans](./docs/plans/README.md) · [Requirements](./docs/requirements/README.md)                               | Scope, `$0` budget, roadmap (`v0.0.1`–`v1.2.0`), `195` requirements |
| **System Design & ADRs** | [Design](./docs/design/README.md) · [ADRs](./docs/adr/README.md)                                              | `70` `DES-*` specs, Stages 1–8 verification, `ADR-001`–`008`        |
| **Store & Launch Docs**  | [Store Review](./docs/store/store-review-notes.md) · [Checklist](./docs/store/commercial-launch-checklist.md) | App Store / Play Data Safety notes & launch readiness               |

---

## License

This project is licensed under the [MIT License](./LICENSE).
