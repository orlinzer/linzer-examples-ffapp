# System Architecture Design — Linzer Examples Full Featured Application

This document locks the structural architecture, Architecture Decision Records (`ADR-001`–`ADR-008`), exact repository and module structures (`8` repositories including `7` submodules), complete pinned library registry, split NestJS (`@nestjs/platform-fastify`) Gateway (`-gw`) and Hexagonal Business Logic (`-bl`) wiring, pluggable port interfaces, full-stack `@ffapp/contracts` + 3-layer client packages, Nginx + ModSecurity edge proxy, and Helm/Kubernetes orchestration for **Linzer Examples Full Featured Application** (**Linzer Hub**). Every engineering decision is resolved here so Stage 4 (Implementation) proceeds with zero architectural ambiguity.

---

## 1. High-Level Multi-Repo & Hexagonal Component Topology

```mermaid
flowchart TB
    subgraph Root["linzer-examples-ffapp (Orchestrator, ADRs, Docker Compose, ./run.sh, Docs)"]
        Compose["docker-compose.yml\n(base <= 2 GB + observability/ai/rtc/security profiles)"]
    end

    subgraph Shared["linzer-examples-ffapp-shared (Full-Stack + 3-Layer Client Packages)"]
        L0["Layer 0 — Full-Stack Pure TS + Zod\n@ffapp/contracts (DTOs, RFC 9457, Enums, GW<->BL)"]
        L1["Layer 1 — Client Pure TS Core (Zero DOM / Zero RN)\n@ffapp/tokens | @ffapp/api-client | @ffapp/core"]
        L2["Layer 2 — Shared React DOM UI\n@ffapp/ui-web (React 19 + Tailwind v4)"]
    end

    subgraph Clients["Client Submodules"]
        Web["linzer-examples-ffapp-web\nNext.js 15 App Router (SSR/SEO + PWA)"]
        Desktop["linzer-examples-ffapp-desktop\nElectron 35 + React 19 + Vite (Hardened IPC)"]
        Mobile["linzer-examples-ffapp-mobile\nReact Native + Expo 52 (Prebuild/CNG + Expo Router)"]
    end

    Edge["Nginx 1.27 Edge Reverse Proxy (:8443 TLS)\n+ Stage 6 ModSecurity OWASP CRS WAF & Brotli/Gzip"]

    subgraph Gateway["linzer-examples-ffapp-gw (NestJS 11 + Fastify Gateway, :4000)"]
        GWIn["/api/v1/*, /ws, SSE Proxy, OpenAPI 3.1\nJWT/CSRF/CORS, Rate Limit, Attestation, Webhooks"]
    end

    subgraph BusinessLogic["linzer-examples-ffapp-bl (NestJS 11 + Fastify Internal, :4100)"]
        Internal["Internal Controllers (/internal/v1/*) + BullMQ Workers"]
        Domain["Pure-TS Core (src/domain/* + src/ports/*)\nZero @nestjs/* Decorators | Zero Vendor SDKs"]
        Adapters["Adapters Layer (src/adapters/*)\nDrizzle/pg, BullMQ, MinIO, Mailpit, Stripe/Sim, Ollama, LiveKit"]
    end

    Deploy["linzer-examples-ffapp-deploy\nHelm 3 Umbrella Chart + Kubernetes + K3s/kind + GitOps"]

    L0 --> L1
    L0 --> GWIn
    L0 --> Internal
    L1 --> L2
    L2 --> Web
    L2 --> Desktop
    L1 --> Mobile
    Web --> Edge
    Desktop --> Edge
    Mobile --> Edge
    Edge --> GWIn
    GWIn -->|"@ffapp/contracts Internal HTTP/NDJSON"| Internal
    Internal --> Domain
    Domain --> Adapters
    Deploy -.->|"Cloud Helm/K8s Orchestration"| GWIn
    Deploy -.->|"Cloud Helm/K8s Orchestration"| Internal
    Deploy -.->|"Cloud Helm/K8s Orchestration"| Web
```

---

## 2. Locked Architecture Decision Records (`ADR-001` – `ADR-008`)

