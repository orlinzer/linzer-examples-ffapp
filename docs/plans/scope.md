# Project Scope — Linzer Examples Full Featured Application

## 1. Repository & Platform Topology

**Linzer Examples Full Featured Application** (repository `linzer-examples-ffapp`) is orchestrated from its root repository inside `linzer-examples`. It holds cross-cutting planning/requirements/design docs, architecture decision records (ADRs), local Docker Compose orchestration, `./run.sh` automation scripts, and references **seven dedicated submodules**:

```mermaid
flowchart TB
    Root["linzer-examples-ffapp\n(Orchestrator, Docs, ADRs, Docker Compose, ./run.sh)"]
    GW["linzer-examples-ffapp-gw\n(NestJS + Fastify Gateway, WS/SSE, OpenAPI 3.1, Auth Edge)"]
    BL["linzer-examples-ffapp-bl\n(NestJS + Fastify Hexagonal Core, Drizzle/pg, BullMQ, AI/RTC)"]
    Shared["linzer-examples-ffapp-shared\n(@ffapp/contracts, @ffapp/tokens, @ffapp/api-client, @ffapp/core, @ffapp/ui-web)"]
    Web["linzer-examples-ffapp-web\n(Next.js App Router, SSR/SEO, PWA, Admin Console)"]
    Desktop["linzer-examples-ffapp-desktop\n(Electron + React/TS + Hardened Preload IPC)"]
    Mobile["linzer-examples-ffapp-mobile\n(React Native + Expo Prebuild/CNG, iOS & Android)"]
    Deploy["linzer-examples-ffapp-deploy\n(Helm Umbrella Chart, Kubernetes, K3s/kind, GitOps)"]

    Root --> GW
    Root --> BL
    Root --> Shared
    Root --> Web
    Root --> Desktop
    Root --> Mobile
    Root --> Deploy

    Shared -->|"@ffapp/contracts"| GW
    Shared -->|"@ffapp/contracts"| BL
    Shared -->|"@ffapp/ui-web + Core + Contracts"| Web
    Shared -->|"@ffapp/ui-web + Core + Contracts"| Desktop
    Shared -->|"Core + Tokens + Contracts (Zero DOM)"| Mobile
    Web -->|Typed OpenAPI Client + WS/SSE| GW
    Desktop -->|Typed OpenAPI Client + WS/SSE| GW
    Mobile -->|Typed OpenAPI Client + WS/SSE| GW
    GW -->|"@ffapp/contracts Internal HTTP/NDJSON"| BL
```

### Repository Ownership Boundaries

