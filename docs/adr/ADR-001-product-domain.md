# ADR-001: Reference Product Domain (_Linzer Hub_)

- **Status:** Accepted (`Stage 0`, `v0.0.1`)
- **Traces:** `STK-001`–`STK-018`, `DES-ARC-012`

## Decision

Standardize the reference product domain on a **Multi-Tenant Collaborative Workspace & Ops Hub** (working name: **Linzer Hub**) scoped cleanly around **3 core domain entities**: `Workspace`, `Item`, and `Comment/Activity`.

## Rationale & Trade-Offs

- Exercises all 19 engineering capability categories naturally without CRUD sprawl: public workspace hubs drive SSR/SEO/UGC/ad policy flows, private workspace items drive multi-tenancy/RBAC/ETags/offline sync/RAG retrieval, and real-time workspace collaboration drives WebSockets, notifications, quotas, and WebRTC rooms.
- Keeping domain modeling focused on 3 core entities preserves code readability for senior-engineer portfolio reviewers while exercising production systems infrastructure.