| ADR ID        | Decision Title                                      | Locked Choice                                                                                                                                                                                                                                                                                                                                                                                                       | Key Rationale & Trade-Offs                                                                                                                                                                                     |
| ------------- | --------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **`ADR-001`** | Reference Product Domain                            | **Multi-Tenant Collaborative Workspace & Ops Hub** (**Linzer Hub**) scoped to **3 core entities** (`Workspace`, `Item`, `Comment/Activity`).                                                                                                                                                                                                                                                                        | Exercises all 19 capability categories naturally (public workspace pages -> SSR/SEO/UGC/ads; private items -> multi-tenancy/ETag/offline/RAG; team huddles -> WS/WebRTC/quotas) without CRUD bloat.            |
| **`ADR-002`** | Unified 7-Submodule Technology Stack                | **Node.js 24 LTS + TypeScript 5.8** across all runtime repos + **Helm 3 / Kubernetes**: **NestJS 11 (`@nestjs/platform-fastify`)** (`-gw` + `-bl`), Drizzle/`pg` + BullMQ (`-bl`), TypeScript workspace (`-shared`), **Next.js 15** (`-web`), **Electron 35** (`-desktop`), **React Native + Expo 52 Prebuild/CNG** (`-mobile`), and **Helm 3 umbrella chart** (`-deploy`).                                         | Single runtime language across all 5 application repos maximizes velocity; NestJS provides canonical modular enterprise structure while Fastify keeps memory and latency low; `-deploy` separates K8s GitOps.  |
| **`ADR-003`** | Standalone OS-Safe Host Port Map                    | Standard standalone defaults bound to `127.0.0.1` with `${VAR:-default}` overrides (`Nginx 8443`, `Web 3000`, `GW 4000`, internal `BL 4100`, `Desktop Vite 5173`, `Expo Metro 8081`, `Postgres 5432`, `PgBouncer 6432`, `Redis 6379`, `MinIO 9000/9001`, `Mailpit 8025/1025`, `Grafana 3001`, `Prometheus 9090`, `Ollama 11434`, `LiveKit 7880`, `coturn 3478`; internal-only OTel/Tempo/Loki/ClamAV).              | External reviewers cloning the public repo get familiar default ports with zero privileged (`< 1024`), macOS AirPlay (`5000`/`7000`), or Next.js/Grafana (`3000`/`3001`) collisions.                           |
| **`ADR-004`** | Hexagonal Discipline Inside Business Logic (`-bl`)  | `linzer-examples-ffapp-bl` keeps `src/domain/` and `src/ports/` as **pure TypeScript only** (zero `@nestjs/*`, zero ORM/vendor SDK imports). Internal controllers (`src/internal/`) and worker processors wire concrete adapters (`src/adapters/`) via Symbol DI injection tokens (`@Inject(PORT_TOKEN)`).                                                                                                          | Prevents NestJS lock-in inside domain logic, enables `< 5 ms` pure unit tests without `Test.createTestingModule`, and enforces `ARC-002` via `dependency-cruiser` CI rules.                                    |
| **`ADR-005`** | Full-Stack (`@ffapp/contracts`) + 3-Layer Client UI | **Layer 0** pure TS + `zod` `@ffapp/contracts` shared across `-gw`, `-bl`, and all clients (`-gw`/`-bl` import only Layer 0 from `-shared`); **Layer 1** pure TS (`@ffapp/tokens`, `@ffapp/api-client`, `@ffapp/core`) across clients; **Layer 2** React DOM + Tailwind (`@ffapp/ui-web`) across Web & Desktop; **Layer 3** thin native RN UI in `-mobile` (zero `react-native-web` on Next.js).                    | Eliminates backend/frontend contract drift and preserves Next.js SSR/SEO/CWV (`ARC-014`), WCAG DOM semantics (`NFR-A11Y-001`), and native mobile ergonomics (`FR-UX-025`).                                     |
| **`ADR-006`** | Locked Client State, Forms, i18n & Packaging        | **TanStack Query v5** (server state), **Zustand v5** (client UI state), **React Hook Form + Zod** (forms), **i18next** (`en` LTR + `he` RTL + `Intl` regional formatters), **Style Dictionary v4** (tokens), **openapi-typescript + openapi-fetch** (API client), SemVer/Git-tag pinning across `-gw`, `-bl`, `-web`, `-desktop`, `-mobile` + root workspace overrides (`TEC-024`).                                 | Zero runtime state/form/i18n drift across Web, Desktop, and Mobile; independent submodule CI stays green while local multi-repo editing has instant hot reload.                                                |
| **`ADR-007`** | Split Gateway (`-gw`) & Business Logic (`-bl`)      | `-gw` handles public `/api/v1/*`, WS/SSE, OpenAPI 3.1, JWT verification, CSRF/CORS, Redis rate limits & `Idempotency-Key`, attestation, webhook signature checks, and `/.well-known/*` with **zero DB credentials**. `-bl` is internal-only (`http://bl:4100/internal/v1/*`) via `@ffapp/contracts` HTTP/1.1 keep-alive JSON/NDJSON + `X-Internal-Service-Token`, propagated `traceparent` & verified auth headers. | Isolates internet-facing ingress from PostgreSQL and third-party vendor secrets, preserves single-DB ACID transactions (billing/dedup/hash-chained `audit_logs`) inside `-bl`, and allows independent K8s HPA. |
| **`ADR-008`** | Nginx (+ ModSecurity) & Dedicated `-deploy` Repo    | Local Compose (`linzer-examples-ffapp`) uses **Nginx (`nginx:1.27-alpine` -> `owasp/modsecurity-crs:4-nginx-alpine` Stage 6)** for edge TLS/WAF/compression; cloud Kubernetes/Helm umbrella chart lives separately in **`linzer-examples-ffapp-deploy`** (keeping `docker-compose.yml` lightweight in root for laptop reviewers).                                                                                   | Satisfies industry-standard Nginx + ModSecurity WAF locally without K3s prerequisites on laptops, while providing a complete cloud Helm/K8s GitOps showcase testable at `$0` via `helm lint` + `kubeconform`.  |