| Repository                          | Stack                                                | Primary Responsibilities                                                                                                                                                                                                                                                                                                                                                                   |
| ----------------------------------- | ---------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **`linzer-examples-ffapp`**         | Docker Compose + `./run.sh` + Docs                   | Cross-repo documentation, ADRs, local `docker-compose.yml` stack (base + optional profiles), Nginx edge proxy config, root workspace overrides, and submodule orchestration.                                                                                                                                                                                                               |
| **`linzer-examples-ffapp-gw`**      | **NestJS** (`@nestjs/platform-fastify`, TS, Node 24) | Public `/api/v1/*` HTTP ingress, WebSocket/SSE Gateway (`/ws`, AI SSE proxy), OpenAPI 3.1 emission (`nestjs-zod` + `@nestjs/swagger`), RFC 9457 exception filter, JWT verification, cookie/CSRF/CORS, Redis rate limiting & `Idempotency-Key`, payload caps, client attestation, inbound webhook signature checks, `/.well-known/*`, and `traceparent`. Zero direct DB access (`ARC-018`). |
| **`linzer-examples-ffapp-bl`**      | **NestJS** (`@nestjs/platform-fastify`, TS, Node 24) | Internal-only pure-TS Hexagonal domain core (`src/domain/`, `src/ports/`) & adapters (`src/adapters/`), PostgreSQL 17 (`pg`/Drizzle + RLS + migrations), Redis/`@nestjs/bullmq` workers/DLQs, partitioned `audit_logs`, MinIO/EXIF/BlurHash/ClamAV, billing/entitlements, Mailpit/Push/SMS, Dev Mock OIDC, Ollama/CI AI RAG, LiveKit/`coturn`, seed CLI.                                   |
| **`linzer-examples-ffapp-shared`**  | **TypeScript** (`npm` workspace)                     | **Layer 0** pure-TS full-stack `@ffapp/contracts` (`zod` DTOs, RFC 9457 error shapes, enums, internal `-gw` <-> `-bl` schemas) consumed by `-gw`, `-bl`, and clients; **Layer 1** pure-TS client packages (`@ffapp/tokens`, `@ffapp/api-client`, `@ffapp/core`); **Layer 2** React DOM + Tailwind (`@ffapp/ui-web`) shared across Web & Desktop.                                           |
| **`linzer-examples-ffapp-web`**     | **Next.js** (App Router, React, TS, Tailwind)        | Primary browser application consuming `@ffapp/contracts`, `@ffapp/ui-web`, and Layer 1 packages, adding SSR/SEO public pages, PWA manifest/Service Worker, cookie/CMP banner, Web Push, WebAuthn/Passkeys, and internal admin/moderation console.                                                                                                                                          |
| **`linzer-examples-ffapp-desktop`** | **Electron** (React, TS, Vite)                       | Cross-platform desktop client consuming `@ffapp/contracts`, `@ffapp/ui-web`, and Layer 1 packages inside hardened Electron (`contextIsolation`, `sandbox`, typed preload IPC per `NFR-SEC-017`), adding OS Keyring storage, local SQLite cache, native Open/Save dialogs, system notifications, deep-link protocol handler, and signed auto-updates.                                       |
| **`linzer-examples-ffapp-mobile`**  | **React Native + Expo** (Prebuild/CNG, TS)           | iOS & Android client consuming `@ffapp/contracts` and Layer 1 packages (`@ffapp/tokens`, `@ffapp/api-client`, `@ffapp/core`) with thin native RN UI primitives, `expo-secure-store`, `expo-sqlite`, biometric lock, offline sync, native permissions/rationale flows, haptics, QR scanning, camera/media upload, Expo Config Plugins, and store adapters.                                  |
| **`linzer-examples-ffapp-deploy`**  | **Helm 3 + Kubernetes** (K3s/kind + GitOps)          | Production cloud & local K3s/kind orchestration: Helm umbrella chart (`gw`, `bl`, `worker`, `web`, `infrastructure`, `observability`, `ai`, `rtc`), HPA, PDBs, NetworkPolicies, Ingress NGINX + ModSecurity + `cert-manager`, ExternalSecrets, backup/retention CronJobs, and ArgoCD/Flux GitOps templates.                                                                                |

> **Scope Note on Desktop (`linzer-examples-ffapp-desktop`):** All cross-platform (`All`) capabilities in the [Requirements](../requirements/README.md) apply to Desktop as well, paired with desktop-native equivalents (OS keyring for token storage, native notifications, offline persistence, file handling, and keyboard-first navigation). Mobile store-only rules (ATT, Play Data Safety, CallKit, `PrivacyInfo.xcprivacy`) are explicitly excluded from Desktop.

---

## 2. Reference Product Domain (Locked — Linzer Hub)

Implementing 144 cross-platform engineering practices inside an abstract "feature showcase menu" feels artificial and misses real architectural seams. To exercise every specification naturally in one cohesive app, the locked reference product domain (`ADR-001`) is a **Multi-Tenant Collaborative Workspace & Ops Hub** (working name: **Linzer Hub**), intentionally kept crisp around **three core domain entities (`Workspace`, `Item`, and `Comment/Activity`)**:

- **Workspaces & Items:** Users create workspaces, invite members with roles, and manage structured items (notes/docs/tasks with rich Markdown, attachments, comments, emoji reactions, visibility scopes, soft-delete trash, geolocation/maps, and scheduled reminders/calendar events).
- **Public & Private Surfaces:** Workspaces can publish public knowledge/status pages (naturally exercising SSR, SEO `sitemap.xml`, Open Graph, JSON-LD, UGC moderation, and optional ad slots on the free tier).
- **Real-Time & Communication:** Live presence, instant notifications, WebRTC workspace audio/video huddles, and an AI workspace assistant grounded in tenant-scoped documents (RAG).
- **Monetization & Operations:** Free / Trial / Pro workspace plans with real storage/seat/AI-token quotas, upgrade/grace-period flows, admin moderation console, webhooks, API keys, and full telemetry.

