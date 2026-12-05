# ADR-005: Full-Stack (`@ffapp/contracts`) + 3-Layer Client Shared Packages

- **Status:** Accepted (`Stage 0`, `v0.0.1`)
- **Traces:** `ARC-003`, `ARC-004`, `ARC-014`, `ARC-017`, `TEC-024`, `DES-ARC-005`, `DES-ARC-012`

## Decision

Organize `linzer-examples-ffapp-shared` as a layered `npm workspaces` monorepo enforced by `dependency-cruiser`:

- **Layer 0 (`@ffapp/contracts`):** Pure TS + `zod` shared DTOs, RFC 9457 `ProblemDetailsSchema`, `ErrorCode` enum, RBAC/visibility/subscription enums, and internal `-gw <-> -bl` schemas. Shared across `-gw`, `-bl`, and clients (zero `node:*`, `@nestjs/*`, DOM, or React Native imports).
- **Layer 1 (`@ffapp/tokens`, `@ffapp/api-client`, `@ffapp/core`):** Pure TS client core shared `100%` across Web, Desktop, and Mobile (zero DOM or React Native imports).
- **Layer 2 (`@ffapp/ui-web`):** Shared React 19 + Tailwind v4 + Radix UI DOM library consumed by Next.js (`-web`) and Electron (`-desktop`).
- **Layer 3 (`-mobile/src/ui/`):** Thin native React Native primitives styled by `@ffapp/tokens` and driven by `@ffapp/core` (zero `react-native-web` coupling on SSR routes).

## Rationale & Trade-Offs

- Prevents backend/frontend contract drift and preserves native Next.js SSR/SEO semantics and native mobile responsiveness without polluting backend services with UI packages.
