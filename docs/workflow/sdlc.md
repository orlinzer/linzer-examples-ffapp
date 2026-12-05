# Software Development Lifecycle (SDLC) Workflow — Linzer Examples Full Featured Application

This document establishes the **Software Development Lifecycle (SDLC)** governing **Linzer Examples Full Featured Application** (**Linzer Hub**). It defines the **7 sequential lifecycle stages**, their **cumulative dependency rules**, and the project's **Two-Phase Hybrid SDLC Model** (Waterfall through first production Maintenance, transitioning to Agile thereafter).

---

## 1. The 7 Standard SDLC Stages & Cumulative Dependency Rule

Every release cycle executes seven standard SDLC stages in strict order. **Every stage depends on all of its previous stages** — no stage may start until every preceding stage has satisfied its verification gate:

```mermaid
flowchart LR
    S1["1. Planning\n(Goal, Scope, Budget,\nTimeline, Feasibility)"] --> S2["2. Requirements Analysis\n(STK, FR, NFR, ARC, TEC\n195 Requirements)"]
    S2 --> S3["3. Design\n(Architecture, DB, APIs,\nSecurity, UI, Infra/CI)"]
    S3 --> S4["4. Implementation\n(Coding Across 7 Submodules\nper Locked Design Specs)"]
    S4 --> S5["5. Testing\n(Automated & Manual QA,\nPerf & Security Audits)"]
    S5 --> S6["6. Deployment\n(CI/CD Release, Tags,\nmain Promotion)"]
    S6 --> S7["7. Maintenance\n(Monitoring, Fixes,\nDrills & Updates)"]
    S7 -.->|"Phase 2 Transition:\n2-Week Agile Sprints\n(v1.0.x, v1.1.0, v1.2.0+)"| Agile["Agile Sprint Loop\n(Mini Stages 1-7 per Increment)"]
```

### Cumulative Dependency Matrix

| Stage                          | Depends On (All Must Be Verified) | Core Responsibility                                                                                                                                                                             | Primary Artifacts & Gates                                                                                                                                                                                                                                                                                                                                                                                                                               |
| ------------------------------ | --------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **1. Planning**                | _None (Entry Stage)_              | Define goals, scope, `$0` budget constraints, timeline checkpoints, and technical feasibility.                                                                                                  | [goal.md](../plans/goal.md), [scope.md](../plans/scope.md), [budget-and-constraints.md](../plans/budget-and-constraints.md), [feasibility-analysis.md](../plans/feasibility-analysis.md), [roadmap.md](../plans/roadmap.md), [plan-verification.md](../plans/plan-verification.md).                                                                                                                                                                     |
| **2. Requirements Analysis**   | Stage 1                           | Gather, document, and verify what users and stakeholders need the software to do (`STK`, `FR`, `NFR`, `ARC`, `TEC`).                                                                            | [stakeholder-requirements.md](../requirements/stakeholder-requirements.md), [functional-requirements.md](../requirements/functional-requirements.md), [non-functional-requirements.md](../requirements/non-functional-requirements.md), [architectural-technical-requirements.md](../requirements/architectural-technical-requirements.md), [requirements-verification.md](../requirements/requirements-verification.md).                               |
| **3. Design**                  | Stages 1–2                        | Map out system architecture, ADRs, databases, APIs, integrations, security, observability, UI/UX, and CI/CD/Helm so **every engineering decision is locked before coding begins**.              | [system-architecture.md](../design/system-architecture.md), [data-and-storage.md](../design/data-and-storage.md), [api-and-integrations.md](../design/api-and-integrations.md), [security-privacy-observability.md](../design/security-privacy-observability.md), [ui-and-clients.md](../design/ui-and-clients.md), [infrastructure-ci-testing.md](../design/infrastructure-ci-testing.md), [design-verification.md](../design/design-verification.md). |
| **4. Implementation (Coding)** | Stages 1–3                        | Write production code, database migrations, shared contracts/UI packages, Helm charts, and unit/contract tests across all 7 submodules strictly adhering to verified Design specs (`DES-*`).    | Source trees & commits on `dev` across `-gw`, `-bl`, `-shared`, `-web`, `-desktop`, `-mobile`, `-deploy`, root `docker-compose.yml`, and `docs/adr/`.                                                                                                                                                                                                                                                                                                   |
| **5. Testing**                 | Stages 1–4                        | Execute comprehensive automated and manual verification to find and fix functional defects, performance regressions, accessibility failures, and security vulnerabilities.                      | Green CI pipelines, Playwright E2E, OpenAPI/adapter contract tests, Lighthouse CWV budgets, axe-core WCAG 2.1 AA audits, Gitleaks/Trivy/OWASP ModSecurity checks, `helm lint`/`kubeconform`, backup/restore drill (`< 60s`), and release sign-off checklist.                                                                                                                                                                                            |
| **6. Deployment**              | Stages 1–5                        | Release the verified build via automated CI/CD pipelines, promote `dev` -> `main`, cut SemVer tags, publish pinned `@ffapp/*` package versions & Helm charts, and sync root submodule pointers. | Verified `main` branches across all 7 submodules + root, SemVer git tags (`v1.0.0`, etc.), reproducible Docker/Helm/client build artifacts, and release notes.                                                                                                                                                                                                                                                                                          |
| **7. Maintenance**             | Stages 1–6                        | Monitor SLOs/traces/errors, triage and fix post-launch bugs, execute periodic backup/restore and key-rotation drills, update dependencies, and roll out enhancements.                           | Live Grafana/OTel SLO dashboards, incident/patch PRs, dependency updates (Dependabot/Trivy), and prioritized Agile backlog for subsequent releases.                                                                                                                                                                                                                                                                                                     |

