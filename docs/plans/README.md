# Planning Documentation — Linzer Examples Full Featured Application

This directory contains the project **Planning** baseline for **Linzer Examples Full Featured Application** — defining the mission, repository scope, strict **$0 budget** strategy, specification feasibility, and staged working-software roadmap.

---

## Planning Documents

| Document                                                 | Purpose                                                                                                                                                                                                                                          |
| -------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| [goal.md](./goal.md)                                     | Project mission, core objectives, guiding architectural principles, target audience, and measurable success criteria.                                                                                                                            |
| [scope.md](./scope.md)                                   | 7-submodule topology (`-gw`, `-bl`, `-shared`, `-web`, `-mobile`, `-desktop`, `-deploy`), locked all-TypeScript + Helm stack, `@ffapp/contracts`, _Linzer Hub_ domain, Nginx + ModSecurity, standalone ports, 3-tier scope, and platform matrix. |
| [budget-and-constraints.md](./budget-and-constraints.md) | Strict $0 budget policy, full open-source/local-first substitution map, OS/hardware/laptop constraints, and future commercial cost activation ledger.                                                                                            |
| [feasibility-analysis.md](./feasibility-analysis.md)     | Engineering and $0 feasibility verdict across all **19 categories (144 evaluated capabilities + 6 Stage-0/1 workspace, backend-split, shared-package & deploy requirements)** linked 100% to requirement IDs.                                    |
| [roadmap.md](./roadmap.md)                               | Time-agnostic, staged delivery plan (`Stage 0` – `Stage 8`) ensuring a working, tested application at every stage, with flexible part-time/full-time effort guidance.                                                                            |
| [plan-verification.md](./plan-verification.md)           | Plan-level verification audit checking Goal/Scope/Budget alignment, stage dependency soundness, port/effort realism, risk coverage, and Stage 0 Go/No-Go readiness.                                                                              |

---

## Key Planning Takeaways

- **Budget:** Strictly **$0** for all development and demonstration phases (100% self-hosted Docker Compose + free GitHub Actions CI + local sandboxes/simulators).
- **Requirements Feasibility:** Across **144 evaluated capabilities** (captured in **195 requirements** in [`docs/requirements/`](../requirements/README.md)), **118 (81.9%)** are runnable and testable end-to-end at **$0** (`88` Full + `30` Local/Sandbox); **24 (16.7%)** are code/manifest-complete with live verification gated on paid store accounts, public DNS, or macOS/physical devices; only **2 (1.4%)** are purely commercial/blueprint-only at $0.
- **Timeline & SDLC Strategy:** Governed by [sdlc.md](../workflow/sdlc.md) (**Phase 1 Waterfall** through first `v1.0.0` Maintenance -> **Phase 2 Agile** 2-week sprints thereafter). Planning, Requirements (`195` IDs), and full System Design ([docs/design/](../design/README.md)) are completed upfront before coding; technical implementation then executes in dependency-ordered increments (`Stage 0` – `Stage 6` targeting **Checkpoint 2 `v1.0.0`**, with **Stage 3 `v0.3.0`** as mid-point validation gate and **Stages 7–8 `v1.1.0`/`v1.2.0`** delivered in Phase 2 Agile sprints).

---

## Locked Stage 0 Decisions (Ready for Implementation)

All foundational decisions are locked and verified in [plan-verification.md](./plan-verification.md) (`6/6` Go/No-Go) and fully specified across `ADR-001`–`ADR-008` in [system-architecture.md](../design/system-architecture.md):

1. **Reference Product Domain (`ADR-001`):** **Multi-Tenant Collaborative Workspace & Ops Hub** (working name: **Linzer Hub**), kept crisp around 3 core entities (`Workspace`, `Item`, `Comment/Activity`).
2. **All-TypeScript + Helm 7-Submodule Stack (`ADR-002`, `ADR-007`, `ADR-008`):** Split **NestJS (`@nestjs/platform-fastify`)** Gateway (`-gw`) + Hexagonal Business Logic (`-bl`) with Drizzle/`pg`, Zod, `nestjs-pino`, BullMQ; **TypeScript** `@ffapp/contracts` + 3-layer client packages (`-shared`); **Next.js** (`-web`); hardened **Electron** (`-desktop`); **React Native + Expo Prebuild** (`-mobile`); and **Helm 3 + Kubernetes** (`-deploy`).
3. **Standalone OS-Safe Host Port Map & Nginx Edge (`ADR-003`, `ADR-008`):** Standard standalone ports (`Nginx 8443` + Stage 6 ModSecurity OWASP CRS, `Web 3000`, `GW 4000`, internal `BL 4100`, `Desktop Vite 5173`, `Expo Metro 8081`, `Postgres 5432`, `PgBouncer 6432`, `Redis 6379`, `MinIO 9000/9001`, `Mailpit 8025/1025`, `Grafana 3001`, `Prometheus 9090`, `Ollama 11434`, `LiveKit 7880`, `coturn 3478`, internal-only OTel/Tempo/Loki/ClamAV) — all `127.0.0.1`-bound with `${VAR:-default}` overrides.
4. **Primary Target Checkpoint:** **Checkpoint 2 — Stage 6 (`v1.0.0` Core Portfolio Release)**, with **Checkpoint 1 (`v0.3.0`)** as mid-point gate and **Stages 7–8 (`v1.1.0` / `v1.2.0`)** as Phase-2 extensions.
