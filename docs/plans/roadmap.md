# Staged Delivery Roadmap & Flexible Timeline — Linzer Examples Full Featured Application

Because there is **no fixed calendar deadline** and a **$0 budget**, this roadmap is organized around **dependency-ordered, working-software stages** mapped directly to the requirement IDs in [`docs/requirements/`](../requirements/README.md).

> **Golden Rule — Always-Working Software:** Every stage from **Stage 1 onward** must end with a **bootable, tested, CI-green application** (`docker compose up` + runnable clients) demonstrating real end-to-end user flows. Incomplete features from future stages must never appear as broken buttons or "Coming Soon" screens (`FR-COMP-009`).
>
> **SDLC Alignment ([sdlc.md](../workflow/sdlc.md)):** Planning (`docs/plans/`), Requirements (`docs/requirements/`), and full System Design (`docs/design/`) finish upfront under **Phase 1 Waterfall**. Technical build stages `Stage 0`–`Stage 6` then execute as ordered integration increments inside **SDLC Stage 4 (Implementation)**, followed by **SDLC Stage 5 (Testing)**, **Stage 6 (`v1.0.0` Deployment)**, and **Stage 7 (First Maintenance)**. Once `v1.0.0` enters Maintenance, `Stage 7A` (AI/RAG), `Stage 7B` (WebRTC), and `Stage 8` (Native OS/Store Readiness) execute under **Phase 2 Agile** 2-week sprints.

---

## 1. Stage Dependency Graph & Release Checkpoints

```mermaid
flowchart TD
    S0["Stage 0 (v0.0.1)\nArchitecture & Contracts Lock"] --> S1["Stage 1 (v0.1.0)\nWalking Skeleton & DevEx Foundation"]
    S1 --> S2["Stage 2 (v0.2.0)\nIdentity, Sessions, RBAC & Accounts"]
    S2 --> S3["Stage 3 (v0.3.0)\nCore Workspace UX, Media & Real-Time\n(First Usable Product Checkpoint)"]
    S3 --> S4["Stage 4 (v0.4.0)\nSecurity, Notifications, Compliance, SEO & PWA"]
    S4 --> S5["Stage 5 (v0.5.0)\nMonetization, Quotas & Ad-Policy Reference"]
    S5 --> S6["Stage 6 (v1.0.0)\nObservability, Resilience & Production Ops\n(Core Portfolio Release)"]
    S6 --> S7A["Stage 7A (v1.1.0)\nAI Assistant & Tenant RAG\n(--profile ai)"]
    S6 --> S7B["Stage 7B (v1.1.0)\nWebRTC Video/Audio Rooms\n(--profile rtc)"]
    S7A --> S8["Stage 8 (v1.2.0)\nNative OS Polish & Store Readiness"]
    S7B --> S8
    S8 -.->|Only when budget approved| Launch["Commercial Launch Gate\n(Apple/Play Enrollment, Domain, Cloud)"]
```

### Natural "Pause or Ship" Checkpoints

You can pause, demo, or ship the project cleanly at three major checkpoints without leaving half-finished work:

1. **Checkpoint 1 — Stage 3 (`v0.3.0`, Mid-Point Validation Gate):** A real, secure, multi-tenant, real-time cross-platform application with auth, workspaces, search, media uploads, and offline sync.
2. **Checkpoint 2 — Stage 6 (`v1.0.0`, Primary Target Release):** A full production-hardened SaaS blueprint covering `100%` of `Must` requirements at `$0` with compliance gates, monetization simulators, SEO/PWA, observability, and operational resilience.
3. **Checkpoint 3 — Stage 8 (`v1.2.0`, Phase-2 Extension):** The complete showcase layering local AI/RAG (`--profile ai`), WebRTC rooms (`--profile rtc`), and native OS/store readiness artifacts on top of `v1.0.0`.

---

## 2. Flexible Effort & Pacing Guide (No Hard Dates Yet)

Use the effort estimates below to project your own calendar timeline once you choose a weekly cadence:

| Stage       | Release Tag  | Size | Est. Solo Full-Time (~40h/wk) | Est. Solo Part-Time (~10h/wk) | Working Deliverable at Exit                                                                 |
| ----------- | ------------ | ---- | ----------------------------- | ----------------------------- | ------------------------------------------------------------------------------------------- |
| **Stage 0** | `v0.0.1`     | `S`  | 0.5 – 1 week                  | 1 – 2 weeks                   | Locked domain, stacks, ports, ADRs, initialized submodules                                  |
| **Stage 1** | `v0.1.0`     | `M`  | 1 – 2 weeks                   | 3 – 5 weeks                   | Bootable Compose stack + all 7 submodules talking via `@ffapp/*` & typed OpenAPI + green CI |
| **Stage 2** | `v0.2.0`     | `L`  | 2 – 3 weeks                   | 6 – 9 weeks                   | Production auth, Passkeys/MFA, rotating tokens, sessions, GDPR export/delete                |
| **Stage 3** | `v0.3.0`     | `XL` | 4 – 6 weeks                   | 12 – 18 weeks                 | Working multi-tenant collaborative app (search, media, WS, offline, i18n, a11y)             |
| **Stage 4** | `v0.4.0`     | `L`  | 2 – 3 weeks                   | 6 – 9 weeks                   | Security headers, webhooks, notifications, consent/legal gates, UGC mod, SEO/PWA            |
| **Stage 5** | `v0.5.0`     | `M`  | 2 weeks                       | 5 – 7 weeks                   | Cross-platform billing/entitlements, quotas, webhook simulator, optional test ads           |
| **Stage 6** | `v1.0.0`     | `L`  | 2 – 3 weeks                   | 6 – 9 weeks                   | OTel/Grafana profile, replay, feature flags, WAF/caching, backups, E2E + CWV CI             |
| **Stage 7** | `v1.1.0`     | `L`  | 3 – 4 weeks                   | 8 – 12 weeks                  | Local Ollama RAG assistant (guardrails + evals) & WebRTC (`coturn` + SFU) rooms             |
| **Stage 8** | `v1.2.0`     | `L`  | 2 – 4 weeks                   | 6 – 10 weeks                  | Mobile/Desktop native polish (biometrics, widgets, maps, calendar, store manifests)         |
| **Total**   | **`v1.2.0`** | —    | **~19 – 28 weeks**            | **~53 – 81 weeks**            | **Complete cross-platform reference blueprint ($0)**                                        |

> **Pacing Tip:** Reaching the primary target **`v1.0.0` (Stages 0–6)** takes roughly **~14–20 weeks full-time** (exact sum `13.5–20.0` weeks) or **39–59 weeks part-time** for a solo engineer. With the locked end-to-end TypeScript stack (**NestJS + Fastify** Gateway `-gw` + Business Logic `-bl` sharing `@ffapp/contracts`, **Next.js** Web, **Electron** Desktop sharing `@ffapp/ui-web`, and **React Native + Expo Prebuild** Mobile sharing `@ffapp/core`/`@ffapp/tokens`/`@ffapp/api-client`), plus Helm/K8s orchestration in `-deploy`, delivery stays toward the lower end of these ranges.

---

## 3. Detailed Stage Breakdown

### Stage 0 — Architecture, Contracts & Submodule Bootstrap (`v0.0.1`)

- **Objective:** Record the locked foundational choices as ADRs and initialize all seven child repositories so implementation starts aligned.
- **Activities:**
  - Export locked `ADR-001`–`ADR-008` from [system-architecture.md](../design/system-architecture.md) into `docs/adr/` (_Linzer Hub_ 3-entity domain, all-TypeScript stack with split **NestJS + `@nestjs/platform-fastify`** `-gw` & `-bl`, standalone OS-safe host port map, Hexagonal `-bl` boundaries, `@ffapp/contracts` + 3-layer `-shared` packages, locked client state/i18n/packaging, Nginx + ModSecurity edge proxy, and `-deploy` Helm/K8s repo).
  - Create and register the seven child repositories (`linzer-examples-ffapp-gw`, `-bl`, `-shared`, `-web`, `-mobile`, `-desktop`, `-deploy`) with `main` and `dev` branches.