> **Change-Control Rule:** If a requirement gap or architectural constraint is discovered during a later stage (e.g., Stage 4 Implementation or Stage 5 Testing), **never silently diverge in code**. Update the upstream Planning/Requirements/Design artifact first, re-run its verification checklist, and then apply the code change so documentation and implementation remain a single source of truth.

---

## 2. Two-Phase Hybrid SDLC Model (Waterfall -> Agile)

This project intentionally combines **two complementary SDLC models** matched to the lifecycle maturity of the product:

| Dimension                | Phase 1: **Waterfall** (Initial Build -> First Maintenance)                                                                                                                                                                                                                                 | Phase 2: **Agile** (Post-First-Maintenance Evolution)                                                                                                                                                                                          |
| ------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Applies To**           | Initial delivery from project inception through **Checkpoint 2 (`v1.0.0`)** entering **Stage 7 (Maintenance)**.                                                                                                                                                                             | All post-`v1.0.0` work: maintenance patches (`v1.0.x`), Phase-2 extensions (**Stage 7A AI/RAG**, **Stage 7B WebRTC** -> `v1.1.0`; **Stage 8 Native OS & Store Readiness** -> `v1.2.0`), and future features.                                   |
| **Execution Style**      | **Linear and sequential:** Finish and verify 100% of Planning -> Requirements Analysis -> Design before writing application code, followed by structured Implementation, full-system Testing, `v1.0.0` Deployment, and initial Maintenance entry.                                           | **Short, iterative 2-week sprints:** Time-boxed cycles delivering working, tested increments with frequent feedback, backlog reprioritization, sprint reviews, and regular releases.                                                           |
| **Why It Fits Here**     | Requirements (`195` IDs) and cross-repo contracts (`7` submodules sharing `@ffapp/contracts`, OpenAPI, tokens, auth, multi-tenant RLS, Electron IPC, Expo configs, and Helm charts) are locked upfront. Completing full Design first prevents costly ripple-effect rewrites across 8 repos. | Once `v1.0.0` is live in Maintenance, real feedback, defect triage, operational metrics, and shifting priorities (e.g., AI vs. WebRTC vs. native polish) benefit from rapid 2-week feedback loops rather than heavyweight multi-month batches. |
| **Stage 1–7 Discipline** | Executed end-to-end across the full `v1.0.0` product baseline (with forward-compatible design hooks for `v1.1.0`/`v1.2.0`).                                                                                                                                                                 | Preserved at **feature-increment scale**: every sprint backlog item still follows mini Planning -> Requirement delta -> Design delta -> Coding -> Testing -> Deployment -> Maintenance in order.                                               |

---

## 3. Mapping SDLC Stages to the Technical Build Roadmap (`S0`–`S8`)

To keep [roadmap.md](../plans/roadmap.md) and this SDLC workflow 100% aligned without contradiction:

### Phase 1 — Waterfall (`v0.0.1` -> `v1.0.0` First Maintenance)

1. **SDLC Stage 1 (Planning):** Executed upfront across the entire project ([docs/plans/](../plans/README.md), verified `6/6` in [plan-verification.md](../plans/plan-verification.md)).
2. **SDLC Stage 2 (Requirements Analysis):** Executed upfront across all `195` requirements ([docs/requirements/](../requirements/README.md), verified `100%` in [requirements-verification.md](../requirements/requirements-verification.md)).
3. **SDLC Stage 3 (Design):** Executed upfront across all 6 technical domains ([docs/design/](../design/README.md), verified `100%` coverage in [design-verification.md](../design/design-verification.md)), locking every library, database table, API endpoint, security rule, UI route, and Docker/CI spec — including forward-compatible extension points for `v1.1.0` and `v1.2.0` so no breaking schema rewrites occur later.
4. **SDLC Stage 4 (Implementation — Internal Build Increments `S0`–`S6`):**
   - Coding executes strictly against the locked `DES-*` specs in dependency-ordered vertical build increments from [roadmap.md](../plans/roadmap.md):
     - `S0` (Submodule & ADR bootstrap) -> `S1` (Walking Skeleton & `@ffapp/*` packages) -> `S2` (Identity, Sessions & Accounts) -> `S3` (Core Workspace UX & Mid-Point Validation Gate `v0.3.0`) -> `S4` (Security Hardening, Notifications, Compliance, SEO & PWA) -> `S5` (Monetization, Quotas & Optional Ads) -> `S6` (Observability, Resilience & Ops).
   - Every internal increment compiles cleanly, runs unit/contract tests on `dev`, and ships zero placeholder screens (`FR-COMP-009`), preventing late "big-bang" integration failures while staying inside the locked Waterfall design.
