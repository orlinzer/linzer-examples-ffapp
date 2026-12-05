# Budget & Constraints — Linzer Examples Full Featured Application

## 1. Budget Policy: Strictly $0

For the current planning and implementation phases, **Linzer Examples Full Featured Application operates on a strict $0 budget**:

- **Zero recurring cloud hosting bills** (no paid AWS/GCP/Azure instances, managed databases, or CDN retainers).
- **Zero paid SaaS subscriptions** (no paid auth providers, paid monitoring/analytics tiers, paid LLM APIs, or paid SMS/email gateways).
- **Zero paid developer program or store fees** (no Apple Developer Program, Google Play Console, or commercial code-signing certificates yet).
- **Zero paid assets or third-party SDK licenses** (open-source / MIT / Apache-2.0 / BSD-compatible dependencies only).

Every architectural decision must preserve a **100% functional $0 local developer & reviewer experience** while keeping clean adapter boundaries so real commercial services can be enabled later without rewriting business logic.

---

## 2. $0 Open-Source & Local-First Substitution Map

The table below shows how every infrastructure and third-party capability in the [Requirements](../requirements/README.md) is satisfied at **$0 cost**:

| Capability Area                                 | Commercial / Paid Production Option (`v2+`)          | $0 Local / Open-Source Equivalent (`v1`)                                                                                                       | Compose Profile |
| ----------------------------------------------- | ---------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------- | --------------- |
| **Primary Database + Search + Geo + Vectors**   | Managed Postgres / RDS + Algolia + Pinecone          | Single **PostgreSQL** container with `pgvector`, `PostGIS`, and native `tsvector` FTS                                                          | `base`          |
| **Connection Pooling**                          | Managed PgBouncer / RDS Proxy                        | Self-hosted **PgBouncer** container                                                                                                            | `base`          |
| **Cache, Rate Limiting, Queues, Locks**         | Managed Redis Cloud / Upstash                        | Self-hosted **Redis / Valkey** container                                                                                                       | `base`          |
| **Object Storage & Presigned URLs**             | AWS S3 / Cloudflare R2 + CloudFront                  | Self-hosted **MinIO** (or S3-compatible local gateway)                                                                                         | `base`          |
| **Transactional Email (Verify, Reset, Alerts)** | Postmark / Resend / SES                              | **Mailpit** local SMTP server + web inbox UI (`http://localhost:8025`)                                                                         | `base`          |
| **Third-Party OAuth / OIDC Identity**           | Google, GitHub, Sign in with Apple                   | Built-in dev-only **Mock OIDC** route inside `-gw` / `-bl` (`0 MB` extra container RAM; plus free GitHub/Google dev OAuth apps on `localhost`) | `base`          |
| **Billing, Subscriptions & IAP Webhooks**       | Live Stripe / Paddle + Apple StoreKit + Play Billing | **Stripe Test Mode** ($0) + **Local Billing & Store Webhook Simulator** + Xcode `.storekit` local config                                       | `base`          |
| **Push Notifications & SMS OTP**                | Live APNs / FCM / Twilio                             | **Web Push (free VAPID)** + **Local Push/SMS Dev Sink** (captures payloads/OTPs in dev UI)                                                     | `base`          |
| **Edge Proxy, TLS, Compression & WAF**          | Cloudflare WAF / CloudFront                          | **Nginx** (`nginx:1.27-alpine` with local TLS in `base` from Stage 1 -> **ModSecurity** OWASP CRS WAF & Brotli/Gzip caching in Stage 6)        | `base`          |
| **Observability (Traces, Metrics, Logs)**       | Datadog / Sentry / New Relic                         | **OpenTelemetry Collector + Prometheus + Grafana + Tempo + Loki**                                                                              | `observability` |
| **Product Analytics & Feature Flags**           | Amplitude / LaunchDarkly / PostHog Cloud             | **Built-in DB/Redis Feature Flag Engine** + self-hosted **OTel event sink** (or PostHog OSS)                                                   | `observability` |
| **AI / LLM & Embeddings (RAG)**                 | OpenAI / Anthropic / Vertex AI                       | Local **Ollama** (`qwen2.5:1.5b` + `nomic-embed-text`) + deterministic CI mock provider                                                        | `ai`            |
| **WebRTC TURN Relay & Group SFU**               | Twilio TURN / LiveKit Cloud / Daily                  | Self-hosted **`coturn`** + **LiveKit OSS** (or Mediasoup) in Docker                                                                            | `rtc`           |
| **Attachment Malware Scanning**                 | Cloud AV / VirusTotal API                            | Self-hosted **ClamAV** container + deterministic EICAR test-signature mock for CI                                                              | `security`      |
| **CI/CD, Secret & Vulnerability Scanning**      | Paid CI runners / Snyk / Veracode                    | **GitHub Actions** (free for public repos), **Gitleaks**, **Trivy**, **Dependabot**, **CodeQL**                                                | GitHub CI ($0)  |

