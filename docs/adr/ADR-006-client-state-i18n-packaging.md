# ADR-006: Locked Client State, Forms, i18n & Packaging

- **Status:** Accepted (`Stage 0`, `v0.0.1`)
- **Traces:** `ARC-003`, `ARC-004`, `ARC-017`, `NFR-A11Y-001`, `NFR-I18N-001`, `TEC-024`, `DES-ARC-002`, `DES-ARC-012`

## Decision

Lock shared client libraries and multi-repo package distribution:

- **Server State:** `@tanstack/react-query` v5
- **Client UI State:** `zustand` v5 (including default-off `ConsentStore`)
- **Forms & Validation:** `react-hook-form` + `@hookform/resolvers/zod`
- **i18n & Regional Formatting:** `i18next` (`en` LTR default + `he` RTL reference locale) + `Intl` formatters in `@ffapp/core`
- **Design Tokens & API Client:** Style Dictionary JSON token pipeline -> CSS vars + RN theme objects; `openapi-typescript` + `openapi-fetch` driven by `-gw`'s OpenAPI 3.1 spec
- **Packaging (`TEC-024`):** Versioned SemVer / Git-tag releases of `@ffapp/*` for standalone submodule CI + root local workspace linking overrides for live multi-repo hot reload.

## Rationale & Trade-Offs

- Eliminates client state fragmentation across Web, Desktop, and Mobile while keeping every child submodule independently buildable and testable in CI.