5. **SDLC Stage 5 (Testing — Full `v1.0.0` Release Candidate Verification):**
   - Comprehensive automated & manual QA across all 7 submodules: full Playwright E2E suite, cross-tenant security isolation suite, OWASP ModSecurity WAF/CSP/Electron-sandbox verification, `helm lint`/`kubeconform -strict`, Lighthouse CWV budgets, axe-core WCAG 2.1 AA audits, backup/restore drill (`< 60s`), break-glass key-rotation drill, and manual cross-platform exploratory smoke checks.
6. **SDLC Stage 6 (Deployment — `v1.0.0` Production-Baseline Release):**
   - Automated CI/CD promotion (`dev` -> `main`) across `-shared` -> `-bl` -> `-gw` -> `-web`/`-desktop`/`-mobile` -> `-deploy` -> root orchestrator, cutting signed SemVer `v1.0.0` tags and verified reproducible Docker/Helm/client build artifacts.
7. **SDLC Stage 7 (Maintenance — First Maintenance Milestone):**
   - Activate Grafana/Prometheus/Tempo/Loki SLO monitoring (`--profile observability`), triage and patch any post-release defects, verify automated retention purge & backup schedules, and complete the initial operational handoff. **Completing this initial Maintenance entry triggers the transition to Phase 2 (Agile).**

### Phase 2 — Agile (2-Week Sprints Post-`v1.0.0`)

Once `v1.0.0` is stabilized in Maintenance, work shifts to **2-week Agile sprints**:

- **Sprint Cadence (10 Working Days):**
  - **Day 1 (Sprint Planning & Mini Stages 1–3):** Pull highest-priority maintenance fixes or Phase-2 epics (`S7A` AI/RAG, `S7B` WebRTC, `S8` Native OS/Store polish) from the backlog; verify/refine any requirement (`FR`/`NFR`/`ARC`/`TEC`) or design (`DES-*`) deltas before coding.
  - **Days 2–8 (Mini Stage 4 — Implementation):** Deliver small, PR-reviewed vertical slices on `feat/*` -> `dev` with unit/contract tests.
  - **Day 9 (Mini Stage 5 — Testing):** Execute full CI regression, E2E, security, and manual acceptance verification on the sprint increment.
  - **Day 10 (Mini Stages 6–7 — Deployment, Review & Retrospective):** Promote verified increment (`dev` -> `main`), tag patch/minor SemVer release (`v1.0.x`, `v1.1.0`, `v1.2.0`), verify telemetry/health in Maintenance, and capture retrospective improvements for the next sprint.

---

## 4. Detailed Stage Entry & Exit Gates

| SDLC Stage                   | Mandatory Entry Criteria      | Mandatory Exit Criteria (Definition of Done)                                                                                                                                                                 |
| ---------------------------- | ----------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **1. Planning**              | Project charter initiated.    | Goal, scope, `$0` budget map, 144-capability feasibility, roadmap, and all Stage 0 decisions locked (`plan-verification.md` `6/6` Pass).                                                                     |
| **2. Requirements Analysis** | Stage 1 Exit Gate passed.     | All stakeholder, functional, non-functional, architectural, and technical requirements documented with `0` conflicts, `0` vague terms, and `100%` traceability (`requirements-verification.md` `100%` Pass). |
| **3. Design**                | Stages 1–2 Exit Gates passed. | All architecture, data, API, security, UI, and infra/CI/Helm specs complete with `100%` coverage of all `177` implementation IDs and `0` undecided technical choices (`design-verification.md` `100%` Pass). |
| **4. Implementation**        | Stages 1–3 Exit Gates passed. | All target-checkpoint features coded across `-gw`, `-bl`, `-shared`, `-web`, `-desktop`, `-mobile`, `-deploy`; lint, format, typecheck, boundary rules, and unit/contract tests green on `dev`.              |
| **5. Testing**               | Stages 1–4 Exit Gates passed. | `0` open `Critical`/`High` bugs or security findings; E2E, a11y, CWV, cross-tenant, `kubeconform -strict`, and operational drills pass on clean-boot stack; manual QA checklist signed off.                  |
| **6. Deployment**            | Stages 1–5 Exit Gates passed. | All CI release workflows green; `dev` promoted cleanly to `main` across all 7 submodules + root; SemVer tags and changelogs published.                                                                       |
| **7. Maintenance**           | Stages 1–6 Exit Gates passed. | Monitoring/alerting active, post-release smoke checks green, defect triage & patch cadence established, and Phase-2 Agile backlog prioritized.                                                               |