---

## 3. Exact Repository & Directory Layouts (All 8 Repositories)

### 3.1 Root Orchestrator (`linzer-examples-ffapp/`)

```text
linzer-examples-ffapp/
├── .github/workflows/ci.yml        # Recursive clone check, Compose config check, nginx -t, ./run.sh validate-*
├── docs/                           # plans/, requirements/, design/, workflow/, adr/
├── infra/
│   ├── nginx/
│   │   ├── nginx.conf              # Global worker, gzip/brotli, security header maps
│   │   ├── conf.d/default.conf     # Local TLS (:8443), / -> web:3000, /api & /ws -> gw:4000
│   │   ├── certs/                  # generate-dev-certs.sh (local self-signed/mkcert CA)
│   │   └── modsecurity/            # crs-setup.conf (Stage 6 OWASP CRS ruleset config)
│   ├── postgres/init/              # Roles (ffapp_app, ffapp_retention) & extensions bootstrap
│   ├── observability/              # otel-collector.yaml, prometheus.yml, grafana/provisioning/
│   └── scripts/                    # Operational helpers invoked via ./run.sh (backup-drill, rotate-jwks, verify-ram)
├── scripts/                        # ./run.sh subcommands (help, version, validate-md, validate-sh, etc.)
├── run.sh                          # Unified POSIX CLI entry point (see docs/workflow/scripts-convention.md)
├── VERSION.txt                     # Single source of truth for root release version (SemVer)
├── docker-compose.yml              # base <= 2 GB + observability, ai, rtc, security profiles
├── package.json                    # Optional local dev workspace linking overrides (TEC-024)
├── .env.example                    # Complete documented ${VAR:-default} settings
├── linzer-examples-ffapp-gw/       # Git submodule (API & Realtime Gateway)
├── linzer-examples-ffapp-bl/       # Git submodule (Hexagonal Business Logic & Workers)
├── linzer-examples-ffapp-shared/   # Git submodule (Full-stack @ffapp/contracts + Client Packages)
├── linzer-examples-ffapp-web/      # Git submodule (Next.js 15 App Router)
├── linzer-examples-ffapp-desktop/  # Git submodule (Hardened Electron 35)
├── linzer-examples-ffapp-mobile/   # Git submodule (Expo 52 Prebuild / CNG)
└── linzer-examples-ffapp-deploy/   # Git submodule (Helm 3 Umbrella Chart & Kubernetes)
```

### 3.2 Gateway (`linzer-examples-ffapp-gw/`) — NestJS (`@nestjs/platform-fastify`, Public Ingress :4000)

```text
linzer-examples-ffapp-gw/
├── src/
│   ├── main.ts                     # FastifyAdapter boot, Zod env check, OTel init, SIGTERM hooks
│   ├── app.module.ts               # Root Gateway composition module (zero Drizzle/pg drivers!)
│   ├── config/env.schema.ts        # Strict Zod startup env validation (TEC-004)
│   ├── client/                     # Typed internal HTTP/NDJSON proxy to -bl (X-Internal-Service-Token + traceparent)
│   ├── modules/                    # Public HTTP/WS/SSE edge endpoints importing @ffapp/contracts
│   │   ├── health/                 # /healthz, /readyz (checks Redis + -bl connectivity)
│   │   ├── auth/                   # /api/v1/auth/*, JWT verify, CSRF/CORS, /.well-known/jwks.json
│   │   ├── accounts/               # /api/v1/me/* proxy
│   │   ├── workspaces/             # /api/v1/workspaces/*, Idempotency-Key cache, ETags
│   │   ├── ws/                     # Authenticated WS Gateway (/ws) + Redis Pub/Sub fanout + presence
│   │   ├── compliance/             # /api/v1/consent/*, legal, /.well-known/*, ads.txt
│   │   ├── billing/                # /api/v1/billing/* + signed webhook verification -> -bl
│   │   ├── notifications/          # /api/v1/notifications/*, push tokens, unsubscribe
│   │   ├── admin/                  # /api/v1/admin/* (role-guarded proxy)
│   │   ├── support/                # /api/v1/support/*, /status, /faq, /config
│   │   ├── ai/                     # /api/v1/ai/* SSE stream proxy from -bl
│   │   ├── rtc/                    # /api/v1/rtc/* + authenticated signaling WS
│   │   └── dev-simulators/         # Dev-only proxy triggers (disabled when NODE_ENV=production)
│   └── common/                     # Global RFC 9457 exception filter, Redis rate limit/attestation guards, pino/OTel
└── test/                           # unit/, contract/ (OpenAPI 3.1, RFC 9457, webhook sigs), ws/
```