- **Requirements Covered:** `ARC-001`, `ARC-002`, `ARC-017` (package architecture), `ARC-018` (`-gw`/`-bl` split), `TEC-001`, `TEC-025` (`-deploy` repo scaffold) (planning foundation for `STK-001`–`STK-018`).
- **Exit Gate (Working Check):** All 7 child submodules clone cleanly via `git clone --recurse-submodules`, and `ADR-001`–`ADR-008` are committed in `docs/adr/`.

---

### Stage 1 — Walking Skeleton & Core DevEx Foundation (`v0.1.0`)

- **Objective:** Establish the one-command local environment, automated CI quality gates, split NestJS (`@nestjs/platform-fastify`) Gateway (`-gw`) + Hexagonal Business Logic (`-bl`) skeletons, full-stack `@ffapp/contracts` + 3-layer client packages (`-shared`), typed API contract pipeline, and hardened Electron shell.
- **What Works at the End of Stage 1:**
  - Running `./run.sh start` / `docker compose up` boots the lean `base` stack (`<= 2 GB` RSS) on standalone OS-safe ports: PostgreSQL (with `pgvector` + `PostGIS`), `PgBouncer`, Redis, MinIO, Mailpit, local `Nginx` (`nginx:1.27-alpine`) TLS reverse proxy (`8443`), `linzer-examples-ffapp-gw` (`4000`), `linzer-examples-ffapp-bl` (internal `4100`), and `linzer-examples-ffapp-web` (`3000`).
  - Gateway (`-gw`) and Business Logic (`-bl`) share `@ffapp/contracts`; `-gw` exposes `/healthz`, `/readyz`, `/api/v1/meta`, and emits an OpenAPI 3.1 schema (with RFC 9457 error responses) forwarding internal calls to `-bl`.
  - `linzer-examples-ffapp-shared` publishes `@ffapp/contracts`, `@ffapp/tokens`, `@ffapp/api-client`, `@ffapp/core`, and `@ffapp/ui-web`; Next.js (Web), Electron (Desktop with hardened `contextIsolation`/`sandbox`/preload IPC per `NFR-SEC-017`), and React Native + Expo (Mobile) skeleton apps launch, share compiled tokens/client logic, and render live system status.
  - Deterministic seed CLI in `-bl` creates base personas (`free`, `trial`, `pro`, `grace`, `admin`, `reviewer`).
  - GitHub Actions CI is green independently across all 7 submodules + root (lint, format, typecheck, boundary lint, unit/contract tests, Gitleaks secret scan, Trivy/Dependabot vulnerability scanning).
- **Requirements Covered:** `FR-COMP-009`, `NFR-SEC-005`, `NFR-SEC-009`, `NFR-SEC-010`, `NFR-SEC-017`, `NFR-PERF-002`, `NFR-REL-001` (graceful shutdown), `NFR-REL-004`, `ARC-003`, `ARC-004`, `ARC-015`, `ARC-016` (config shell), `ARC-017`, `ARC-018`, `TEC-002`, `TEC-003` (seed personas), `TEC-004`, `TEC-005`, `TEC-006` (CI/security foundation), `TEC-014` (local Nginx TLS in `base`), `TEC-024`.
- **Repos Touched:** Root, `-gw`, `-bl`, `-shared`, `-web`, `-mobile`, `-desktop`, `-deploy`.

---

### Stage 2 — Identity, Sessions, RBAC & Account Lifecycle (`v0.2.0`)

- **Objective:** Build a production-grade authentication, session security, authorization, and GDPR account management core across every platform.
- **What Works at the End of Stage 2:**
  - Users explore in Guest mode and seamlessly migrate local guest data upon sign-up.
  - Sign up, verify email (via local Mailpit), log in with Argon2id passwords (with lockout/rate limits/compromised-password checks), built-in dev-only Mock OIDC OAuth across `-gw`/`-bl`, TOTP MFA, or WebAuthn Passkeys over local HTTPS.
  - Sessions use bounded JWTs (with JWKS `kid` rotation), rotating refresh tokens with reuse-family revocation, platform-native secure storage (`HttpOnly` cookies / Keychain / Keystore / OS Keyring), cross-tab Web logout sync, and strict CSRF/CORS.
  - Core Redis-backed background worker queue (`ARC-009` core worker loop & retry backoff) runs async GDPR JSON/CSV data exports (`FR-ACCT-005`); users view/revoke active devices, link multiple OAuth identities, receive security alerts on sensitive changes, and self-delete accounts (both in-app and via public web URL, purging local offline caches and drafts).
  - Protected routes and deep links preserve target URLs through authentication.
