# ADR-007: Split Gateway (`-gw`) & Business Logic (`-bl`) Backend

- **Status:** Accepted (`Stage 0`, `v0.0.1`)
- **Traces:** `ARC-005`, `ARC-018`, `DES-ARC-007`, `DES-ARC-012`, `DES-ARC-013`

## Decision

Split the backend into two independent NestJS (`@nestjs/platform-fastify`) repositories:

- **`linzer-examples-ffapp-gw` (Public Gateway, `:4000`):** Handles public `/api/v1/*`, `/ws`, SSE streaming proxy, OpenAPI 3.1, RFC 9457 exception normalization, JWT verification, CSRF/CORS, Redis rate limits & `Idempotency-Key`, attestation, inbound webhook signatures, and `/.well-known/*` — with **zero direct PostgreSQL credentials or ORM drivers**.
- **`linzer-examples-ffapp-bl` (Internal Business Logic, `:4100` on `ffapp_internal`):** Owns pure-TS domain rules, PostgreSQL 17 / Drizzle migrations & RLS, partitioned audit logs, BullMQ workers/DLQs, MinIO/media processing, AI RAG, and WebRTC room/TURN issuance.
- **Internal Transport:** Typed `@ffapp/contracts` HTTP/1.1 keep-alive JSON/NDJSON (`http://bl:4100/internal/v1/*`) using `undici`, constant-time `X-Internal-Service-Token`, `X-Request-Id`, `traceparent`, and verified auth headers; `-bl` pushes real-time events back to `-gw` via Redis Pub/Sub (`pubsub:tenant:{wid}`).

## Rationale & Trade-Offs

- Enforces strict ingress-vs.-domain security blast-radius isolation and independent horizontal scaling in Kubernetes while keeping atomic multi-table DB transactions clean inside `-bl` with minimal local hop overhead.
