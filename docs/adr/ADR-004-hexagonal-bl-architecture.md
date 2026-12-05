# ADR-004: Hexagonal Discipline Inside Business Logic (`-bl`)

- **Status:** Accepted (`Stage 0`, `v0.0.1`)
- **Traces:** `ARC-002`, `DES-ARC-003`, `DES-ARC-004`, `DES-ARC-012`

## Decision

Structure `linzer-examples-ffapp-bl` around strict Hexagonal (Ports & Adapters) boundaries:

- `src/domain/` and `src/ports/` contain **pure TypeScript only** — zero `@nestjs/*` decorators, zero Drizzle/`pg` ORM imports, zero Redis/S3/vendor SDK imports.
- `src/internal/` (internal NestJS controllers & BullMQ processors) and `src/adapters/` wire concrete `$0` local/sandbox or production vendor adapters via Symbol DI tokens (`@Inject(PORT_TOKEN)`).
- Enforced continuously in CI via `dependency-cruiser`.

## Rationale & Trade-Offs

- Guarantees zero vendor or framework lock-in inside domain logic, enables sub-5 ms pure unit tests without DI container boot, and lets `$0` development adapters swap cleanly to commercial SaaS providers via configuration.