---

## 3. Three-Tier Scope Classification

To balance **144 evaluated capabilities** against a **$0 budget** and realistic engineering velocity, every requirement falls into one of three explicit scope tiers:

### Tier A — In Scope: Full $0 Real Implementation

Implemented end-to-end in working code with real open-source infrastructure and automated tests:

- **Core Auth, Sessions & Account Lifecycle:** Argon2id password hashing, rate limiting, rotating refresh tokens with reuse detection, JWKS `kid` rollover, RBAC/ABAC, TOTP MFA & WebAuthn/Passkeys, active session management, guest-mode migration, account deletion, GDPR JSON/CSV export, multi-provider identity linking (via local OIDC), email verification & reset (via Mailpit).
- **Multi-Tenancy, Admin & Integrations:** Workspaces, expiring invites, strict tenant-ID DB isolation, immutable audit logs, internal admin UI, scoped API keys, HMAC-signed outbound webhooks with retries/DLQ, inbound webhook verification & deduplication.
- **Core UX, Media & Real-Time:** OpenAPI-generated typed clients, cursor pagination, full-text search & faceted filters, rich text/Markdown + DOMPurify sanitization, presigned S3 upload (MinIO) + magic-byte validation + EXIF stripping + BlurHash + async scan pipeline, WebSockets/SSE + presence, soft-delete trash + undo, optimistic concurrency (`ETag`), draft autosave, theming/dark mode, a11y, i18n/UTC/regional preferences, CSV/JSON async import, server-side PDF export, calendar `.ics`/RRULE, QR generation, command palette, virtualized lists.
- **Web Compliance, SEO & PWA:** Granular opt-in cookie consent banner, Privacy Policy/ToS version re-acceptance gate, OSS licenses/SBOM screen, UGC report/block/moderation, in-app help center/FAQ, `robots.txt`, `sitemap.xml`, `manifest.webmanifest`, JSON-LD, Open Graph, Service Worker updates, branded error pages (`401`–`504`) & maintenance mode.
- **Security, Observability & Ops:** Strict schema validation, web security headers (`CSP`, `HSTS`, etc.), `/.well-known/security.txt`, zero hardcoded secrets + CI secret/SCA/container scanning, `/healthz` & `/readyz`, startup env validation, graceful `SIGTERM` shutdown, PgBouncer pooling, Redis caching, outbound circuit breakers/retries, OpenTelemetry tracing/metrics/structured PII-scrubbed logging, feature flags, backup/restore drill scripts, deterministic seed data, and one-command `docker-compose.yml`.
- **Optional Local Profiles (Included in Later Stages at $0):** Tenant-isolated AI/RAG chatbot (local Ollama + prompt-injection guardrails + EU AI Act Art. 50 disclosures + HITL tool confirmation + evals) and WebRTC audio/video rooms (authenticated signaling + self-hosted `coturn` + OSS SFU).

### Tier B — In Scope: Production Port + $0 Local Simulator / Sandbox

Clean production interfaces, complete backend state machines, UI flows, and automated contract tests are built in full, backed by $0 local simulators or official free test sandboxes:

