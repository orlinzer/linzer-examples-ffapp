# SDLC & Engineering Workflow — Linzer Examples Full Featured Application

This directory defines the **Software Development Lifecycle (SDLC)** and delivery governance model for **Linzer Examples Full Featured Application** (**Linzer Hub**).

---

## Workflow Documents

| Document                                         | Purpose                                                                                                                                                                                                     |
| ------------------------------------------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [sdlc.md](./sdlc.md)                             | Complete 7-stage cumulative SDLC process, formal stage entry/exit gates, and the **Hybrid Two-Phase SDLC Model** (**Waterfall** through first `v1.0.0` Maintenance -> **Agile** 2-week sprints thereafter). |
| [scripts-convention.md](./scripts-convention.md) | Standardized `./run.sh <command>` + `scripts/*.sh` POSIX automation convention (`# DESC:` discovery, dynamic `ROOT_DIR`, `VERSION.txt`, active & planned commands, and authoring template).                 |

---

## Lifecycle & CLI Summary

1. **7 Strict Cumulative Stages:** Every stage (`1. Planning` -> `2. Requirements Analysis` -> `3. Design` -> `4. Implementation` -> `5. Testing` -> `6. Deployment` -> `7. Maintenance`) depends on **all previous stages** being completed and formally verified before proceeding.
2. **Phase 1 — Waterfall (`v0.0.1` -> `v1.0.0` First Maintenance):** Complete Planning, Requirements Analysis, and full System Design upfront before writing application code so cross-repo architecture, schemas, APIs, security controls, UI patterns, and deployment charts across all 7 submodules are 100% decided before coding begins.
3. **Phase 2 — Agile (Post-`v1.0.0` Maintenance -> `v1.1.0` / `v1.2.0`+):** Once the `v1.0.0` release enters active Maintenance, transition to **2-week Agile sprints** for maintenance updates, bug fixes, and iterative feature increments (AI/RAG, WebRTC, native OS polish, and future roadmap items), while preserving the 7-stage cumulative discipline per increment.
4. **Unified Project CLI (`./run.sh`):** All workspace scripts live in `scripts/` and execute exclusively through `./run.sh <command> [args...]` (`./run.sh help` lists all commands automatically from `# DESC:` headers).

---

## Current SDLC Stage Status

|   # | SDLC Stage                  | Phase 1 Status (`v1.0.0` Waterfall)                | Authoritative Artifact Suite                                                                                                     |
| --: | --------------------------- | -------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------- |
|   1 | **Planning**                | `Complete & Verified (6/6)`                        | [`docs/plans/`](../plans/README.md) ([plan-verification.md](../plans/plan-verification.md))                                      |
|   2 | **Requirements Analysis**   | `Complete & Verified (195 IDs)`                    | [`docs/requirements/`](../requirements/README.md) ([requirements-verification.md](../requirements/requirements-verification.md)) |
|   3 | **Design**                  | `Complete & Verified (100% Coverage)`              | [`docs/design/`](../design/README.md) ([design-verification.md](../design/design-verification.md))                               |
|   4 | **Implementation (Coding)** | `In Progress — S0 (v0.0.1) & S1 (v0.1.0) Verified` | [Stage 1 Report](../design/stage-1-verification.md) + live code across all 7 submodules & root                                   |
|   5 | **Testing**                 | `Pending Stage 4`                                  | Full automated + manual verification suite against `v1.0.0` RC                                                                   |
|   6 | **Deployment**              | `Pending Stage 5`                                  | Verified `dev` -> `main` promotion, SemVer `v1.0.0` tags & release artifacts                                                     |
|   7 | **Maintenance**             | `Pending Stage 6`                                  | Monitoring, SLOs, patching, drills -> **Triggers Phase 2 Agile Transition**                                                      |
