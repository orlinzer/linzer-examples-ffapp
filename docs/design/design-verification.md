# Design Verification & Stage 3 Exit Gate — Linzer Examples Full Featured Application

This document records the **Design Verification** audit for **Linzer Examples Full Featured Application** (**Linzer Hub**), verifying the entire [`docs/design/`](./README.md) suite (`70` concrete design specifications across 6 architectural domains) against [`docs/requirements/`](../requirements/README.md) (`195` requirements), [`docs/plans/`](../plans/README.md), and [`docs/workflow/sdlc.md`](../workflow/sdlc.md).

---

## 1. Verification Summary Scorecard

| Design Audit Dimension                          | Status            | Verified Result                                                                                                                                                                                                                                                                                                                                                                 |
| ----------------------------------------------- | ----------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Implementation Requirements Coverage**        | `Pass (100%)`     | `177 / 177` implementation requirements (`97 FR`, `37 NFR`, `18 ARC`, `25 TEC`) explicitly mapped to verified `DES-*` specifications (`0` uncovered, `0` unknown IDs).                                                                                                                                                                                                          |
| **Stakeholder Need Coverage (Transitive)**      | `Pass (100%)`     | `18 / 18` stakeholder requirements (`STK-001`–`STK-018`) covered end-to-end through their child implementation & design specs (`0` orphaned).                                                                                                                                                                                                                                   |
| **Design Spec Integrity & Bidirectional Trace** | `Pass (100%)`     | `70 / 70` unique `DES-*` IDs (`13 ARC`, `10 DAT`, `12 API`, `12 SEC`, `12 UI`, `11 INF`), `0` duplicate IDs, and `70 / 70` trace upward to requirements.                                                                                                                                                                                                                        |
| **Implementation-Ready Decision Completeness**  | `Pass (100%)`     | `0` undecided placeholders or deferred technology choices across all 6 design documents — every runtime, library, table, endpoint, security header, route, container image, port, Helm chart, and CI gate is locked.                                                                                                                                                            |
| **Cross-Suite & SDLC Consistency**              | `Pass (100%)`     | Verified consistent with locked `ADR-001`–`ADR-008`, `-gw` + `-bl` NestJS (`@nestjs/platform-fastify`) split & Hexagonal purity, Layer 0 `@ffapp/contracts` + 3-layer client packages, `Nginx + ModSecurity` edge WAF, `-deploy` Helm/K8s orchestration, standalone `127.0.0.1` ports, `<= 2 GB` base RSS (`1,952 MiB` limits), `$0` budget, and Waterfall -> Agile SDLC gates. |
| **SDLC Stage 3 Exit Gate (Ready to Code)**      | `Pass — Approved` | All cumulative Stages 1–3 gates (`plan-verification.md`, `requirements-verification.md`, `design-verification.md`) passed at `100%` — cleared to enter **SDLC Stage 4 (Implementation)**.                                                                                                                                                                                       |

---

## 2. Implementation-Readiness Audit (Zero Undecided Choices)

Verified that every category needed to start coding immediately in Stage 4 is concretely resolved:

