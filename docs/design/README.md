# System Design Documentation — Linzer Examples Full Featured Application

This directory contains the complete **SDLC Stage 3 (Design)** specification suite for **Linzer Examples Full Featured Application** (**Linzer Hub**). Every architectural boundary, database table, API endpoint, security control, UI route, Docker container, Kubernetes/Helm chart, and CI/CD pipeline is explicitly locked here so **SDLC Stage 4 (Implementation)** proceeds with zero undecided technical choices and **`100%` bidirectional requirements traceability** across all `195` requirements (`18 STK` + `177` implementation IDs).

---

## Design Document Suite

| Document                                                                 | Scope                                                                                                                                                                                                                                                                                                                                                     | Design IDs (`70` Total)              |
| ------------------------------------------------------------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------ |
| [system-architecture.md](./system-architecture.md)                       | `ADR-001`–`ADR-008`, exact 8-repo directory structures, Nginx + ModSecurity, `-gw` / `-bl` split, `@ffapp/contracts`, `-deploy` Helm/K8s, complete locked library registry, NestJS (`@nestjs/platform-fastify`) Hexagonal DI wiring, and 11 pluggable port interfaces.                                                                                    | `DES-ARC-001` – `DES-ARC-013` (`13`) |
| [data-and-storage.md](./data-and-storage.md)                             | PostgreSQL 17 ERD & complete DDL owned by `-bl`, `pgvector`/`PostGIS`/`tsvector` indexes, monthly partitioned hash-chained `audit_logs`, RLS & `ffapp_app`/`ffapp_retention` roles, `-gw`/`-bl` Redis/BullMQ keyspace, MinIO buckets, and client IndexedDB/SQLite schemas.                                                                                | `DES-DAT-001` – `DES-DAT-010` (`10`) |
| [api-and-integrations.md](./api-and-integrations.md)                     | Complete `/api/v1/*` `-gw` REST catalog + `-gw <-> -bl` `/internal/v1/*` protocol, OpenAPI 3.1 + RFC 9457 error catalog, cursor pagination, `ETag`/`Idempotency-Key`, WS/SSE (`pubsub:tenant`), media quarantine, 9-state billing entitlement machine, AI/RAG tool firewall, WebRTC signaling, and `opossum` outbound resilience.                         | `DES-API-001` – `DES-API-012` (`12`) |
| [security-privacy-observability.md](./security-privacy-observability.md) | Argon2id/EdDSA/JWKS/refresh-family cryptography, `-gw -> -bl` trust boundary, CSRF/CORS, per-route CSP & Nginx ModSecurity OWASP CRS WAF, Electron `NFR-SEC-017` sandbox & 7-channel preload IPC, Expo Config Plugin mobile hardening, consent propagation, PII scrubbing, OTel/Prometheus/Grafana, and backup/key-rotation drills.                       | `DES-SEC-001` – `DES-SEC-012` (`12`) |
| [ui-and-clients.md](./ui-and-clients.md)                                 | Layer 0 `@ffapp/contracts` + `@ffapp/tokens` Style Dictionary v4 pipeline, zero-flash theming, Next.js 15 App Router SSR/PWA/Admin route map, `@ffapp/ui-web` component library, Electron 35 desktop shell, Expo 52 mobile router & thin native primitives, WCAG 2.1 AA, and `en`/`he` (RTL) i18n.                                                        | `DES-UI-001` – `DES-UI-012` (`12`)   |
| [infrastructure-ci-testing.md](./infrastructure-ci-testing.md)           | Profile-isolated `docker-compose.yml` (`base` `<= 2 GB` RSS via `1,952 MiB` limits + 4 opt-in profiles, standalone `127.0.0.1` ports), Nginx config, 6-persona `-bl` seed CLI & dev simulators, `TEC-024` 5-package distribution, `-deploy` Helm/K8s orchestration (`TEC-025`), 8-repo GitHub Actions CI matrix, and deterministic AI/security harnesses. | `DES-INF-001` – `DES-INF-011` (`11`) |
| [design-verification.md](./design-verification.md)                       | Comprehensive Design Verification audit confirming `100%` (`177 / 177` impl + `18 / 18` `STK`) bidirectional traceability, zero undecided choices, cross-document consistency, and SDLC Stage 3 Exit Gate sign-off.                                                                                                                                       | Verification Audit                   |
| [stage-1-verification.md](./stage-1-verification.md)                     | Stage 0 (`v0.0.1`) & Stage 1 (`v0.1.0`) Walking Skeleton test, live Compose/Nginx HTTPS, RAM budget (`292.59 MiB`), and Helm/kubeconform verification report.                                                                                                                                                                                             | Live Stage 1 Audit                   |
| [stage-2-verification.md](./stage-2-verification.md)                     | Stage 2 (`v0.2.0`) Identity, Sessions, RBAC & Account Lifecycle test, live Compose E2E (`45/45` Vitest, JWKS/MFA/BullMQ/GDPR), and RAM budget (`327.63 MiB`) verification report.                                                                                                                                                                         | Live Stage 2 Audit                   |
| [stage-3-verification.md](./stage-3-verification.md)                     | Stage 3 (`v0.3.0`) Core Workspace UX, Multi-Tenancy, Media & Real-Time test, live Compose E2E (`55/55` Vitest, RLS/EXIF/EICAR/WS/PDF/CSV/Audit Chain), and RAM budget (`342.94 MiB`) verification report.                                                                                                                                                 | Live Stage 3 Audit                   |
| [stage-4-verification.md](./stage-4-verification.md)                     | Stage 4 (`v0.4.0`) Security Hardening, Notifications, Compliance, Support, SEO & PWA test, live Compose E2E (`66/66` Vitest, Nonce CSP/HSTS/COPPA/Web Push/RFC 8058/SSRF/Moderation/DLQ/JWKS Rotate), and RAM budget (`425.23 MiB`) verification report.                                                                                                  | Live Stage 4 Audit                   |
| [stage-5-verification.md](./stage-5-verification.md)                     | Stage 5 (`v0.5.0`) Monetization, Quotas & Ad-Policy test, live Compose E2E (`77/77` Vitest, Catalog/VAT/Promo/Referrals, `402` Quotas, Webhook Recovery, Trial Reminders, Test Ads/SSV, `/ads.txt`), and RAM budget (`326.39 MiB`) verification report.                                                                                                   | Live Stage 5 Audit                   |

