# Requirements — Linzer Examples Full Featured Application

This directory contains the **Requirements** for **Linzer Examples Full Featured Application**, authored following ISO/IEC/IEEE 29148 requirements engineering practices and tailored to the project's **$0 budget** and **staged working-software** strategy.

---

## Document Suite

| Document                                                                             | Scope                                                                                                                                                | ID Prefix(es)    |
| ------------------------------------------------------------------------------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------- |
| [stakeholder-requirements.md](./stakeholder-requirements.md)                         | User personas, stakeholder catalog, business/user needs, and core cross-platform user journeys.                                                      | `STK-*`          |
| [functional-requirements.md](./functional-requirements.md)                           | What the software must do — testable, technology-agnostic functional behaviors across all domains and client platforms.                              | `FR-*`           |
| [non-functional-requirements.md](./non-functional-requirements.md)                   | Quantifiable quality attributes — security, privacy, compliance, performance, reliability, observability, accessibility, and i18n.                   | `NFR-*`          |
| [architectural-technical-requirements.md](./architectural-technical-requirements.md) | Structural architecture boundaries, hexagonal ports, multi-repo contracts, local $0 infrastructure, CI/CD, and OS/store technical specifications.    | `ARC-*`, `TEC-*` |
| [requirements-verification.md](./requirements-verification.md)                       | Verification results covering conflicts, duplications, taxonomy, ISO/IEC/IEEE 29148 quality criteria, and end-to-end traceability.                   | Audit Report     |
| [implementation-status.md](./implementation-status.md)                               | Live per-requirement implementation tracker (`143` Implemented, `7` Partial, `27` Planned at Stage 7A `v1.1.0`) linked to code and Stage 1–7A tests. | Status Tracker   |

---

## Requirement Taxonomy & Conventions

### ID Structure & Layer Ownership

- **`STK-NNN`** — Stakeholder / User Need (_why_ a capability exists and who benefits).
- **`FR-<DOMAIN>-NNN`** — Functional Requirement (_what_ observable user/API behavior the system delivers, stated as _"The system shall..."_).
- **`NFR-<ATTR>-NNN`** — Non-Functional Requirement (_how well / constraints_ — measurable quality standards across 7 attributes: `SEC`, `PRV`, `PERF`, `REL`, `OBS`, `A11Y`, `I18N`).
- **`ARC-NNN`** — Architectural Requirement (_structure_ — system boundaries, hexagonal ports, isolation, and data-flow topologies).
- **`TEC-NNN`** — Technical & Operational Requirement (_concrete tooling & artifacts_ — repos, Compose profiles, manifests, CI jobs, libraries, and runbooks).

### Implementation Status Legend

Every requirement row in the tables across this directory carries a live `Status` column synchronized with [implementation-status.md](./implementation-status.md):

- **`Implemented (v1.1.0)`** (and `v0.1.0`–`v1.0.0`) — Complete requirement verified in Stages 0–7A.
- **`Partial (v0.1.0–v0.5.0 -> SX)`** — Working foundation live and verified; remaining Phase 2 criteria ship in Stage `X` (`S7A`–`S8`).
- **`Planned (SX)`** — Designed in [`docs/design/`](../design/README.md) (`100%` coverage); scheduled for Phase 2 implementation in Stage `X` (`S7A`–`S8`) per [roadmap.md](../plans/roadmap.md).

### Priority Classification (MoSCoW)

| Priority     | Meaning in Linzer Examples Full Featured Application                                                                                                                                   |
| ------------ | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **`Must`**   | Core foundation required for the **`v1.0.0`** portfolio release (Stages 0–6) and 100% verifiable locally at **$0** (`Real ($0)` or `Sandbox ($0)`).                                    |
| **`Should`** | High-value production practices delivered in core or flagship stages (Stages 2–7) or via local **$0** sandboxes.                                                                       |
| **`Could`**  | Optional advanced modules (e.g., WebRTC, Ads), native mobile/desktop polish, and store-submission or commercial-account readiness (feature-flagged in Stages 5/7B/8 or post-`v1.0.0`). |

### Platform Scope Tags

When multiple tags apply, list them in canonical order: `Workspace`, `Deploy`, `Shared`, `Backend`, `Web`, `Mobile` (`iOS` / `Android`), `Desktop`, `Clients`, `All`. Never combine `All` with any of its constituent runtime platforms (`Backend`, `Web`, `Mobile`, `iOS`, `Android`, `Desktop`, `Clients`), and never combine `Clients` with individual client platforms.

- **`All`** — Applies across all runtime application repositories: `Backend` (`-gw` & `-bl`), `Web`, `Mobile`, and `Desktop`.
- **`Clients`** — Applies across all user-facing client applications (`Web`, `Mobile`, and `Desktop`), excluding `Backend`.
- **`Deploy`** — Cloud Kubernetes & Helm orchestration (`linzer-examples-ffapp-deploy`).
- **`Shared`** — Shared TypeScript packages (`@ffapp/contracts` across backend & clients; `@ffapp/tokens`, `@ffapp/api-client`, `@ffapp/core`, `@ffapp/ui-web` across clients) hosted in `linzer-examples-ffapp-shared` (may pair with `Workspace`, `Backend`, `Clients`, or `All`).
- **`Backend`** — Enforced across `linzer-examples-ffapp-gw` (Gateway) and `linzer-examples-ffapp-bl` (Business Logic), both **NestJS** with `@nestjs/platform-fastify`, TypeScript, Node.js 24 LTS.
- **`Web`** — Browser / SSR / PWA surface (`linzer-examples-ffapp-web`, **Next.js** App Router + React + TypeScript + Tailwind CSS).
- **`Mobile`** — iOS & Android client (`linzer-examples-ffapp-mobile`, **React Native + Expo** with Prebuild / Custom Dev Client, TypeScript), refined as `iOS` or `Android` where OS-specific.
- **`Desktop`** — Cross-platform desktop client (`linzer-examples-ffapp-desktop`, hardened **Electron** + React + TypeScript + Vite).
- **`Workspace`** — Orchestrator repository (`linzer-examples-ffapp`) and cross-repo governance (may pair with `Deploy`, `Shared`, `Clients`, or `All` when both the root orchestrator and submodules are governed).

### $0 Budget Delivery Modes

Every requirement specifies how it is satisfied under the strict **$0 budget constraint**:

- **`Real ($0)`** — Fully implemented and verified end-to-end with open-source/local tooling.
- **`Sandbox ($0)`** — Full production interface, state machine, UI, and contract tests backed by local simulators or free sandboxes (`Mailpit`, `MinIO`, `Ollama`, `coturn`, Stripe Test Mode, local webhook/push/SMS/IAP simulators).
- **`Account/OS-Gated`** — Code, manifests, and unit/contract tests built in the repo; live external verification awaits paid store accounts (Apple Developer $99/yr, Google Play $25), public DNS, or macOS/physical devices.
- **`Blueprint`** — Documented operational/commercial launch template deferred until commercial budget exists.