- **Billing & Subscriptions:** Pluggable `BillingProvider` backed by **Stripe Test Mode** ($0) + **local StoreKit / Play Billing / Webhook Simulator** (simulating purchases, renewals, grace periods, dunning, account hold, promo codes, refunds, chargebacks, and Family Sharing revocations).
- **Push Notifications & SMS OTP:** Pluggable `PushProvider` and `SmsProvider` backed by a **local Push/SMS Dev Sink** (with Web Push working natively via free VAPID keys, E.164 normalization via `libphonenumber`, and toll-fraud velocity/allowlist rules fully enforced).
- **Ads & Consent (CMP):** Pluggable `AdProvider` using official **test ad unit IDs**, consent-gated rendering, server-side verification (SSV) endpoint, ad-free entitlement sync, and static `ads.txt` / `app-ads.txt` templates.
- **Mobile Store & Platform Artifacts:** Complete code, configuration files, and documentation for `PrivacyInfo.xcprivacy`, `apple-app-site-association`, `assetlinks.json`, `Network Security Config`, `Info.plist` permission rationales, App Privacy / Play Data Safety inventory tables, and automated reviewer test-account seeding.
- **Malware Scanning & Edge Protection:** Local `ClamAV` (opt-in Compose profile) or deterministic EICAR mock scanner; local **Nginx** reverse proxy (`nginx:1.27-alpine` in `base`, upgrading to **ModSecurity OWASP CRS** in Stage 6) demonstrating Brotli/Gzip, immutable asset caching, rate-limiting, and WAF rules.

### Tier C — Explicitly Out of Scope (Until Budget & Commercial Launch)

Deferred until commercial funding, paid accounts, or legal counsel are approved (documented in [budget-and-constraints.md](./budget-and-constraints.md)):

- Paying for and enrolling in **Apple Developer Program ($99/yr)** or **Google Play Console ($25 one-time)** and submitting live binaries to the App Store / Play Store.
- Live third-party production billing payouts, VAT/Merchant-of-Record tax remittance, and live AdMob/AdSense revenue monetization.
- Paid cloud hosting, managed Kubernetes, commercial edge WAF/DDoS contracts (e.g., paid Cloudflare tiers), paid SMS carrier traffic, or paid hosted LLM APIs.
- Live hardware/carrier testing that requires paid Apple entitlements (live APNs/PushKit VoIP delivery, Sign in with Apple live server callbacks, live App Attest / Play Integrity attestation tokens, live TestFlight / Play Internal Testing tracks).
- Formal external penetration testing, SOC 2 / ISO 27001 audits, and lawyer-drafted binding legal text (template policy text is used for reference purposes only).

---

## 4. Cross-Platform Feature Responsibility Matrix

| #   | Requirement Category                 | Backend (`-gw` / `-bl`)                           | Web (`-web`)                    | Mobile (`-mobile`)                   | Desktop (`-desktop`)         |
| --- | ------------------------------------ | ------------------------------------------------- | ------------------------------- | ------------------------------------ | ---------------------------- |
| 1   | Authentication & Authorization       | Primary                                           | Full                            | Full (+ Biometrics/AutoFill)         | Full (+ OS Keyring)          |
| 2   | Sessions & Tokens                    | Primary                                           | Cookies/CSRF                    | Keychain/Keystore                    | OS Keyring                   |
| 3   | Account Management                   | Primary                                           | Full (+ Web Deletion URL)       | Full (+ In-App Deletion)             | Full                         |
| 4   | Cookies & Tracking Consent           | Policy API                                        | Cookie Banner (Opt-In)          | ATT / AD_ID Ports                    | Telemetry Opt-In             |
| 5   | Legal & Compliance                   | Version Gate API                                  | Policy Views + OSS              | Privacy Manifest + OSS               | Policy Views + OSS           |
| 6   | Purchases & Monetization             | Entitlement Engine                                | Checkout / Billing Portal       | IAP / Restore Ports                  | Web Billing Link             |
| 7   | Ads & Ad Monetization                | SSV + Ad-Free Sync                                | Test Ad Slots + `ads.txt`       | Test Ad Ports + `app-ads.txt`        | Ad-Free / Optional           |
| 8   | Permissions & Store Readiness        | Deep-Link / AASA                                  | Deep-Link Fallbacks             | Permissions / Links / Review Docs    | Protocol Handler             |
| 9   | Security & Hardening                 | Primary                                           | CSP / HSTS / Turnstile Port     | ATS / NSC / R8 / Blur                | Sandbox / CSP / Signing Docs |
| 10  | API, Messaging & Notifications       | Primary + OpenAPI                                 | Typed Client + Inbox + Web Push | Typed Client + Inbox + Push Port     | Typed Client + Native Notify |
| 11  | Application UX, Media & Sync         | Search / Media / WS / Jobs                        | Full (+ Command Palette / DnD)  | Full (+ Offline / Haptics / QR)      | Full (+ Shortcuts / Files)   |
| 12  | WebRTC & Real-Time Video/Audio       | Signaling + TURN/SFU                              | WebRTC + Screen Share           | WebRTC + VoIP Port                   | WebRTC + Screen Share        |
| 13  | AI Chatbot & LLM Systems             | RAG + Guardrails + Quotas                         | Streaming Chat + Citations      | Streaming Chat + Citations           | Streaming Chat + Citations   |
| 14  | Multi-Tenancy, Admin & Integrations  | Primary                                           | Workspace UI + Admin Console    | Workspace Switcher                   | Workspace Switcher           |
| 15  | SEO, PWA & Discoverability           | Sitemap / Meta API                                | Primary (SSR / PWA / JSON-LD)   | Smart Banner / ASO Docs              | N/A                          |
| 16  | Accessibility, i18n & Quality        | UTC / Locale Support                              | ARIA / CWV / i18n / RTL         | VoiceOver / TalkBack / i18n          | Keyboard / a11y / i18n       |
| 17  | UGC Moderation & User Support        | Moderation Queue + Tickets                        | Report/Block + Mod UI + FAQ     | Report/Block + Support + Review Port | Report/Block + Support + FAQ |
| 18  | Observability, Telemetry & Analytics | OTel / Metrics / Logs / Flags                     | RUM / Trace Propagation / Flags | Crash / Trace / Flags                | Crash / Trace / Flags        |
| 19  | Resilience & Continuous Ops          | Primary (`-gw` / `-bl` + Compose / `-deploy` K8s) | Error Pages / Offline / CI      | Offline / Force-Update / CI          | Offline / Error States / CI  |