- **Requirements Covered:** `FR-AUTH-001`, `FR-AUTH-002`, `FR-AUTH-003`, `FR-AUTH-004`, `FR-AUTH-006`, `FR-AUTH-007`, `FR-AUTH-009`, `FR-ACCT-001`, `FR-ACCT-002`, `FR-ACCT-003`, `FR-ACCT-004`, `FR-ACCT-005`, `FR-ACCT-006`, `FR-ACCT-007`, `FR-ACCT-008`, `FR-ACCT-009`, `NFR-SEC-001`, `NFR-SEC-002`, `NFR-SEC-003`, `NFR-SEC-004`, `NFR-SEC-007`, `ARC-005`, `ARC-009` (core Redis worker queue), `TEC-007` (`jwks.json`), `TEC-012` (credential storage & cross-tab sync), `TEC-013` (`libphonenumber`).
- **Repos Touched:** `-gw`, `-bl`, `-shared`, `-web`, `-mobile`, `-desktop`.

---

### Stage 3 — Core Application UX, Multi-Tenancy, Media & Real-Time Sync (`v0.3.0`)

- **Objective:** Deliver the complete core product experience so the app is genuinely useful, collaborative, accessible, internationalized, and offline-capable.
- **What Works at the End of Stage 3:**
  - Multi-tenant workspaces with expiring invites, strict tenant DB isolation, time-partitioned immutable audit logs (with pseudonymized `actor_hash`), and an internal Admin Console (`FR-TEN-003`) launching with **User/Workspace Lookup + Audit Log Viewer** tabs only (zero placeholder tabs per `FR-COMP-009`; Moderation/DLQ and Feature Flags/Replay tabs activate in Stages 4 and 6).
  - Full item workspace: rich Markdown editor with `@mentions` & DOMPurify sanitization, visibility scopes, comments/reactions/activity feeds, full-text search & faceted filters, cursor pagination, virtualized lists, soft-delete trash with undo, restore, and manual "Empty Trash" (automated TTL purge added in Stage 6), optimistic concurrency (`ETag`), draft autosave, skeleton/empty states, starter templates, and changelog.
  - Presigned MinIO media upload with client cropping, magic-byte validation, EXIF/GPS stripping, BlurHash placeholders, and async malware scanning (`--profile security` ClamAV or EICAR mock, executing on the Stage 2 `ARC-009` worker queue).
  - Real-time WebSocket/SSE updates & presence, offline local cache with idempotent background sync, CSV/JSON async import with progress (on `ARC-009` workers), server-side PDF export, `Cmd/Ctrl+K` command palette, dark mode (zero flash + cross-tab sync), i18n (including an RTL locale + UTC/local timezone + regional preferences), and WCAG 2.1 AA accessibility compliance.
- **Requirements Covered:** `FR-UX-001`, `FR-UX-002`, `FR-UX-003`, `FR-UX-004`, `FR-UX-005`, `FR-UX-006`, `FR-UX-007`, `FR-UX-008`, `FR-UX-010`, `FR-UX-011`, `FR-UX-012`, `FR-UX-016`, `FR-UX-017`, `FR-UX-019`, `FR-UX-020`, `FR-UX-021`, `FR-UX-023`, `FR-UX-024`, `FR-UX-027`, `FR-UX-029`, `FR-TEN-001`, `FR-TEN-002`, `FR-TEN-003` (Users/Workspaces + Audit Logs), `NFR-PRV-005`, `NFR-A11Y-001`, `NFR-I18N-001`, `ARC-006`, `ARC-009` (media scan & import jobs), `ARC-010`, `ARC-011`, `TEC-012` (offline local cache), `TEC-013` (DOMPurify, FTS, BlurHash, PDF).
- **Repos Touched:** `-gw`, `-bl`, `-shared`, `-web`, `-mobile`, `-desktop`.

---

### Stage 4 — Security Hardening, Notifications, Compliance, Support, SEO & PWA (`v0.4.0`)