### 3.3 Business Logic (`linzer-examples-ffapp-bl/`) — NestJS (`@nestjs/platform-fastify`, Internal Only :4100)

```text
linzer-examples-ffapp-bl/
├── src/
│   ├── main.ts                     # FastifyAdapter internal-only boot (:4100), OTel, SIGTERM worker drain
│   ├── app.module.ts               # Root Business Logic composition module (X-Internal-Service-Token guard)
│   ├── config/env.schema.ts        # Strict Zod startup env validation (TEC-004)
│   ├── domain/                     # PURE TS ONLY (zero @nestjs/*, zero vendor SDKs; imports @ffapp/contracts)
│   │   ├── auth/                   # Password policy, lockout, refresh family, RBAC/ABAC engine
│   │   ├── workspaces/             # Workspace, Item, Comment, ETag, visibility ACLs, trash
│   │   ├── billing/                # Entitlement state machine, usage quota evaluator, SSV check
│   │   ├── compliance/             # Consent gating, legal version gate, age gate, retention rules
│   │   ├── notifications/          # Routing, quiet hours, fallback rules
│   │   ├── ai/                     # Prompt framing, tool firewall, PII redactor, RRF ranker
│   │   └── rtc/                    # Room policy, ephemeral TURN token calc, recording consent
│   ├── ports/                      # PURE TS INTERFACES + Symbol DI tokens (11 vendor ports + repos)
│   ├── adapters/                   # Concrete implementations wired via NestJS providers
│   │   ├── db/                     # Drizzle client, pg Pool (PgBouncer), SQL migrations, RLS helper
│   │   ├── redis/                  # ioredis cache, Pub/Sub publisher (to -gw), distributed cron locks
│   │   ├── queues/                 # @nestjs/bullmq queues, retry policies, DLQ manager
│   │   ├── storage/                # MinIO/S3 presigner, sharp EXIF/BlurHash, ClamAV/EICAR scanner
│   │   ├── billing/                # Stripe Test Mode + Local StoreKit/Play Webhook Simulator
│   │   ├── comms/                  # Mailpit/SMTP + Local Push/SMS Sink + VAPID Web Push
│   │   ├── auth/                   # Built-in Dev Mock OIDC + Generic OAuth + Apple/Google adapters
│   │   ├── ai/                     # Local Ollama OpenAI-compat client + Deterministic CI Mock
│   │   └── rtc/                    # LiveKit OSS SDK + coturn HMAC credential generator
│   └── internal/                   # Internal NestJS controllers (/internal/v1/*) & BullMQ processors
├── drizzle/migrations/             # Additive expand-and-contract versioned SQL migrations
├── scripts/seed.ts                 # Idempotent 6-persona seed CLI (TEC-003)
└── test/                           # unit/, contract/ (adapter suites), integration/ (RLS/DB/AI evals)
```

### 3.4 Shared Packages (`linzer-examples-ffapp-shared/`)

```text
linzer-examples-ffapp-shared/
├── packages/
│   ├── contracts/                  # Layer 0: @ffapp/contracts — Pure TS + Zod DTOs, RFC 9457, enums,
│   │                               #   internal -gw <-> -bl contracts (shared across -gw, -bl & clients)
│   ├── tokens/                     # Layer 1: @ffapp/tokens — Style Dictionary v4 JSON -> CSS/Tailwind + RN TS
│   ├── api-client/                 # Layer 1: @ffapp/api-client — OpenAPI 3.1 generated types + openapi-fetch
│   ├── core/                       # Layer 1: @ffapp/core — Pure TS: i18next bundles (en/he),
│   │                               #   Intl formatters, consent/entitlement/sync engines, headless hooks
│   └── ui-web/                     # Layer 2: @ffapp/ui-web — React 19 + Tailwind v4 + Radix primitives
└── .dependency-cruiser.cjs         # Enforces Layer 0 zero node/Nest/DOM/RN & Layer 1 zero DOM/RN DAG
```

### 3.5 Client Submodules (`-web`, `-desktop`, `-mobile`)

- **`linzer-examples-ffapp-web/`:** `src/app/(public)/`, `src/app/(auth)/`, `src/app/(app)/`, `src/app/(admin)/`, `src/lib/` (cookie/IndexedDB/BroadcastChannel adapters), `public/sw.js` (Serwist PWA Service Worker), `e2e/` (Playwright + axe-core + Lighthouse config).
- **`linzer-examples-ffapp-desktop/`:** `src/main/` (hardened Electron `BrowserWindow`, `safeStorage`, `better-sqlite3`, native menu/dialogs/protocol handler, `electron-updater`), `src/preload/index.ts` (strict typed `contextBridge` IPC allowlist), `src/renderer/` (Vite + React 19 importing `@ffapp/ui-web` + Layer 0/1 packages).
- **`linzer-examples-ffapp-mobile/`:** `app/` (Expo Router file-based tabs/stacks), `src/ui/` (thin native RN components styled by `@ffapp/tokens`), `src/adapters/` (`expo-secure-store`, `expo-sqlite`, `expo-local-authentication`, `expo-haptics`, `expo-camera`), `plugins/` (Expo Config Plugins for ATS, NSC, R8, `FLAG_SECURE`, `PrivacyInfo.xcprivacy`, `Info.plist`, CallKit/WidgetKit targets).