---

## 5. Locked Stage 0 Architectural Decisions

All foundational Stage 0 decisions are locked (`ADR-001`–`ADR-008`) and detailed in [system-architecture.md](../design/system-architecture.md):

1. **Reference Product Domain (`ADR-001` — Locked):** **Multi-Tenant Collaborative Workspace & Ops Hub** (working name: **Linzer Hub**), centered on three core domain entities (`Workspace`, `Item`, and `Comment/Activity`).
2. **Technology Stack per Repository (`ADR-002`, `ADR-007`, `ADR-008` — All 7 Submodules + Root Locked, Unified TypeScript + Helm/K8s):**
   - `linzer-examples-ffapp-gw` (Gateway): **TypeScript + Node.js 24 LTS + NestJS (`@nestjs/platform-fastify`)** + `nestjs-zod` / `@nestjs/swagger` OpenAPI 3.1 + RFC 9457 exception filter + WS/SSE gateway + `ioredis` rate limiting — zero direct PostgreSQL credentials (`ARC-018`).
   - `linzer-examples-ffapp-bl` (Business Logic): **TypeScript + Node.js 24 LTS + NestJS (`@nestjs/platform-fastify`)** + `pg` / **Drizzle ORM** (versioned SQL migrations for `pgvector`, `PostGIS`, PostgreSQL RLS, and partitioned audit tables) + `nestjs-pino` + `ioredis` / `@nestjs/bullmq`. Core `src/domain/` and `src/ports/` stay pure TypeScript with zero framework decorators (`ARC-002`).
   - `linzer-examples-ffapp-shared`: **TypeScript** (`@ffapp/contracts` Layer 0 shared across `-gw`, `-bl`, and clients; `@ffapp/tokens`, `@ffapp/api-client`, `@ffapp/core` Layer 1 across clients; `@ffapp/ui-web` Layer 2 across Web + Desktop).
   - `linzer-examples-ffapp-web`: **Next.js** (App Router, React, TypeScript, Tailwind CSS).
   - `linzer-examples-ffapp-desktop`: **Electron** (React, TypeScript, Vite, hardened `contextIsolation`/`sandbox`/typed preload IPC per `NFR-SEC-017`).
   - `linzer-examples-ffapp-mobile`: **React Native + Expo** (Prebuild / Custom Dev Client, TypeScript).
   - `linzer-examples-ffapp-deploy`: **Helm 3 + Kubernetes** (umbrella chart, subcharts, HPA, PDBs, NetworkPolicies, Ingress NGINX + ModSecurity + `cert-manager`, CronJobs, GitOps ArgoCD/Flux templates; validated via `helm lint` + `kubeconform`).