| Engineering Area             | Locked Concrete Decisions Verified                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                              | Authoritative Design Spec                                                                      |
| ---------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------- |
| **Architecture & Libraries** | `ADR-001`–`ADR-008`, 8 exact repo directory trees (root + 7 submodules: `-gw`, `-bl`, `-shared`, `-web`, `-desktop`, `-mobile`, `-deploy`), complete library registry (Node 24, TS 5.8, NestJS 11 + Fastify 5, `undici`, Drizzle/`pg`, `nestjs-zod`, `@nestjs/swagger`, `nestjs-pino`, `BullMQ`, `Nginx 1.27` + `ModSecurity`, `Helm 3` + `kubeconform`, `Next.js 15`, `Tailwind v4`, `Radix`, `Electron 35`, `Expo 52`, `TanStack Query v5`, `Zustand v5`, `i18next`, `Style Dictionary v4`, `Playwright`, `Vitest`), all 11 Hexagonal port interfaces, and `-gw` / `-bl` internal separation. | [system-architecture.md](./system-architecture.md) (`DES-ARC-001`–`013`)                       |
| **Data & Storage**           | Complete PostgreSQL 17 DDL & ERD owned solely by `-bl` (`UUIDv7`, UTC `timestamptz`, `pgvector` HNSW `VECTOR(768)`, `PostGIS` GiST, `tsvector` GIN, monthly partitioned hash-chained `audit_logs`), RLS policies, `ffapp_app`/`ffapp_retention` roles, AES-256-GCM encryption, `-gw`/`-bl` Redis/BullMQ keyspace, MinIO 3-bucket quarantine flow, and client Dexie/`better-sqlite3`/`expo-sqlite` schemas.                                                                                                                                                                                      | [data-and-storage.md](./data-and-storage.md) (`DES-DAT-001`–`010`)                             |
| **APIs & Protocols**         | Complete `/api/v1/*` `-gw` endpoint catalog + `/internal/v1/*` `-bl` contract, RFC 9457 error code taxonomy, cursor pagination, `ETag`/`If-Match` & `Idempotency-Key`, authenticated WS/SSE (`pubsub:tenant`), 9-state billing entitlement machine, presigned media quarantine sequence, AI RRF + HITL tool firewall, WebRTC signaling/`coturn` HMAC, and `opossum` outbound circuit breakers.                                                                                                                                                                                                  | [api-and-integrations.md](./api-and-integrations.md) (`DES-API-001`–`012`)                     |
| **Security, Privacy & Ops**  | Argon2id (`19 MiB, t=2, p=1`), EdDSA JWT (`15m`) + rotating refresh families (`30d`), `-gw -> -bl` `X-Internal-Service-Token` & network isolation trust boundary, CSRF/CORS, exact per-route CSP + `Nginx` ModSecurity OWASP CRS WAF, Electron `BrowserWindow` hardening + 7-channel preload IPC allowlist, Expo Config Plugins (ATS/NSC/R8/`FLAG_SECURE`/`PrivacyInfo`), default-off `ConsentStore`, `nestjs-pino`/`rrweb` PII scrubbing, OTel/Grafana SLOs, and `< 60s` backup/restore + JWKS rotation scripts.                                                                               | [security-privacy-observability.md](./security-privacy-observability.md) (`DES-SEC-001`–`012`) |
| **UI & Client Apps**         | Layer 0 `@ffapp/contracts` + `@ffapp/tokens` semantic light/dark hierarchy + zero-flash pre-paint script, Next.js App Router `(public)`/`(auth)`/`(app)`/`(admin)` route map, `@ffapp/ui-web` component inventory, Electron shell UX, Expo Router & thin RN primitive set, WCAG 2.1 AA, and `en`/`he` (RTL) + `Intl` regional formatting.                                                                                                                                                                                                                                                       | [ui-and-clients.md](./ui-and-clients.md) (`DES-UI-001`–`012`)                                  |
| **Infra, CI/CD & Testing**   | Pinned `docker-compose.yml` (`base` `1,952 MiB` total caps + 4 opt-in profiles, standalone `127.0.0.1` ports), Nginx TLS/WAF config, 6-persona `-bl` seed CLI + `/dev/simulators`, `TEC-024` 5-package distribution, `-deploy` Helm 3 umbrella chart + `NetworkPolicy` (`TEC-025`), 8-repo GitHub Actions CI matrix, and deterministic CI AI/security mocks.                                                                                                                                                                                                                                    | [infrastructure-ci-testing.md](./infrastructure-ci-testing.md) (`DES-INF-001`–`011`)           |

---

## 3. Stakeholder Coverage Rollup (`STK-001` – `STK-018`)