### 3.6 Cloud Deployment & Kubernetes (`linzer-examples-ffapp-deploy/`)

```text
linzer-examples-ffapp-deploy/
├── Chart.yaml                      # Umbrella Helm v3 chart referencing subcharts & pinned dependencies
├── values.yaml                     # Shared production-ready defaults (resources, probes, HPA thresholds)
├── values-local-k3s.yaml           # Local $0 K3s / kind single-node test overrides
├── values-prod.yaml                # Cloud ingress TLS (cert-manager), ExternalSecrets, HA replica templates
├── charts/
│   ├── gw/                         # -gw Deployment, HPA, PDB, Ingress NGINX + ModSecurity, Service
│   ├── bl/                         # -bl internal Deployment, HPA, PDB, zero-ingress NetworkPolicy
│   ├── worker/                     # Dedicated BullMQ worker Deployment running -bl worker entrypoint
│   ├── web/                        # -web Next.js Deployment, HPA, PDB, Ingress route
│   ├── infrastructure/             # PostgreSQL + PgBouncer, Redis, MinIO, Mailpit, backup/retention CronJobs
│   ├── observability/              # OTel Collector, Prometheus, Grafana, Tempo, Loki templates
│   ├── ai/                         # Optional Ollama Helm subchart (disabled by default)
│   └── rtc/                        # Optional LiveKit SFU + coturn subchart (disabled by default)
└── gitops/                         # ArgoCD ApplicationSet & Flux Kustomization starter manifests
```

---

## 4. Complete Locked Technology & Library Registry (Zero TBD Choices)

| Concern                          | Locked Library / Tool                                                                                                                                                                                    | Target Repo(s)                   |
| -------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------- |
| **Runtime & Language**           | Node.js `24` LTS, TypeScript `5.8` (`strict: true`, `noUncheckedIndexedAccess: true`)                                                                                                                    | `-gw`, `-bl`, `-shared`, Clients |
| **Backend HTTP & DI**            | `NestJS 11` + `@nestjs/platform-fastify` + `Fastify 5` + `@fastify/cookie`, `@fastify/cors`, `@fastify/helmet`, `@fastify/multipart`, `@fastify/websocket`, `undici` (keep-alive `-gw` -> `-bl` client)  | `-gw`, `-bl`                     |
| **Schema Validation & OpenAPI**  | `zod` (`@ffapp/contracts`) + `nestjs-zod` + `@nestjs/swagger` (emits OpenAPI 3.1 JSON in `-gw`) -> `openapi-typescript` + `openapi-fetch`                                                                | `-shared`, `-gw`, `-bl`, Clients |
| **Database & Migrations**        | `PostgreSQL 17` (`pgvector`, `PostGIS`, `pgcrypto`, `pg_trgm`) + `pg` + `drizzle-orm` + `drizzle-kit` SQL migrations                                                                                     | `-bl`                            |
| **Cache, Queues & Pub/Sub**      | `Redis 7.4` + `ioredis` (rate limits/presence/Pub/Sub) + `@nestjs/bullmq` (`bullmq`) + `redlock` (distributed cron locks in `-bl`)                                                                       | `-gw`, `-bl`                     |
| **Auth, Crypto & Sanitization**  | `@node-rs/argon2` (Argon2id), `jose` (EdDSA JWT + JWKS), `@simplewebauthn/server` & `/browser`, `otpauth` (TOTP), `libphonenumber-js`, `isomorphic-dompurify`                                            | `-gw`, `-bl`, `-shared`, Clients |
| **Media, PDF, Geo, Calendar**    | `@aws-sdk/client-s3` + `@aws-sdk/s3-request-presigner`, `file-type` (magic bytes), `sharp` (EXIF strip/resize), `blurhash`, `pdfkit`, `rrule`, `ical-generator`, `maplibre-gl`                           | `-bl`, Clients                   |
| **Billing, Push, AI & WebRTC**   | `stripe` (Test Mode), `web-push` (VAPID), `nodemailer` (Mailpit), `openai` SDK (pointed at local Ollama `/v1`), `livekit-server-sdk`, `livekit-client`, `@livekit/react-native`                          | `-bl`, Clients                   |
| **Resilience & Observability**   | `opossum` (circuit breaker), `nestjs-pino` + `pino`, `@opentelemetry/sdk-node`, `prom-client`, `rrweb` (masked session replay)                                                                           | `-gw`, `-bl`, Clients            |
| **Edge Proxy & Cloud Deploy**    | `Nginx 1.27` (`nginx:1.27-alpine` + `owasp/modsecurity-crs:4-nginx-alpine` Stage 6); `Helm 3`, `Kubernetes`, `Ingress NGINX`, `cert-manager`, `kubeconform`                                              | Root, `-deploy`                  |
| **Frontend State, Forms & i18n** | `@tanstack/react-query` v5, `zustand` v5, `react-hook-form` + `@hookform/resolvers/zod`, `i18next` + `react-i18next`, `lucide-react` / `lucide-react-native`                                             | `-shared`, Clients               |
| **Web UI & PWA**                 | `Next.js 15` (App Router), `React 19`, `Tailwind CSS v4`, `@radix-ui/*` primitives, `@tanstack/react-virtual`, `@tiptap/react`, `dexie` (IndexedDB), `@serwist/next` (Service Worker)                    | `-shared` (`ui-web`), `-web`     |
| **Desktop Native Shell**         | `Electron 35`, `electron-vite`, `electron-builder`, `electron-updater`, `better-sqlite3`, `electron.safeStorage`                                                                                         | `-desktop`                       |
| **Mobile Native Shell**          | `Expo SDK 52` (Prebuild / Custom Dev Client), `React Native 0.76`, `expo-router`, `expo-secure-store`, `expo-sqlite`, `expo-local-authentication`, `expo-haptics`, `expo-camera`, `@shopify/flash-list`  | `-mobile`                        |
| **Testing & Quality Gates**      | `Vitest` (unit/contract/integration), `Playwright` + `@axe-core/playwright`, `@lhci/cli` (Lighthouse CI), `eslint` + `prettier` + `dependency-cruiser`, `gitleaks`, `trivy`, `helm lint` + `kubeconform` | All 8 repos                      |

