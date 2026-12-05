# ADR-002: Unified 7-Submodule Technology Stack

- **Status:** Accepted (`Stage 0`, `v0.0.1`)
- **Traces:** `ARC-001`, `ARC-002`, `TEC-001`, `TEC-025`, `DES-ARC-002`, `DES-ARC-012`

## Decision

Use **Node.js 24 LTS + TypeScript 5.8 (`strict: true`)** across all 5 runtime application repositories paired with **Helm 3 / Kubernetes** orchestration in a 7-submodule workspace topology:

1. `linzer-examples-ffapp-gw` — Public Gateway (**NestJS 11 + `@nestjs/platform-fastify`**)
2. `linzer-examples-ffapp-bl` — Internal Business Logic & Workers (**NestJS 11 + `@nestjs/platform-fastify`**, `pg`/`drizzle-orm`, `BullMQ`)
3. `linzer-examples-ffapp-shared` — Full-stack `@ffapp/contracts` + 3-layer client packages (`npm workspaces`)
4. `linzer-examples-ffapp-web` — Web SSR & PWA (**Next.js 15 App Router**, React 19, Tailwind CSS v4)
5. `linzer-examples-ffapp-desktop` — Hardened Desktop client (**Electron 35**, Vite, React 19)
6. `linzer-examples-ffapp-mobile` — Native-capable Mobile client (**React Native 0.76 + Expo SDK 52 Prebuild / CNG**)
7. `linzer-examples-ffapp-deploy` — Cloud orchestration (**Helm 3 umbrella chart** + Kubernetes + GitOps)

## Rationale & Trade-Offs

- A single TypeScript toolchain across backend, shared contracts, web, desktop, and mobile maximizes code reuse and eliminates serialization mismatches, while `@nestjs/platform-fastify` keeps memory footprints well inside the `<= 2 GB` local Docker budget.