- **Objective:** Add the compliance, trust-and-safety, messaging, discoverability, and security hardening layers required for public beta readiness.
- **What Works at the End of Stage 4:**
  - Strict web security headers (`CSP` with scoped checkout/ad rules, `HSTS`, `frame-ancestors 'none'`), `/.well-known/security.txt`, break-glass key rotation runbook, mobile ATS/NSC transport configs, pluggable client attestation (`Turnstile` test key / mock), scoped API keys, HMAC-signed outbound webhooks with retries/DLQ, and deduplicated inbound webhook verification.
  - Persistent in-app notification center with badge sync, quiet hours/DND, RFC 8058 one-click unsubscribe, just-in-time permission warm-up flows, Web Push (VAPID), push token lifecycle + local push/email bounce simulator.
  - Opt-in granular cookie consent banner (blocks analytics pre-consent), Privacy Policy/ToS version tracking with blocking re-acceptance gate, age-gate UI, and in-app OSS licenses/SBOM screen.
  - UGC report/block controls wired to the newly activated **Moderation Queue & DLQ Replay** tabs in the Admin Console (`FR-TEN-003`), in-app support form + `/status` page, searchable FAQ help center, branded error pages (`401`–`504`), and toggleable maintenance mode.
  - Public SSR pages with `robots.txt`, dynamic `sitemap.xml`, canonical/OG/Twitter metadata, `JSON-LD`, PWA manifest, and Service Worker update prompt.
- **Requirements Covered:** `FR-COMP-001`, `FR-COMP-003`, `FR-COMP-004`, `FR-COMP-005`, `FR-COMP-006`, `FR-COMP-007`, `FR-NOTF-001`, `FR-NOTF-002`, `FR-NOTF-003`, `FR-TEN-003` (Moderation & DLQ tabs), `FR-TEN-004`, `FR-SUP-001`, `FR-SUP-002`, `FR-SUP-003`, `FR-SUP-004`, `FR-SUP-005`, `FR-SUP-008`, `NFR-SEC-006`, `NFR-SEC-008`, `NFR-SEC-012` (least-privilege DB roles & column/storage encryption), `NFR-SEC-013`, `NFR-SEC-016`, `NFR-PRV-001`, `NFR-REL-001` (DLQs & cron locks), `ARC-008`, `ARC-009` (DLQs, cron locks & outbound webhooks), `ARC-014`, `TEC-007` (`security.txt`, `robots.txt`, `sitemap.xml`, `manifest.webmanifest`), `TEC-008`, `TEC-009`, `TEC-015` (break-glass rotation runbook), `TEC-016`.
- **Repos Touched:** `-gw`, `-bl`, `-shared`, `-web`, `-mobile`, `-desktop`.

---

### Stage 5 — Monetization, Quotas & Optional Ad-Policy Reference Flows (`v0.5.0`)

- **Objective:** Prove cross-platform subscription entitlements, extensible usage metering, billing edge cases, and optional feature-flagged ad slots using $0 sandboxes and local simulators.
- **What Works at the End of Stage 5:**
  - Workspace plans (`Free`, `Trial`, `Pro`) fetched dynamically from Stripe Test Mode / local catalog simulator with transparent pricing, VAT/tax display, promo codes, and referral attribution.
  - Local Webhook Simulator UI triggers renewal success, failed payment -> grace period -> dunning -> account hold banners, trial 48h reminders, refunds, chargebacks, and Family Sharing revocations — immediately syncing entitlements across Web, Mobile, and Desktop.
  - Live usage metering enforces storage, seat, and item caps with 80%/100% upgrade warnings, exposing a pluggable meter registry ready for Stage 7 AI token caps (`FR-AI-006`).
  - _(Optional `Could`, feature-flagged)_ Free tier renders consent-gated test ad slots (fixed container dimensions, official test IDs, backend SSV verification, `/ads.txt` & `/app-ads.txt` routes) that disappear immediately when upgrading to Pro.