---

## 3. Non-Financial Constraints

Budget is not the only constraint. Three practical engineering constraints shape the roadmap and feasibility ratings:

### 3.1 Operating System & Hardware Constraints

- **iOS / macOS Requirements:** Compiling native iOS apps, running the iOS Simulator, testing local StoreKit `.storekit` configurations, and building macOS desktop binaries require **macOS + Xcode**. On Linux-only local machines, iOS verification relies on GitHub Actions `macos` runners (subject to free-tier minute multipliers) or a macOS dev machine.
- **Physical Device & Entitlement Gates:** Features such as Face ID/Touch ID biometric prompts, PushKit/CallKit VoIP wakeups, App Attest, Universal Links against live HTTPS domains, and live Sign in with Apple cannot be verified end-to-end without a real device and/or a paid Apple Developer membership.
- **Laptop CPU / RAM Envelope:** Running Postgres + Redis + MinIO + Mailpit + Ollama + LiveKit + ClamAV + Prometheus/Grafana/Tempo/Loki simultaneously will exhaust an 8–16 GB laptop. Therefore, **Docker Compose profiles are mandatory**:
  - `base` profile (always on): Nginx TLS proxy, Gateway (`-gw`), Business Logic (`-bl`, with built-in dev-only Mock OIDC & local simulators), Web (`-web`), Postgres, PgBouncer, Redis, MinIO, Mailpit — **`<= 2 GB` hard RSS ceiling**, targeting `~1.1–1.5 GB RAM` typical per `NFR-PERF-002`.
  - Opt-in profiles: `--profile observability`, `--profile ai`, `--profile rtc`, `--profile security`.

### 3.2 Engineering Bandwidth & Complexity Constraint

- The [Requirements](../requirements/README.md) span **19 engineering domains (144 evaluated capabilities across 195 requirements) across 7 submodules (8 repositories including root)**. For a full product engineering organization, that scope represents multiple teams and 12–24+ months of work.
- To prevent an abandoned, half-built repository, the project must enforce:
  1. **Strict stage gates** (finish and verify Stage `N` before starting Stage `N+1`).
  2. **Code reuse across platforms** (shared OpenAPI codegen, shared design tokens, and cross-platform frameworks where appropriate).
  3. **Minimal, crisp domain surface** (one clean product domain instead of dozens of unrelated screens).

### 3.3 Legal & Compliance Text Constraint

- Without legal counsel, Privacy Policy, Terms of Service, Cookie Policy, and AI disclosure screens in this repository are **reference templates** demonstrating the technical mechanics (version tracking, consent gating, deletion/export workflows) — not binding legal advice.

---

## 4. Future Commercial Cost Activation Ledger (When Budget Becomes Available)

Nothing in the table below is required today. If **Linzer Examples Full Featured Application** is ever promoted from a $0 reference blueprint to a publicly hosted commercial product, these are the exact paid prerequisites to budget for:

| Item                                                       | Approximate Cost                                | Unlocks Requirements / Capabilities                                                                                              |
| ---------------------------------------------------------- | ----------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------- |
| **Custom Domain + DNS**                                    | ~$10–15 / year                                  | Live HTTPS, SPF/DKIM/DMARC email auth, `ads.txt`/`app-ads.txt`, AASA/`assetlinks.json`, `security.txt`, Search Console           |
| **Apple Developer Program**                                | $99 / year                                      | Sign in with Apple live server auth, APNs/PushKit/CallKit, App Attest, StoreKit Connect & Sandbox, TestFlight, App Store listing |
| **Google Play Console**                                    | $25 one-time                                    | Play Billing Console & RTDN, Play Integrity API, Play Internal Testing, Play Data Safety & store listing                         |
| **Production Cloud Compute & Managed DB/Storage**          | ~$20–100+ / month (usage-based)                 | Public multi-user hosting, managed backups/PITR, multi-region CDN, production TURN bandwidth                                     |
| **Edge WAF / DDoS (e.g., Cloudflare Free/Pro)**            | $0 (Free) – $20+/mo                             | Live edge WAF, DDoS mitigation, Turnstile bot protection, global CDN caching                                                     |
| **Transactional Email & SMS Gateways**                     | Usage-based (free dev tiers exist)              | Real external email inbox delivery and SMS OTP carrier delivery                                                                  |
| **Desktop Code Signing (macOS Notarization / Windows EV)** | Included in Apple $99/yr + Windows ~$100–400/yr | Trusted OS installation without Gatekeeper / SmartScreen warnings                                                                |
| **Managed LLM Inference APIs (Optional)**                  | Usage-based                                     | Higher-capability cloud LLM models (swapped into `LlmProvider` with zero core rewrite)                                           |