| Stakeholder ID | Child Impl Reqs Covered | Covering Design Specs (`DES-*`)                                                                          | Status |
| -------------- | ----------------------- | -------------------------------------------------------------------------------------------------------- | ------ |
| `STK-001`      | `14 / 14` (`100%`)      | `15` specs (`DES-API-002`, `DES-API-003`, `DES-API-005`, `DES-ARC-002`, `DES-ARC-003`, `DES-ARC-004`...) | `Pass` |
| `STK-002`      | `9 / 9` (`100%`)        | `13` specs (`DES-API-002`, `DES-API-011`, `DES-ARC-003`, `DES-ARC-006`, `DES-ARC-009`, `DES-ARC-010`...) | `Pass` |
| `STK-003`      | `7 / 7` (`100%`)        | `8` specs (`DES-API-002`, `DES-ARC-007`, `DES-DAT-002`, `DES-DAT-004`, `DES-DAT-007`, `DES-DAT-010`...)  | `Pass` |
| `STK-004`      | `9 / 9` (`100%`)        | `9` specs (`DES-API-006`, `DES-API-008`, `DES-ARC-011`, `DES-DAT-004`, `DES-INF-010`, `DES-SEC-006`...)  | `Pass` |
| `STK-005`      | `18 / 18` (`100%`)      | `18` specs (`DES-API-006`, `DES-API-008`, `DES-API-009`, `DES-API-011`, `DES-API-012`, `DES-ARC-002`...) | `Pass` |
| `STK-006`      | `7 / 7` (`100%`)        | `11` specs (`DES-API-008`, `DES-API-011`, `DES-API-012`, `DES-ARC-008`, `DES-ARC-011`, `DES-DAT-006`...) | `Pass` |
| `STK-007`      | `30 / 30` (`100%`)      | `40` specs (`DES-API-002`, `DES-API-003`, `DES-API-005`, `DES-API-006`, `DES-API-009`, `DES-API-011`...) | `Pass` |
| `STK-008`      | `10 / 10` (`100%`)      | `18` specs (`DES-API-001`, `DES-API-004`, `DES-API-007`, `DES-API-008`, `DES-ARC-003`, `DES-ARC-004`...) | `Pass` |
| `STK-009`      | `39 / 39` (`100%`)      | `31` specs (`DES-API-001`, `DES-API-003`, `DES-API-004`, `DES-API-005`, `DES-ARC-002`, `DES-ARC-004`...) | `Pass` |
| `STK-010`      | `8 / 8` (`100%`)        | `7` specs (`DES-API-010`, `DES-ARC-011`, `DES-DAT-006`, `DES-SEC-006`, `DES-SEC-012`, `DES-UI-009`...)   | `Pass` |
| `STK-011`      | `11 / 11` (`100%`)      | `10` specs (`DES-API-009`, `DES-ARC-002`, `DES-ARC-004`, `DES-DAT-001`, `DES-DAT-006`, `DES-INF-007`...) | `Pass` |
| `STK-012`      | `7 / 7` (`100%`)        | `12` specs (`DES-API-003`, `DES-API-007`, `DES-API-008`, `DES-ARC-006`, `DES-ARC-007`, `DES-DAT-001`...) | `Pass` |
| `STK-013`      | `5 / 5` (`100%`)        | `5` specs (`DES-API-011`, `DES-ARC-009`, `DES-INF-010`, `DES-SEC-002`, `DES-UI-002`)                     | `Pass` |
| `STK-014`      | `6 / 6` (`100%`)        | `7` specs (`DES-ARC-005`, `DES-INF-005`, `DES-INF-006`, `DES-INF-011`, `DES-SEC-012`, `DES-UI-001`...)   | `Pass` |
| `STK-015`      | `6 / 6` (`100%`)        | `5` specs (`DES-API-008`, `DES-DAT-004`, `DES-UI-002`, `DES-UI-008`, `DES-UI-011`)                       | `Pass` |
| `STK-016`      | `8 / 8` (`100%`)        | `11` specs (`DES-API-006`, `DES-API-008`, `DES-API-009`, `DES-ARC-008`, `DES-DAT-004`, `DES-DAT-006`...) | `Pass` |
| `STK-017`      | `26 / 26` (`100%`)      | `39` specs (`DES-API-001`, `DES-API-007`, `DES-API-008`, `DES-API-011`, `DES-API-012`, `DES-ARC-002`...) | `Pass` |
| `STK-018`      | `6 / 6` (`100%`)        | `10` specs (`DES-ARC-001`, `DES-ARC-005`, `DES-ARC-010`, `DES-ARC-011`, `DES-ARC-012`, `DES-ARC-013`...) | `Pass` |

---

## 4. Complete Bidirectional Requirements-to-Design Traceability Matrix (`177 / 177`)

Every implementation requirement in [`docs/requirements/`](../requirements/README.md) is mapped below to its parent stakeholder need(s) and covering design specification(s):