- **Requirements Covered:** `FR-BILL-001`, `FR-BILL-002`, `FR-BILL-003`, `FR-BILL-004`, `FR-BILL-005`, `FR-BILL-006`, `FR-BILL-007`, `FR-BILL-008`, `FR-BILL-009`, `FR-BILL-010`, `FR-BILL-011` _(optional)_, `FR-BILL-012` _(optional)_, `ARC-007`, `TEC-003` (billing/webhook simulator), `TEC-019` (`/ads.txt`, `/app-ads.txt`).
- **Repos Touched:** `-gw`, `-bl`, `-shared`, `-web`, `-mobile`, `-desktop`.

---

### Stage 6 — Observability, Resilience & Production Ops (`v1.0.0` Core Release)

- **Objective:** Elevate the working application to production operational maturity with end-to-end observability, fault tolerance, backup drills, and CI quality gates.
- **What Works at the End of Stage 6:**
  - `docker compose --profile observability up` launches OpenTelemetry Collector, Prometheus, Grafana, Tempo, and Loki with pre-provisioned SLO/latency/error dashboards, crash symbolication pipelines, and PII-scrubbed structured JSON logs carrying end-to-end `traceparent` IDs.
  - Consent-gated product analytics (event taxonomy, funnels, dwell time), `rrweb` session replay with strict PII masking, and built-in feature flags / percentage rollouts / A/B experiments (activating the **Feature Flags & Session Replay** tabs in Admin Console `FR-TEN-003`).
  - Strict DB `statement_timeout`, Redis cache invalidation, outbound circuit breakers/jittered retries, minimum-version force-update gate, ModSecurity OWASP CRS WAF/Brotli/Gzip/immutable-caching rules activated on the local Nginx edge proxy, automated encrypted backup + restore drill script, and scheduled data-retention purge workers (operational logs, expired tokens/trash, deleted PII, and privileged expired audit partition drops).
  - Full core Helm 3 umbrella chart + Kubernetes manifests (`gw`, `bl`, `worker`, `web`, `infrastructure`, `observability`, HPA, PDBs, NetworkPolicies, Ingress NGINX + ModSecurity + `cert-manager`, backup/retention CronJobs) validated via `helm lint` and `kubeconform` in `linzer-examples-ffapp-deploy` (`TEC-025`).
  - CI enforces Playwright E2E tests, axe-core a11y audits, and Lighthouse Core Web Vitals performance budgets.
- **Requirements Covered:** `FR-TEN-003` (Feature Flags & Replay tabs), `FR-SUP-006`, `NFR-SEC-012` (encrypted backups), `NFR-PRV-003`, `NFR-PRV-004`, `NFR-PERF-001`, `NFR-PERF-003`, `NFR-REL-002`, `NFR-REL-003`, `NFR-REL-005`, `NFR-OBS-001`, `NFR-OBS-002`, `NFR-OBS-003`, `ARC-016`, `TEC-006` (E2E, CWV, axe-core gates), `TEC-014` (Nginx ModSecurity WAF, compression & caching), `TEC-015` (encrypted backup & restore drill), `TEC-017`, `TEC-025` (core Helm/K8s orchestration).
- **Repos Touched:** Root, `-gw`, `-bl`, `-shared`, `-web`, `-mobile`, `-desktop`, `-deploy`.

---

### Stage 7 — Advanced Capabilities: AI Assistant (RAG) & WebRTC Rooms (`v1.1.0`)

- **Objective:** Layer high-value modern capabilities behind opt-in Docker Compose profiles (`--profile ai`, `--profile rtc`) without bloating the base stack. _(Stage 7A and Stage 7B can be built independently or in parallel.)_
- **What Works at the End of Stage 7:**
  - **Stage 7A — AI Chatbot & Tenant RAG (`--profile ai`):** Local Ollama + `pgvector` hybrid retrieval strictly filtered by workspace/ACL, SSE streaming chat with clickable citations and low-confidence refusals, upfront EU AI Act Art. 50 disclosure & provenance metadata, PII redaction, prompt-injection defenses, least-privilege tool-calling with HITL write confirmation, AI token/rate meters registered onto `FR-BILL-007`, fallback routing, OTel prompt traces, and deterministic CI regression evals.
  - **Stage 7B — WebRTC Real-Time Audio/Video (`--profile rtc`):** Authenticated signaling + self-hosted `coturn` (ephemeral HMAC creds) + LiveKit OSS SFU, pre-call device/mic-level lobby with audio-only fallback, mute/camera/screen-share/virtual blur controls, simulcast + ICE restart + `getStats()` QoS logging, and explicit call-recording consent with persistent indicators.