3. **Standalone OS-Safe Default Host Port Map (`ADR-003` — Locked):** Configured for clean standalone execution alongside standard OS services. Local `docker-compose.yml` stays in root `linzer-examples-ffapp` using **Nginx** (`nginx:1.27-alpine` -> `owasp/modsecurity-crs:4-nginx-alpine` in Stage 6). All host-exposed bindings listen on `127.0.0.1` with `${VAR:-default}` environment overrides, avoid privileged ports (`< 1024`) and macOS AirPlay (`5000`/`7000`), resolve internal collisions (`Next.js 3000` vs. `Grafana 3001`), and keep internal backend/telemetry/security containers unexposed by default:

   | Profile         | Service                                 | Default Host Port        | Notes                                                                            |
   | --------------- | --------------------------------------- | ------------------------ | -------------------------------------------------------------------------------- |
   | `base`          | Local `Nginx` HTTPS Proxy (+ ModSec S6) | `8443`                   | Non-privileged local HTTPS entry (`HTTPS_PORT`)                                  |
   | `base`          | Web Frontend (`Next.js`)                | `3000`                   | Standard Next.js default (`WEB_PORT`)                                            |
   | `base`          | API Gateway (`-gw`)                     | `4000`                   | Standard public Node API port (`API_PORT`; avoids `5000` & `8080`)               |
   | `base`          | Business Logic (`-bl`)                  | _Internal only_ (`4100`) | Docker/K8s-internal only on `ffapp_internal` (`BL_PORT` optional debug override) |
   | `base`          | Desktop Dev Renderer (Electron/Vite)    | `5173`                   | Standard Vite dev port (`DESKTOP_DEV_PORT`)                                      |
   | `base`          | Mobile Metro Bundler (Expo)             | `8081`                   | Standard Expo / React Native Metro default                                       |
   | `base`          | PostgreSQL (`pgvector` + `PostGIS`)     | `5432`                   | Standard Postgres default (`POSTGRES_PORT`)                                      |
   | `base`          | PgBouncer                               | `6432`                   | Standard PgBouncer default (`PGBOUNCER_PORT`)                                    |
   | `base`          | Redis / Valkey                          | `6379`                   | Standard Redis default (`REDIS_PORT`)                                            |
   | `base`          | MinIO (S3 API / Web Console)            | `9000` / `9001`          | Standard MinIO defaults (`MINIO_API_PORT` / `MINIO_CONSOLE_PORT`)                |
   | `base`          | Mailpit (Web UI / SMTP)                 | `8025` / `1025`          | Standard Mailpit defaults (`MAILPIT_UI_PORT` / `MAILPIT_SMTP_PORT`)              |
   | `observability` | Grafana                                 | `3001`                   | Offset from Next.js `3000` (`GRAFANA_PORT`)                                      |
   | `observability` | Prometheus                              | `9090`                   | Standard Prometheus default (`PROMETHEUS_PORT`)                                  |
   | `observability` | OTel Collector, Tempo, Loki             | _Internal only_          | Docker-network internal by default; queried via Grafana                          |
   | `ai`            | Ollama                                  | `11434`                  | Standard Ollama default (`OLLAMA_PORT`)                                          |
   | `rtc`           | LiveKit SFU / `coturn` TURN             | `7880` / `3478`          | Standard LiveKit & RFC 5389 STUN/TURN defaults                                   |
   | `security`      | ClamAV                                  | _Internal only_          | Docker-network internal; called exclusively by `-bl` worker                      |

4. **Initial Target Release Checkpoint (Locked):** **Checkpoint 2 — Stage 6 (`v1.0.0` Core Portfolio Release)** as the primary milestone (covering 100% of `Must` requirements at $0, including Helm/K8s manifests in `-deploy`), using **Checkpoint 1 — Stage 3 (`v0.3.0`)** as the mid-point validation gate and treating **Stages 7–8 (`v1.1.0` / `v1.2.0`)** as planned Phase-2 extensions.