---

## 5. Pluggable Hexagonal Port Interface Catalog (11 Core Ports in `-bl`)

Every external integration in `-bl` lives behind an explicit interface in `src/ports/` injected via NestJS DI tokens:

```typescript
// Representative port contract structure in src/ports/
export const BILLING_PROVIDER = Symbol("BILLING_PROVIDER");
export interface BillingProvider {
  listCatalog(): Promise<PlanCatalogItem[]>;
  createCheckoutSession(
    input: CheckoutInput,
  ): Promise<{ url: string; sessionId: string }>;
  createPortalSession(
    customerId: string,
    returnUrl: string,
  ): Promise<{ url: string }>;
  verifyAndNormalizeWebhook(
    headers: Record<string, string>,
    rawBody: Buffer,
  ): Promise<NormalizedBillingEvent>;
}
```

| Port Interface (`src/ports/`) | `$0` Default Adapter (`v1`)                                                | Production Adapter (`v2+`)                                              |
| ----------------------------- | -------------------------------------------------------------------------- | ----------------------------------------------------------------------- |
| `BillingProvider`             | `StripeTestBillingAdapter` + `LocalStoreWebhookSimAdapter`                 | Live Stripe + Apple App Store Server API V2 + Google Play Developer API |
| `AuthOidcProvider`            | `DevMockOidcAdapter` + Free GitHub/Google OAuth (`localhost`)              | Production Google, GitHub, Sign in with Apple (`ES256` client secret)   |
| `EmailProvider`               | `MailpitSmtpAdapter` (`localhost:1025`, RFC 8058 headers)                  | Postmark / Resend / Amazon SES with bounce/complaint webhooks           |
| `PushProvider`                | `VapidWebPushAdapter` + `LocalPushDevSinkAdapter`                          | APNs HTTP/2 (`p8` key) + Firebase Cloud Messaging (FCM v1)              |
| `SmsProvider`                 | `LocalSmsDevSinkAdapter` (enforces `libphonenumber` + velocity caps)       | Twilio Verify / AWS SNS SMS                                             |
| `AdProvider`                  | `TestAdPolicyAdapter` (official test unit IDs + local SSV keypair)         | Google AdSense / AdMob / UMP CMP                                        |
| `AttestationProvider`         | `TurnstileTestAdapter` (Cloudflare test key `$0`) / `LocalMockAttestation` | Cloudflare Turnstile Live + Apple App Attest + Play Integrity           |
| `ObjectStore`                 | `MinioS3Adapter` (`localhost:9000` presigned PUT/GET)                      | AWS S3 / Cloudflare R2 + CloudFront CDN                                 |
| `MalwareScanner`              | `ClamAvSocketAdapter` (`--profile security`) / `EicarDeterministicMock`    | Managed Cloud AV / VirusTotal Enterprise                                |
| `LlmProvider`                 | `OllamaOpenAiAdapter` (`qwen2.5:1.5b`) -> `DeterministicCiLlmMock`         | `vLLM` GPU cluster / OpenAI / Anthropic / Vertex AI                     |
| `EmbeddingProvider`           | `OllamaEmbeddingAdapter` (`nomic-embed-text` 768d) -> `HashCiEmbedMock`    | HuggingFace TEI dedicated microservice                                  |

---

## 6. Architectural Design Specifications (`DES-ARC-001` – `DES-ARC-013`)