---

## Design ID Taxonomy (`DES-*`)

Every design decision is assigned a stable, traceable ID mapped directly to requirement IDs in [`docs/requirements/`](../requirements/README.md):

- **`DES-ARC-NNN`** — System Architecture, ADRs, Module Boundaries & Port Interfaces
- **`DES-DAT-NNN`** — Databases, Relational/Vector/Geo Schemas, RLS, Redis, MinIO & Client Storage
- **`DES-API-NNN`** — REST Endpoints, Real-Time WS/SSE, State Machines & Integration Protocols
- **`DES-SEC-NNN`** — Security Controls, Cryptography, Privacy/Consent, Observability & Resilience
- **`DES-UI-NNN`** — Design Tokens, Shared Packages, Web/Desktop/Mobile Routes, Components, a11y & i18n
- **`DES-INF-NNN`** — Local Docker Compose Infrastructure, Seeding, Packaging, CI/CD & Testing Harnesses

---

## Recommended Reading Order

1. Start with [system-architecture.md](./system-architecture.md) for `ADR-001`–`ADR-008`, 8-repository layouts, and the locked library registry.
2. Review [data-and-storage.md](./data-and-storage.md) and [api-and-integrations.md](./api-and-integrations.md) for authoritative schemas and API/protocol contracts.
3. Review [security-privacy-observability.md](./security-privacy-observability.md), [ui-and-clients.md](./ui-and-clients.md), and [infrastructure-ci-testing.md](./infrastructure-ci-testing.md) for cross-cutting controls, client UX, and DevEx/Helm/CI specs.
4. Consult [design-verification.md](./design-verification.md) for the complete `177 / 177` Requirements-to-Design traceability matrix and Stage 3 Exit Gate sign-off.
