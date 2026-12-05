# ADR-008: Nginx (+ ModSecurity) & Dedicated `-deploy` Repository

- **Status:** Accepted (`Stage 0`, `v0.0.1`)
- **Traces:** `ARC-001`, `ARC-015`, `TEC-014`, `TEC-025`, `DES-ARC-008`, `DES-ARC-012`, `DES-INF-011`

## Decision

- **Local Edge Proxy:** Use **Nginx `1.27-alpine`** (`infra/nginx/`) in `docker-compose.yml` (`:8443` TLS, unbuffered SSE/WS proxy) for Stages 1–5, upgrading to **`owasp/modsecurity-crs:4-nginx-alpine`** with OWASP CRS WAF + Brotli/Gzip + immutable caching in Stage 6.
- **Cloud Kubernetes & Helm Orchestration:** Maintain Helm 3 umbrella charts (`charts/linzer-hub/`), `values-local-k3s.yaml`, `values-prod.yaml`, HPAs, PDBs, NetworkPolicies, `ExternalSecrets`, backup/retention CronJobs, and ArgoCD/Flux GitOps manifests in a dedicated **`linzer-examples-ffapp-deploy`** submodule — keeping root `docker-compose.yml` lightweight (`<= 2 GB`) for laptop reviewers.

## Rationale & Trade-Offs

- Reviewers get instant local Nginx TLS/WAF parity without running K3s/kind on a laptop, while `-deploy` provides full production Kubernetes GitOps validated at `$0` via `helm lint --strict` + `kubeconform -strict`.