| Design ID         | Design Specification                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    | Verification / Fitness Check                                                                                                                                                  | Traces (Requirements)                                                                                                                                                  |
| ----------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **`DES-ARC-001`** | **7-Submodule Workspace Topology & Git Governance:** Root orchestrator (`linzer-examples-ffapp`) tracks `-gw`, `-bl`, `-shared`, `-web`, `-desktop`, `-mobile`, and `-deploy` as independent public Git submodules with `main`/`dev` branches, Conventional Commits, `.env.example`, MIT `LICENSE`, and `docs/`.                                                                                                                                                                                                                                                                                        | Recursive clone CI verifies `.gitmodules` integrity and standalone submodule CI execution.                                                                                    | `ARC-001`, `TEC-001`                                                                                                                                                   |
| **`DES-ARC-002`** | **Complete Locked Technology & Dependency Registry:** Pins every runtime, framework, ORM, validation, crypto, media, geo, calendar, AI, WebRTC, proxy, Helm, and testing library across all 8 repositories (Section 4) with zero unresolved choices.                                                                                                                                                                                                                                                                                                                                                    | `package.json` lockfiles and CI `npm ci` match the locked library registry.                                                                                                   | `ARC-002`, `TEC-013`, `TEC-021`, `TEC-022`, `TEC-023`                                                                                                                  |
| **`DES-ARC-003`** | **NestJS (`@nestjs/platform-fastify`) Hexagonal Architecture Inside `-bl`:** Separates `src/domain/` & `src/ports/` (pure TS) from `src/internal/` (internal controllers & BullMQ processors) and `src/adapters/`, wired via Symbol DI tokens (`ADR-004`).                                                                                                                                                                                                                                                                                                                                              | `dependency-cruiser` fails CI if `src/domain/` or `src/ports/` imports `@nestjs/*` or vendor SDKs.                                                                            | `ARC-002`, `ARC-005`, `TEC-004`, `TEC-005`                                                                                                                             |
| **`DES-ARC-004`** | **11 Pluggable Vendor Ports & `$0` Adapters:** Implements all 11 interfaces in Section 5 behind NestJS DI tokens inside `-bl` with deterministic local/sandbox adapters enabled by default at `$0` and runtime adapter selection via validated env config.                                                                                                                                                                                                                                                                                                                                              | Shared adapter contract test suite passes identically against every `$0` adapter.                                                                                             | `ARC-002`, `FR-AUTH-002`, `FR-AUTH-006`, `FR-AUTH-010`, `FR-BILL-001`, `FR-BILL-011`, `FR-NOTF-001`, `FR-NOTF-004`, `FR-UX-004`, `FR-AI-004`, `NFR-SEC-016`, `TEC-009` |
| **`DES-ARC-005`** | **Full-Stack (`@ffapp/contracts`) + 3-Layer Client Packages (`-shared`):** Exports `@ffapp/contracts` (Layer 0 pure TS + Zod DTOs, RFC 9457, enums, `-gw`/`-bl` internal contracts), `@ffapp/tokens` (Style Dictionary v4), `@ffapp/api-client` (OpenAPI 3.1 `openapi-fetch`), `@ffapp/core` (i18next, `Intl`, headless hooks), and `@ffapp/ui-web`.                                                                                                                                                                                                                                                    | `dependency-cruiser` enforces zero `node:*`/Nest/DOM/RN in Layer 0; zero DOM/RN in Layer 1; `-gw`/`-bl` import only `@ffapp/contracts`.                                       | `ARC-003`, `ARC-004`, `ARC-017`, `TEC-024`                                                                                                                             |
| **`DES-ARC-006`** | **Authoritative Security, Multi-Tenant & RBAC/ABAC Boundary:** Evaluates edge JWT/CSRF/CORS/rate-limits in `-gw` and tenant membership (`Owner`/`Admin`/`Member`/`Viewer`), resource visibility ACLs (`Private`/`Unlisted`/`Followers`/`Public`), and secret operations strictly in `-bl` guards & domain policies.                                                                                                                                                                                                                                                                                     | Authorization-matrix integration suite tests every role + cross-tenant denial (`403`/`404`) end-to-end across `-gw` -> `-bl`.                                                 | `ARC-005`, `ARC-006`, `FR-AUTH-003`, `FR-TEN-001`, `FR-UX-019`                                                                                                         |
| **`DES-ARC-007`** | **Event-Driven BullMQ Worker, Webhook & Cron-Lock Architecture:** Runs durable Redis-backed queues inside `-bl` (`exports`, `imports`, `media-scan`, `notifications`, `webhooks-out`, `billing-drips`, `retention`) with exponential backoff, replayable DLQs, and `redlock` distributed cron locks, publishing fanout events to `-gw` via Redis Pub/Sub.                                                                                                                                                                                                                                               | Worker integration tests verify retry -> DLQ replay, single cron execution, webhook HMAC retries, and Redis Pub/Sub fanout to `-gw`.                                          | `ARC-009`, `FR-ACCT-005`, `FR-ACCT-008`, `FR-BILL-008`, `FR-NOTF-003`, `FR-TEN-004`, `FR-UX-010`, `NFR-REL-001`                                                        |
| **`DES-ARC-008`** | **Feature Flag, Remote Config & Minimum-Version Control Plane:** Serves Redis-cached workspace/user flags (percentage rollouts + kill switches), maintenance-mode flags, active legal document versions, and minimum client semver thresholds from `-bl` via `-gw` `GET /api/v1/config`.                                                                                                                                                                                                                                                                                                                | Integration tests verify instant flag flip, deterministic bucketing, maintenance interception, and forced-update block.                                                       | `ARC-016`, `FR-COMP-009`, `FR-SUP-005`, `FR-SUP-006`, `NFR-OBS-003`                                                                                                    |
| **`DES-ARC-009`** | **Hybrid Next.js 15 App Router (SSR/SEO + PWA) Architecture:** Separates unauthenticated SSR/ISR routes (`(public)`) emitting semantic HTML, `generateMetadata`, `sitemap.ts`, `robots.ts`, and `JSON-LD` from authenticated PWA routes (`(app)`, `(admin)`) using `@serwist/next` Service Worker with update toast.                                                                                                                                                                                                                                                                                    | SSR HTML tests validate JSON-LD & canonicals; Lighthouse verifies PWA installability & CWV budgets.                                                                           | `ARC-014`, `FR-SUP-008`, `TEC-007`, `TEC-008`                                                                                                                          |
| **`DES-ARC-010`** | **Hardened Electron 35 Desktop Architecture:** Wraps `@ffapp/ui-web` in Vite renderer with `contextIsolation: true`, `sandbox: true`, `nodeIntegration: false`, `webSecurity: true`, typed preload `contextBridge` IPC, `safeStorage` keyring, `better-sqlite3` cache, native dialogs, `linzerhub://` deep links, and `electron-updater` signed feed checks.                                                                                                                                                                                                                                            | Automated Electron security test inspects `webPreferences`, rejects untrusted IPC/navigations, and verifies mock update signature checks.                                     | `ARC-017`, `FR-SUP-009`, `FR-UX-023`, `NFR-SEC-017`, `TEC-012`, `TEC-021`                                                                                              |
| **`DES-ARC-011`** | **React Native + Expo 52 (Prebuild/CNG) Mobile Architecture:** Runs Expo Router + thin native RN primitives consuming Layer 0/1 `-shared` packages; manages all native manifests, ATS/NSC, R8, `FLAG_SECURE`, `PrivacyInfo.xcprivacy`, and Stage 8 extensions via deterministic Expo Config Plugins.                                                                                                                                                                                                                                                                                                    | `npx expo prebuild --clean` succeeds in CI and passes plist/XML/R8 hardening validators.                                                                                      | `ARC-017`, `TEC-010`, `TEC-011`, `TEC-016`, `TEC-018`, `TEC-021`                                                                                                       |
| **`DES-ARC-012`** | **Stage 0 Architecture Decision Records (`ADR-001`–`ADR-008`):** Formally binds domain (`Linzer Hub`), 7-submodule stack (`-gw`, `-bl`, `-shared`, `-web`, `-desktop`, `-mobile`, `-deploy`), standalone ports, Hexagonal `-bl` boundaries, `@ffapp/contracts` + 3-layer client UI, state/i18n/packaging, split backend, and Nginx/Helm choices before coding.                                                                                                                                                                                                                                          | All 8 ADRs committed in `docs/adr/` at Stage 0 exit and referenced from `README.md`.                                                                                          | `ARC-001`, `ARC-002`, `ARC-015`, `ARC-017`, `ARC-018`, `TEC-001`, `TEC-024`, `TEC-025`                                                                                 |
| **`DES-ARC-013`** | **Gateway (`-gw`) <-> Business Logic (`-bl`) Internal Contract & Transport Architecture:** `-gw` calls `-bl` over `@ffapp/contracts`-validated HTTP/1.1 keep-alive JSON/NDJSON (`http://bl:4100/internal/v1/*`, internal `ffapp_internal` network / K8s ClusterIP) sending `X-Internal-Service-Token`, `traceparent`, `X-Request-Id`, and verified auth headers (`X-Auth-User-Id`, `X-Auth-Tenant-Id`, `X-Auth-Role`); `-bl` owns atomic DB transactions and emits real-time events via Redis Pub/Sub (`pubsub:tenant:{wid}`) back to `-gw` WS/SSE gateways. _(Optional `v2+` gRPC/NATS upgrade path.)_ | Contract tests validate `X-Internal-Service-Token` (`401`/`403` when missing/invalid), `@ffapp/contracts` round-trips, zero DB drivers in `-gw`, and SSE/Pub/Sub propagation. | `ARC-018`, `ARC-002`, `ARC-003`, `ARC-005`                                                                                                                             |
