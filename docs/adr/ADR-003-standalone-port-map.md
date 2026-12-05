# ADR-003: Standalone OS-Safe Host Port Map

- **Status:** Accepted (`Stage 0`, `v0.0.1`)
- **Traces:** `ARC-015`, `TEC-002`, `NFR-PERF-002`, `DES-ARC-012`, `DES-INF-001`

## Decision

Bind all local host-exposed ports strictly to `127.0.0.1` with `${VAR:-default}` environment overrides using standalone OS-safe defaults:

- **`base` Compose Stack:** Nginx HTTPS `:8443`, Next.js Web `:3000`, Gateway `:4000`, Business Logic internal-only `:4100`, PostgreSQL `:5432`, PgBouncer `:6432`, Redis `:6379`, MinIO `:9000`/`:9001`, Mailpit `:8025`/`:1025`.
- **Local Dev Clients:** Electron Vite `:5173`, Expo Metro `:8081`.
- **Opt-In Profiles:** Grafana `:3001`, Prometheus `:9090`, Ollama `:11434`, LiveKit `:7880`, coturn `:3478` (OTel Collector, Tempo, Loki, and ClamAV remain internal-only).

## Rationale & Trade-Offs

- Treats `linzer-examples-ffapp` as a standalone application without requiring callers to know ports from unrelated repositories, while avoiding privileged `< 1024` ports, macOS AirPlay (`5000`/`7000`), and Next.js/Grafana `3000` collisions.