| Requirement ID | Parent Stakeholder(s)           | Covering Design Specification(s)                                                         | Status    |
| -------------- | ------------------------------- | ---------------------------------------------------------------------------------------- | --------- |
| `ARC-001`      | `STK-018`                       | `DES-ARC-001`, `DES-ARC-012`, `DES-INF-004`, `DES-INF-011`                               | `Covered` |
| `ARC-002`      | `STK-005`, `STK-017`            | `DES-API-012`, `DES-ARC-002`, `DES-ARC-003`, `DES-ARC-004`, `DES-ARC-012`, `DES-ARC-013` | `Covered` |
| `ARC-003`      | `STK-008`                       | `DES-API-001`, `DES-ARC-005`, `DES-ARC-013`                                              | `Covered` |
| `ARC-004`      | `STK-009`, `STK-014`            | `DES-ARC-005`, `DES-UI-001`                                                              | `Covered` |
| `ARC-005`      | `STK-001`, `STK-002`, `STK-007` | `DES-API-002`, `DES-ARC-003`, `DES-ARC-006`, `DES-ARC-013`                               | `Covered` |
| `ARC-006`      | `STK-012`                       | `DES-API-008`, `DES-ARC-006`, `DES-DAT-001`, `DES-DAT-003`, `DES-DAT-004`, `DES-DAT-007` | `Covered` |
| `ARC-007`      | `STK-005`                       | `DES-API-006`, `DES-DAT-005`                                                             | `Covered` |
| `ARC-008`      | `STK-004`, `STK-005`, `STK-016` | `DES-API-006`, `DES-API-008`, `DES-DAT-004`                                              | `Covered` |
| `ARC-009`      | `STK-008`, `STK-012`, `STK-017` | `DES-API-007`, `DES-API-008`, `DES-ARC-007`, `DES-DAT-005`, `DES-DAT-008`                | `Covered` |
| `ARC-010`      | `STK-007`, `STK-009`            | `DES-API-005`, `DES-DAT-009`                                                             | `Covered` |
| `ARC-011`      | `STK-009`                       | `DES-API-004`, `DES-DAT-008`, `DES-DAT-010`                                              | `Covered` |
| `ARC-012`      | `STK-010`                       | `DES-API-010`, `DES-DAT-006`                                                             | `Covered` |
| `ARC-013`      | `STK-011`                       | `DES-API-009`, `DES-DAT-006`, `DES-INF-007`                                              | `Covered` |
| `ARC-014`      | `STK-013`                       | `DES-API-011`, `DES-ARC-009`, `DES-UI-002`                                               | `Covered` |
| `ARC-015`      | `STK-017`                       | `DES-ARC-012`, `DES-DAT-001`, `DES-INF-001`                                              | `Covered` |
| `ARC-016`      | `STK-006`, `STK-016`, `STK-017` | `DES-API-008`, `DES-ARC-008`, `DES-DAT-006`                                              | `Covered` |
| `ARC-017`      | `STK-009`, `STK-018`            | `DES-ARC-005`, `DES-ARC-010`, `DES-ARC-011`, `DES-ARC-012`, `DES-INF-004`, `DES-UI-010`  | `Covered` |
| `ARC-018`      | `STK-007`, `STK-008`, `STK-018` | `DES-ARC-012`, `DES-ARC-013`, `DES-INF-004`, `DES-INF-011`                               | `Covered` |
| `FR-ACCT-001`  | `STK-002`                       | `DES-API-002`, `DES-DAT-002`                                                             | `Covered` |
| `FR-ACCT-002`  | `STK-002`                       | `DES-API-002`, `DES-DAT-002`, `DES-DAT-010`                                              | `Covered` |
| `FR-ACCT-003`  | `STK-003`                       | `DES-API-002`, `DES-DAT-002`                                                             | `Covered` |
| `FR-ACCT-004`  | `STK-003`                       | `DES-API-002`, `DES-DAT-002`, `DES-DAT-010`, `DES-UI-002`                                | `Covered` |
| `FR-ACCT-005`  | `STK-003`                       | `DES-API-002`, `DES-ARC-007`                                                             | `Covered` |
| `FR-ACCT-006`  | `STK-003`                       | `DES-API-002`, `DES-DAT-002`                                                             | `Covered` |
| `FR-ACCT-007`  | `STK-003`                       | `DES-API-002`, `DES-DAT-002`                                                             | `Covered` |
| `FR-ACCT-008`  | `STK-003`                       | `DES-API-002`, `DES-ARC-007`                                                             | `Covered` |
| `FR-ACCT-009`  | `STK-002`                       | `DES-API-002`, `DES-UI-001`                                                              | `Covered` |
| `FR-AI-001`    | `STK-011`                       | `DES-API-009`, `DES-DAT-006`, `DES-UI-009`                                               | `Covered` |
| `FR-AI-002`    | `STK-011`                       | `DES-API-009`, `DES-DAT-006`                                                             | `Covered` |
| `FR-AI-003`    | `STK-011`                       | `DES-API-009`, `DES-UI-009`                                                              | `Covered` |
| `FR-AI-004`    | `STK-011`                       | `DES-API-009`, `DES-ARC-004`, `DES-DAT-006`, `DES-UI-009`                                | `Covered` |
| `FR-AI-005`    | `STK-011`                       | `DES-API-009`, `DES-DAT-006`, `DES-UI-009`                                               | `Covered` |
| `FR-AI-006`    | `STK-005`, `STK-011`            | `DES-API-009`, `DES-DAT-006`                                                             | `Covered` |
| `FR-AUTH-001`  | `STK-001`                       | `DES-API-002`, `DES-DAT-002`, `DES-SEC-001`                                              | `Covered` |
| `FR-AUTH-002`  | `STK-001`                       | `DES-API-002`, `DES-ARC-004`, `DES-DAT-002`                                              | `Covered` |
| `FR-AUTH-003`  | `STK-001`, `STK-012`            | `DES-ARC-006`                                                                            | `Covered` |
| `FR-AUTH-004`  | `STK-001`                       | `DES-API-002`, `DES-DAT-002`                                                             | `Covered` |
| `FR-AUTH-005`  | `STK-001`                       | `DES-UI-011`                                                                             | `Covered` |
| `FR-AUTH-006`  | `STK-001`, `STK-007`            | `DES-API-002`, `DES-ARC-004`, `DES-DAT-002`, `DES-SEC-001`                               | `Covered` |
| `FR-AUTH-007`  | `STK-001`                       | `DES-API-002`, `DES-DAT-002`                                                             | `Covered` |
| `FR-AUTH-008`  | `STK-001`                       | `DES-UI-011`                                                                             | `Covered` |
| `FR-AUTH-009`  | `STK-001`                       | `DES-API-002`, `DES-UI-010`                                                              | `Covered` |
| `FR-AUTH-010`  | `STK-001`                       | `DES-API-002`, `DES-ARC-004`                                                             | `Covered` |
| `FR-BILL-001`  | `STK-005`                       | `DES-API-006`, `DES-ARC-004`, `DES-DAT-005`, `DES-UI-008`                                | `Covered` |
| `FR-BILL-002`  | `STK-005`                       | `DES-API-006`, `DES-DAT-005`, `DES-UI-008`                                               | `Covered` |
| `FR-BILL-003`  | `STK-005`                       | `DES-API-006`, `DES-DAT-005`, `DES-UI-008`                                               | `Covered` |
| `FR-BILL-004`  | `STK-005`                       | `DES-API-006`, `DES-DAT-005`, `DES-UI-008`                                               | `Covered` |
| `FR-BILL-005`  | `STK-005`                       | `DES-API-006`, `DES-DAT-005`, `DES-UI-008`                                               | `Covered` |
| `FR-BILL-006`  | `STK-005`                       | `DES-API-006`, `DES-DAT-005`, `DES-UI-008`                                               | `Covered` |
| `FR-BILL-007`  | `STK-005`                       | `DES-API-006`, `DES-DAT-005`, `DES-UI-008`                                               | `Covered` |
| `FR-BILL-008`  | `STK-005`                       | `DES-API-006`, `DES-ARC-007`                                                             | `Covered` |
| `FR-BILL-009`  | `STK-005`                       | `DES-API-006`, `DES-DAT-005`, `DES-UI-008`                                               | `Covered` |
| `FR-BILL-010`  | `STK-005`                       | `DES-API-006`, `DES-DAT-005`, `DES-UI-008`                                               | `Covered` |
| `FR-BILL-011`  | `STK-005`                       | `DES-API-006`, `DES-ARC-004`, `DES-UI-008`                                               | `Covered` |
| `FR-BILL-012`  | `STK-005`                       | `DES-API-006`, `DES-DAT-005`, `DES-UI-008`                                               | `Covered` |
| `FR-COMP-001`  | `STK-004`                       | `DES-API-008`, `DES-DAT-004`, `DES-UI-007`                                               | `Covered` |
| `FR-COMP-002`  | `STK-004`                       | `DES-SEC-006`, `DES-UI-007`                                                              | `Covered` |
| `FR-COMP-003`  | `STK-004`                       | `DES-API-008`, `DES-DAT-004`, `DES-UI-002`                                               | `Covered` |
| `FR-COMP-004`  | `STK-004`                       | `DES-API-008`, `DES-DAT-004`, `DES-UI-007`                                               | `Covered` |
| `FR-COMP-005`  | `STK-004`                       | `DES-API-008`, `DES-DAT-004`, `DES-UI-007`                                               | `Covered` |
| `FR-COMP-006`  | `STK-004`                       | `DES-API-008`, `DES-UI-002`                                                              | `Covered` |
| `FR-COMP-007`  | `STK-006`                       | `DES-UI-007`                                                                             | `Covered` |
| `FR-COMP-008`  | `STK-006`                       | `DES-API-008`, `DES-API-011`                                                             | `Covered` |
| `FR-COMP-009`  | `STK-006`                       | `DES-ARC-008`, `DES-UI-008`                                                              | `Covered` |
| `FR-NOTF-001`  | `STK-008`                       | `DES-API-007`, `DES-ARC-004`, `DES-DAT-006`                                              | `Covered` |
| `FR-NOTF-002`  | `STK-008`                       | `DES-API-004`, `DES-API-007`, `DES-DAT-006`, `DES-UI-012`                                | `Covered` |
| `FR-NOTF-003`  | `STK-008`                       | `DES-API-007`, `DES-ARC-007`, `DES-DAT-006`, `DES-UI-012`                                | `Covered` |
| `FR-NOTF-004`  | `STK-008`                       | `DES-API-007`, `DES-ARC-004`                                                             | `Covered` |
| `FR-RTC-001`   | `STK-010`                       | `DES-API-010`, `DES-UI-009`                                                              | `Covered` |
| `FR-RTC-002`   | `STK-010`                       | `DES-API-010`, `DES-UI-009`                                                              | `Covered` |
| `FR-RTC-003`   | `STK-010`                       | `DES-API-010`                                                                            | `Covered` |
| `FR-RTC-004`   | `STK-010`                       | `DES-API-010`, `DES-UI-011`                                                              | `Covered` |
| `FR-RTC-005`   | `STK-010`                       | `DES-API-010`, `DES-DAT-006`, `DES-UI-009`                                               | `Covered` |
| `FR-SUP-001`   | `STK-015`                       | `DES-API-008`, `DES-DAT-004`, `DES-UI-008`                                               | `Covered` |
| `FR-SUP-002`   | `STK-015`                       | `DES-API-008`, `DES-DAT-004`, `DES-UI-008`                                               | `Covered` |
| `FR-SUP-003`   | `STK-015`                       | `DES-API-008`, `DES-UI-002`                                                              | `Covered` |
| `FR-SUP-004`   | `STK-015`                       | `DES-API-008`, `DES-DAT-004`, `DES-UI-002`                                               | `Covered` |
| `FR-SUP-005`   | `STK-017`                       | `DES-API-001`, `DES-ARC-008`, `DES-UI-008`                                               | `Covered` |
| `FR-SUP-006`   | `STK-017`                       | `DES-API-008`, `DES-ARC-008`, `DES-UI-008`                                               | `Covered` |
| `FR-SUP-007`   | `STK-015`                       | `DES-UI-011`                                                                             | `Covered` |
| `FR-SUP-008`   | `STK-013`, `STK-017`            | `DES-ARC-009`, `DES-UI-002`                                                              | `Covered` |
| `FR-SUP-009`   | `STK-017`                       | `DES-ARC-010`, `DES-UI-010`                                                              | `Covered` |
| `FR-TEN-001`   | `STK-012`                       | `DES-API-003`, `DES-ARC-006`, `DES-DAT-003`                                              | `Covered` |
| `FR-TEN-002`   | `STK-012`                       | `DES-API-008`, `DES-DAT-004`                                                             | `Covered` |
| `FR-TEN-003`   | `STK-012`, `STK-015`            | `DES-API-008`, `DES-DAT-004`, `DES-UI-008`                                               | `Covered` |
| `FR-TEN-004`   | `STK-012`                       | `DES-API-008`, `DES-ARC-007`, `DES-DAT-005`                                              | `Covered` |
| `FR-UX-001`    | `STK-009`                       | `DES-UI-003`                                                                             | `Covered` |
| `FR-UX-002`    | `STK-009`                       | `DES-UI-003`                                                                             | `Covered` |
| `FR-UX-003`    | `STK-009`                       | `DES-API-003`, `DES-API-005`, `DES-DAT-009`, `DES-UI-005`                                | `Covered` |
| `FR-UX-004`    | `STK-007`, `STK-009`            | `DES-API-005`, `DES-ARC-004`, `DES-DAT-009`                                              | `Covered` |
| `FR-UX-005`    | `STK-009`                       | `DES-API-001`, `DES-API-003`, `DES-DAT-003`, `DES-DAT-010`, `DES-UI-004`                 | `Covered` |
| `FR-UX-006`    | `STK-009`                       | `DES-API-003`, `DES-DAT-003`, `DES-UI-004`                                               | `Covered` |
| `FR-UX-007`    | `STK-009`                       | `DES-API-004`, `DES-UI-004`                                                              | `Covered` |
| `FR-UX-008`    | `STK-009`                       | `DES-UI-001`                                                                             | `Covered` |
| `FR-UX-009`    | `STK-009`                       | `DES-UI-011`                                                                             | `Covered` |
| `FR-UX-010`    | `STK-009`                       | `DES-API-003`, `DES-API-004`, `DES-ARC-007`                                              | `Covered` |
| `FR-UX-011`    | `STK-009`                       | `DES-API-003`, `DES-DAT-003`, `DES-UI-004`                                               | `Covered` |
| `FR-UX-012`    | `STK-009`                       | `DES-API-003`                                                                            | `Covered` |
| `FR-UX-013`    | `STK-009`                       | `DES-API-003`, `DES-DAT-003`, `DES-UI-011`                                               | `Covered` |
| `FR-UX-014`    | `STK-009`                       | `DES-API-003`, `DES-DAT-003`, `DES-UI-011`                                               | `Covered` |
| `FR-UX-015`    | `STK-009`                       | `DES-UI-011`                                                                             | `Covered` |
| `FR-UX-016`    | `STK-009`                       | `DES-UI-006`                                                                             | `Covered` |
| `FR-UX-017`    | `STK-007`, `STK-009`            | `DES-API-003`, `DES-DAT-003`, `DES-SEC-003`, `DES-UI-004`                                | `Covered` |
| `FR-UX-018`    | `STK-009`                       | `DES-UI-011`                                                                             | `Covered` |
| `FR-UX-019`    | `STK-009`                       | `DES-API-003`, `DES-ARC-006`, `DES-DAT-003`, `DES-UI-004`                                | `Covered` |
| `FR-UX-020`    | `STK-009`                       | `DES-API-001`, `DES-API-003`, `DES-DAT-003`, `DES-UI-004`                                | `Covered` |
| `FR-UX-021`    | `STK-009`                       | `DES-DAT-010`, `DES-UI-005`                                                              | `Covered` |
| `FR-UX-022`    | `STK-009`                       | `DES-DAT-009`, `DES-UI-011`                                                              | `Covered` |
| `FR-UX-023`    | `STK-009`                       | `DES-API-003`, `DES-ARC-010`, `DES-UI-005`, `DES-UI-010`                                 | `Covered` |
| `FR-UX-024`    | `STK-009`                       | `DES-API-003`, `DES-API-004`, `DES-DAT-003`, `DES-UI-004`                                | `Covered` |
| `FR-UX-025`    | `STK-009`                       | `DES-UI-011`                                                                             | `Covered` |
| `FR-UX-026`    | `STK-009`                       | `DES-API-003`, `DES-DAT-009`, `DES-UI-011`                                               | `Covered` |
| `FR-UX-027`    | `STK-014`                       | `DES-UI-006`                                                                             | `Covered` |
| `FR-UX-028`    | `STK-009`                       | `DES-DAT-010`, `DES-UI-011`                                                              | `Covered` |
| `FR-UX-029`    | `STK-009`                       | `DES-UI-003`                                                                             | `Covered` |
| `NFR-A11Y-001` | `STK-014`                       | `DES-INF-006`, `DES-UI-006`                                                              | `Covered` |
| `NFR-I18N-001` | `STK-014`                       | `DES-INF-006`, `DES-UI-006`                                                              | `Covered` |
| `NFR-OBS-001`  | `STK-016`                       | `DES-INF-009`, `DES-SEC-010`                                                             | `Covered` |
| `NFR-OBS-002`  | `STK-016`                       | `DES-INF-009`, `DES-SEC-010`                                                             | `Covered` |
| `NFR-OBS-003`  | `STK-016`                       | `DES-ARC-008`, `DES-DAT-006`, `DES-SEC-011`                                              | `Covered` |
| `NFR-OBS-004`  | `STK-011`, `STK-016`            | `DES-API-009`, `DES-INF-007`, `DES-SEC-011`                                              | `Covered` |
| `NFR-PERF-001` | `STK-009`, `STK-014`            | `DES-INF-006`, `DES-SEC-012`                                                             | `Covered` |
| `NFR-PERF-002` | `STK-017`                       | `DES-INF-001`, `DES-SEC-012`                                                             | `Covered` |
| `NFR-PERF-003` | `STK-017`                       | `DES-DAT-001`, `DES-DAT-008`, `DES-INF-002`, `DES-SEC-004`, `DES-SEC-012`                | `Covered` |
| `NFR-PERF-004` | `STK-010`                       | `DES-API-010`, `DES-SEC-012`                                                             | `Covered` |
| `NFR-PRV-001`  | `STK-004`                       | `DES-DAT-004`, `DES-SEC-009`                                                             | `Covered` |
| `NFR-PRV-002`  | `STK-011`                       | `DES-API-009`, `DES-SEC-009`                                                             | `Covered` |
| `NFR-PRV-003`  | `STK-016`                       | `DES-SEC-009`                                                                            | `Covered` |
| `NFR-PRV-004`  | `STK-003`, `STK-017`            | `DES-DAT-004`, `DES-DAT-007`, `DES-SEC-009`                                              | `Covered` |
| `NFR-PRV-005`  | `STK-009`                       | `DES-API-005`, `DES-DAT-009`, `DES-SEC-009`                                              | `Covered` |
| `NFR-REL-001`  | `STK-017`                       | `DES-ARC-007`, `DES-DAT-008`, `DES-SEC-012`                                              | `Covered` |
| `NFR-REL-002`  | `STK-017`                       | `DES-API-012`                                                                            | `Covered` |
| `NFR-REL-003`  | `STK-017`                       | `DES-INF-008`, `DES-SEC-012`                                                             | `Covered` |
| `NFR-REL-004`  | `STK-008`                       | `DES-API-001`, `DES-DAT-001`                                                             | `Covered` |
| `NFR-REL-005`  | `STK-007`, `STK-017`            | `DES-INF-002`, `DES-SEC-004`                                                             | `Covered` |
| `NFR-SEC-001`  | `STK-001`, `STK-007`            | `DES-DAT-002`, `DES-SEC-001`                                                             | `Covered` |
| `NFR-SEC-002`  | `STK-002`, `STK-007`            | `DES-DAT-002`, `DES-DAT-010`, `DES-SEC-002`                                              | `Covered` |
| `NFR-SEC-003`  | `STK-002`, `STK-007`            | `DES-SEC-002`                                                                            | `Covered` |
| `NFR-SEC-004`  | `STK-002`                       | `DES-API-011`, `DES-DAT-002`, `DES-INF-008`, `DES-SEC-002`                               | `Covered` |
| `NFR-SEC-005`  | `STK-007`                       | `DES-SEC-003`                                                                            | `Covered` |
| `NFR-SEC-006`  | `STK-007`                       | `DES-INF-002`, `DES-SEC-004`                                                             | `Covered` |
| `NFR-SEC-007`  | `STK-007`                       | `DES-DAT-008`, `DES-SEC-001`, `DES-SEC-003`                                              | `Covered` |
| `NFR-SEC-008`  | `STK-007`                       | `DES-SEC-006`                                                                            | `Covered` |
| `NFR-SEC-009`  | `STK-007`                       | `DES-INF-005`, `DES-SEC-008`                                                             | `Covered` |
| `NFR-SEC-010`  | `STK-007`                       | `DES-INF-005`, `DES-SEC-008`                                                             | `Covered` |
| `NFR-SEC-011`  | `STK-007`                       | `DES-SEC-006`                                                                            | `Covered` |
| `NFR-SEC-012`  | `STK-007`                       | `DES-DAT-004`, `DES-DAT-007`, `DES-INF-008`, `DES-SEC-008`                               | `Covered` |
| `NFR-SEC-013`  | `STK-007`                       | `DES-API-006`, `DES-DAT-005`                                                             | `Covered` |
| `NFR-SEC-014`  | `STK-007`                       | `DES-SEC-006`                                                                            | `Covered` |
| `NFR-SEC-015`  | `STK-007`, `STK-011`            | `DES-API-009`, `DES-INF-007`, `DES-SEC-007`                                              | `Covered` |
| `NFR-SEC-016`  | `STK-007`                       | `DES-ARC-004`, `DES-SEC-007`                                                             | `Covered` |
| `NFR-SEC-017`  | `STK-007`                       | `DES-ARC-010`, `DES-SEC-005`                                                             | `Covered` |
| `TEC-001`      | `STK-018`                       | `DES-ARC-001`, `DES-ARC-012`, `DES-INF-005`                                              | `Covered` |
| `TEC-002`      | `STK-017`                       | `DES-DAT-001`, `DES-INF-001`                                                             | `Covered` |
| `TEC-003`      | `STK-006`, `STK-017`            | `DES-API-012`, `DES-INF-003`                                                             | `Covered` |
| `TEC-004`      | `STK-017`                       | `DES-API-011`, `DES-ARC-003`, `DES-INF-001`                                              | `Covered` |
| `TEC-005`      | `STK-008`                       | `DES-API-001`, `DES-ARC-003`, `DES-DAT-001`                                              | `Covered` |
| `TEC-006`      | `STK-007`, `STK-014`, `STK-017` | `DES-INF-005`, `DES-INF-006`, `DES-INF-011`                                              | `Covered` |
| `TEC-007`      | `STK-002`, `STK-007`, `STK-013` | `DES-API-011`, `DES-ARC-009`, `DES-SEC-002`                                              | `Covered` |
| `TEC-008`      | `STK-013`                       | `DES-API-011`, `DES-ARC-009`, `DES-UI-002`                                               | `Covered` |
| `TEC-009`      | `STK-008`                       | `DES-API-007`, `DES-ARC-004`, `DES-DAT-006`, `DES-INF-003`                               | `Covered` |
| `TEC-010`      | `STK-004`, `STK-005`, `STK-006` | `DES-ARC-011`, `DES-INF-010`, `DES-SEC-006`                                              | `Covered` |
| `TEC-011`      | `STK-007`, `STK-009`, `STK-010` | `DES-ARC-011`, `DES-SEC-006`                                                             | `Covered` |
| `TEC-012`      | `STK-002`, `STK-009`            | `DES-ARC-010`, `DES-DAT-010`, `DES-SEC-005`                                              | `Covered` |
| `TEC-013`      | `STK-001`, `STK-007`, `STK-009` | `DES-API-003`, `DES-API-005`, `DES-ARC-002`, `DES-DAT-003`                               | `Covered` |
| `TEC-014`      | `STK-007`, `STK-017`            | `DES-INF-002`, `DES-SEC-004`                                                             | `Covered` |
| `TEC-015`      | `STK-007`, `STK-017`            | `DES-INF-008`, `DES-SEC-002`, `DES-SEC-012`                                              | `Covered` |
| `TEC-016`      | `STK-007`                       | `DES-ARC-011`, `DES-SEC-006`                                                             | `Covered` |
| `TEC-017`      | `STK-016`                       | `DES-INF-009`, `DES-SEC-010`                                                             | `Covered` |
| `TEC-018`      | `STK-017`                       | `DES-ARC-011`, `DES-INF-010`                                                             | `Covered` |
| `TEC-019`      | `STK-005`, `STK-006`            | `DES-API-011`                                                                            | `Covered` |
| `TEC-020`      | `STK-013`, `STK-017`            | `DES-INF-010`                                                                            | `Covered` |
| `TEC-021`      | `STK-001`, `STK-009`, `STK-017` | `DES-ARC-002`, `DES-ARC-010`, `DES-ARC-011`, `DES-UI-010`, `DES-UI-011`                  | `Covered` |
| `TEC-022`      | `STK-011`                       | `DES-API-009`, `DES-ARC-002`, `DES-DAT-001`, `DES-DAT-006`, `DES-INF-007`                | `Covered` |
| `TEC-023`      | `STK-009`                       | `DES-API-003`, `DES-ARC-002`, `DES-DAT-001`, `DES-DAT-003`                               | `Covered` |
| `TEC-024`      | `STK-017`, `STK-018`            | `DES-ARC-005`, `DES-ARC-012`, `DES-INF-004`                                              | `Covered` |
| `TEC-025`      | `STK-017`, `STK-018`            | `DES-ARC-012`, `DES-INF-011`                                                             | `Covered` |