- **Requirements Covered:**
  - **7A (AI):** `FR-AI-001`, `FR-AI-002`, `FR-AI-003`, `FR-AI-004`, `FR-AI-005`, `FR-AI-006`, `NFR-SEC-015`, `NFR-PRV-002`, `NFR-OBS-004`, `ARC-013`, `TEC-022`.
  - **7B (WebRTC):** `FR-RTC-001`, `FR-RTC-002`, `FR-RTC-003`, `FR-RTC-005`, `NFR-PERF-004`, `ARC-012`.
  - **Cloud K8s Profiles (`-deploy`):** `TEC-025` (optional `ai` & `rtc` Helm subcharts).
- **Repos Touched:** Root, `-gw`, `-bl`, `-shared`, `-web`, `-mobile`, `-desktop`, `-deploy`.

---

### Stage 8 — Native OS Polish, Store Readiness & Commercial Launch Blueprint (`v1.2.0`)

- **Objective:** Complete mobile/desktop native integrations and prepare all store-submission manifests, compliance inventories, and release runbooks so the app is ready if/when a commercial budget is approved.
- **What Works at the End of Stage 8:**
  - Mobile & Desktop native integrations: Biometric app lock, Sign in with Apple iOS adapter, AutoFill/OTP configs, live APNs/FCM adapters, Share Sheets/Shortcuts, QR camera scanner, maps/PostGIS + calendar `.ics`/RRULE reminders, HLS/PiP media controls, voice notes, haptics, mobile OS state restoration, Android Glance widget / `FLAG_SECURE`, native VoIP lifecycles, mobile screen sharing (`ReplayKit`/`MediaProjection`), desktop signed auto-updates (`FR-SUP-009`), native desktop Open/Save dialogs, throttled native store review prompts, and R8/ProGuard hardening.
  - Store-readiness artifacts and commercial blueprints committed in repo: `PrivacyInfo.xcprivacy`, `apple-app-site-association`, `assetlinks.json`, `Info.plist` export/ad/ATT/rationale keys, iOS release ATS verification, native subscription-management & CMP bindings, App Privacy & Play Data Safety inventory tables, store review notes, TestFlight/Play workflow templates, ASO metadata template, and developer cert/account renewal checklist.
- **Requirements Covered:** `FR-AUTH-005`, `FR-AUTH-008`, `FR-AUTH-010`, `FR-COMP-002`, `FR-COMP-008`, `FR-BILL-003` (native OS manage-subscription sheet), `FR-BILL-011` (mobile CMP/UMP binding), `FR-NOTF-004`, `FR-UX-009`, `FR-UX-013`, `FR-UX-014`, `FR-UX-015`, `FR-UX-018`, `FR-UX-022`, `FR-UX-025`, `FR-UX-026`, `FR-UX-028`, `FR-RTC-002` (mobile screen sharing), `FR-RTC-004`, `FR-SUP-007`, `FR-SUP-009`, `NFR-SEC-011`, `NFR-SEC-014`, `TEC-010`, `TEC-011`, `TEC-016` (iOS release ATS verification), `TEC-018`, `TEC-019` (`apple-app-site-association`, `assetlinks.json`), `TEC-020`, `TEC-021`, `TEC-023`.
- **Repos Touched:** `-gw`, `-bl`, `-shared`, `-web`, `-mobile`, `-desktop`, Root `docs/`.

---

## 4. Standard Definition of Done (Applies to Every Stage)

Before closing any stage and tagging a milestone release:

1. **Zero Broken Flows:** Every visible UI button, route, and API endpoint works end-to-end against the local Compose stack.
2. **Automated Verification Green:** Format, lint, typecheck, unit/contract tests, and security/secret scans pass across all touched repositories.
3. **Seed & Clean-Boot Verified:** Running the documented quickstart from a clean database boots cleanly and passes the stage's smoke checklist.
4. **Docs Updated:** READMEs, OpenAPI spec, and stage status checkboxes stay synchronized with actual behavior.
