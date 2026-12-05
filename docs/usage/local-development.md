# Local Development, Clients & Deployment — Linzer Hub

This guide covers day-to-day multi-submodule development, TypeScript contract/OpenAPI codegen, running backend services and native desktop/mobile clients directly on your workstation, architectural boundary enforcement, and Kubernetes/Helm deployment (`linzer-examples-ffapp-deploy`).

For Docker Compose quickstart, port maps, and seeded test personas, see [Usage & Getting Started](./README.md).

---

## Table of Contents

1. [Multi-Submodule Workspace Layout](#1-multi-submodule-workspace-layout)
2. [Shared Packages & OpenAPI Contract Loop](#2-shared-packages--openapi-contract-loop)
3. [Running Services Directly on Host (Fast Loop)](#3-running-services-directly-on-host-fast-loop)
4. [Running Desktop (`-desktop`) & Mobile (`-mobile`) Clients](#4-running-desktop--desktop--mobile--mobile-clients)
5. [Testing, Boundary Checks & Quality Gates](#5-testing-boundary-checks--quality-gates)
6. [Kubernetes & Helm 3 Deployment (`-deploy`)](#6-kubernetes--helm-3-deployment--deploy)

---

## 1. Multi-Submodule Workspace Layout

`linzer-examples-ffapp` orchestrates **7 independent public Git submodules**, each checked out on branch `dev`:

| Submodule Path                  | Responsibility                                                                      | Key Tooling                                                   |
| ------------------------------- | ----------------------------------------------------------------------------------- | ------------------------------------------------------------- |
| `linzer-examples-ffapp-shared`  | 5 workspace packages (`@ffapp/contracts`, `tokens`, `api-client`, `core`, `ui-web`) | npm workspaces, `tsc`, `depcruise`, `vitest`                  |
| `linzer-examples-ffapp-bl`      | Internal-only hexagonal Business Logic, DB migrations & seed (`:4100`)              | NestJS 11 + Fastify, Drizzle ORM, `pg`, `depcruise`           |
| `linzer-examples-ffapp-gw`      | Stateless public API Gateway & OpenAPI `3.1.0` generator (`:4000`)                  | NestJS 11 + Fastify, `undici`, `@nestjs/swagger`, `depcruise` |
| `linzer-examples-ffapp-web`     | Next.js 15 App Router SSR & PWA web client (`:3000` / `:8443`)                      | Next.js 15 (`output: 'standalone'`), React 19, Vitest         |
| `linzer-examples-ffapp-desktop` | Hardened desktop client (`NFR-SEC-017` locked window + Zod IPC)                     | Electron 35, `electron-vite`, React 19                        |
| `linzer-examples-ffapp-mobile`  | Cross-platform mobile app (`iOS` & `Android`) with security plugin                  | Expo SDK 52, React Native `0.76`, Expo Router                 |
| `linzer-examples-ffapp-deploy`  | Cloud orchestration umbrella Helm 3 chart (8 subcharts + GitOps)                    | Helm 3, `kubeconform`, ArgoCD, Flux                           |

### Useful Multi-Repo Git Commands

```sh
# Check branch and clean state across root + all 7 submodules
git status -sb
git submodule foreach 'git status -sb'

# Pull latest dev across all submodules
git submodule foreach 'git checkout dev && git pull origin dev'
```

All commits belong on `dev` (or feature branches off `dev`) using Conventional Commits (`feat:`, `fix:`, `docs:`, `refactor:`, `test:`, `chore:`). Never commit directly to `main`.

---

## 2. Shared Packages & OpenAPI Contract Loop

`linzer-examples-ffapp-shared` follows strict unidirectional layering (`ADR-005`), enforced by `dependency-cruiser`:

```text
Layer 0: @ffapp/contracts   (Zero internal deps — Zod schemas, domain/system DTOs, RFC 9457 types; ESM + CJS)
   ├──▶ Layer 1a: @ffapp/tokens      (CSS variables + React Native theme helper)
   └──▶ Layer 1b: @ffapp/api-client  (Typed openapi-fetch wrapper + generated OpenAPI types)
           └──▶ Layer 2: @ffapp/core      (i18n EN/HE + RTL helper, consent & offline outbox stores, TanStack query keys)
                   └──▶ Layer 3: @ffapp/ui-web (Shared React web design-system & status UI components)
```

### Installing & Verifying `-shared`

```sh
npm --prefix linzer-examples-ffapp-shared ci
npm --prefix linzer-examples-ffapp-shared run verify
```

`run verify` executes in order: `build` -> `typecheck` -> `lint:boundaries` (`depcruise`) -> `test` (`vitest`).

### Regenerating OpenAPI Types After Editing `-gw` Endpoints

Whenever you add or modify endpoints or `@ApiResponse` decorators in `linzer-examples-ffapp-gw`:

```sh
# 1. Export fresh OpenAPI 3.1.0 spec to linzer-examples-ffapp-gw/openapi.json
npm --prefix linzer-examples-ffapp-gw run openapi:export

# 2. Regenerate TypeScript types in @ffapp/api-client from openapi.json
npm --prefix linzer-examples-ffapp-shared run codegen -w @ffapp/api-client

# 3. Rebuild shared workspace packages and re-verify
npm --prefix linzer-examples-ffapp-shared run verify
```

---

## 3. Running Services Directly on Host (Fast Loop)

For rapid hot-reload or debugging outside Docker, start only the stateful infrastructure containers in Docker Compose and run Node.js services on your host:

### 3.1 Start Backing Infrastructure Only

```sh
docker compose up -d --wait postgres pgbouncer redis minio mailpit
```

### 3.2 Run Business Logic (`-bl`) Locally

```sh
cd linzer-examples-ffapp-bl
npm ci

export DATABASE_URL="postgres://ffapp_app:ffapp_app_dev_secret@127.0.0.1:6432/ffapp"
export DATABASE_ADMIN_URL="postgres://ffapp:ffapp_dev_secret@127.0.0.1:5432/ffapp"
export REDIS_URL="redis://127.0.0.1:6379"
export MINIO_ENDPOINT="http://127.0.0.1:9000"
export MINIO_ACCESS_KEY="minioadmin"
export MINIO_SECRET_KEY="minioadmin_dev_secret"
export INTERNAL_SERVICE_TOKEN="linzer-ffapp-internal-dev-token-change-me"

npm run migrate
npm run seed
npm run build
npm start
```

`-bl` listens on `http://127.0.0.1:4100` (`/internal/v1/healthz`, `/internal/v1/readyz`, `/internal/v1/meta`, `/internal/v1/config`).

### 3.3 Run Public Gateway (`-gw`) Locally

In a second terminal:

```sh
cd linzer-examples-ffapp-gw
npm ci

export BL_BASE_URL="http://127.0.0.1:4100"
export REDIS_URL="redis://127.0.0.1:6379"
export INTERNAL_SERVICE_TOKEN="linzer-ffapp-internal-dev-token-change-me"
export CORS_ALLOWED_ORIGINS="https://localhost:8443,http://127.0.0.1:3000,http://127.0.0.1:5173"

npm run build
npm start
```

`-gw` listens on `http://127.0.0.1:4000`. Note that `.dependency-cruiser.cjs` forbids importing `pg`, `drizzle-orm`, `ioredis` persistence clients beyond readiness checks, or `-bl` internals inside `-gw` (`ADR-007`).

### 3.4 Run Web Client (`-web`) Locally with Dev Hot Reload

In a third terminal:

```sh
cd linzer-examples-ffapp-web
npm ci

GATEWAY_INTERNAL_URL="http://127.0.0.1:4000" \
NEXT_PUBLIC_API_BASE_URL="http://127.0.0.1:4000" \
npm run dev
```

Open [http://127.0.0.1:3000](http://127.0.0.1:3000). Both initial SSR fetches (`GATEWAY_INTERNAL_URL`) and browser Refresh clicks (`NEXT_PUBLIC_API_BASE_URL`) talk directly to your local Gateway.

---

## 4. Running Desktop (`-desktop`) & Mobile (`-mobile`) Clients

Ensure the backend is running either via `./run.sh start` (Gateway on `http://127.0.0.1:4000` and `https://localhost:8443`) or directly on host (`127.0.0.1:4000`).

### 4.1 Electron 35 Desktop (`linzer-examples-ffapp-desktop`)

```sh
npm --prefix linzer-examples-ffapp-desktop ci
npm --prefix linzer-examples-ffapp-desktop run dev
```

- Starts the `electron-vite` renderer server on `http://127.0.0.1:5173` and launches the hardened Electron 35 shell (`contextIsolation: true`, `sandbox: true`, `nodeIntegration: false`, strict CSP, and typed 7-channel IPC exposed at `window.ffappDesktop`).
- By default, the desktop renderer requests `http://127.0.0.1:4000`. Override with `VITE_API_BASE_URL=...` if targeting a custom endpoint.
- Build distributable main/preload/renderer bundles with:

```sh
npm --prefix linzer-examples-ffapp-desktop run build
```

### 4.2 Expo 52 React Native Mobile (`linzer-examples-ffapp-mobile`)

Install dependencies using `--legacy-peer-deps` to preserve locked React `18.3.x` compatibility inside Expo SDK 52:

```sh
npm --prefix linzer-examples-ffapp-mobile install --legacy-peer-deps
```

Start the Metro bundler on port `8081`:

```sh
EXPO_PUBLIC_API_BASE_URL="http://127.0.0.1:4000" npm --prefix linzer-examples-ffapp-mobile start
```

Target URL tips by device type:

- **iOS Simulator:** `http://127.0.0.1:4000` (or trusted LAN cert HTTPS URL).
- **Android Emulator:** `http://10.0.2.2:4000` (`10.0.2.2` maps to host `127.0.0.1`; ensure `CORS_ALLOWED_ORIGINS` includes the origin if running web mode).
- **Physical Device on LAN:** Start Gateway with LAN access or reverse proxy and set `EXPO_PUBLIC_API_BASE_URL` to your workstation's reachable URL.

Notice that Stage 1 defaults `EXPO_PUBLIC_API_BASE_URL` to `https://localhost:8443` when omitted. On simulators/devices without the dev self-signed CA installed, plain HTTP against `http://127.0.0.1:4000` (iOS Simulator) or `http://10.0.2.2:4000` avoids self-signed TLS rejection during local testing.

---

## 5. Testing, Boundary Checks & Quality Gates

### 5.1 Full Workspace Verification

Run the same verification pipeline used in CI from root `linzer-examples-ffapp`:

```sh
./run.sh test          # Runs npm run verify in -shared, -bl, -gw, -desktop, -mobile, -web
./run.sh deploy-lint   # Strict Helm lint & kubeconform schema check on -deploy
./run.sh validate-md   # Prettier check across root README & docs/
./run.sh validate-sh   # POSIX sh -n & ShellCheck validation across run.sh + scripts/*.sh
```

### 5.2 Per-Submodule Targeted Checks

Run tests or architectural boundary checks for a single repository:

```sh
# Hexagonal / package layer boundary rules
npm --prefix linzer-examples-ffapp-shared run lint:boundaries
npm --prefix linzer-examples-ffapp-bl run lint:boundaries
npm --prefix linzer-examples-ffapp-gw run lint:boundaries

# Single repo test run or full verify
npm --prefix linzer-examples-ffapp-bl test
npm --prefix linzer-examples-ffapp-gw run verify
npm --prefix linzer-examples-ffapp-web run verify
```

### 5.3 Git Hooks

Initialize repository hooks once per clone:

```sh
./run.sh git-hooks-init
```

---

## 6. Kubernetes & Helm 3 Deployment (`-deploy`)

`linzer-examples-ffapp-deploy` provides an umbrella Helm 3 chart (`linzer-hub`) orchestrating **8 subcharts**: `gw`, `bl`, `worker`, `web`, `infrastructure`, `observability`, `ai`, and `rtc`.

### 6.1 Environment Value Profiles

| Values File             | Target Environment    | Key Settings                                                                                                                                                        |
| ----------------------- | --------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `values-local-k3s.yaml` | Local `k3s` / `kind`  | `1` replica each (`gw`, `bl`, `web`), HPA disabled, ModSecurity disabled, optional profiles off                                                                     |
| `values-prod.yaml`      | Production Kubernetes | HA replicas (`3` `gw`, `3` `bl`, `2` `web`), HPA enabled, ModSecurity WAF on, `externalSecretsEnabled: true`, `backupsEnabled: true`, `observability.enabled: true` |

### 6.2 Validate Chart & Render Manifests

```sh
# Uses local helm/kubeconform or falls back to Docker images automatically
./run.sh deploy-lint
```

### 6.3 Deploy Manually With Helm

```sh
# Local single-node k3s / kind
helm upgrade --install linzer-hub ./linzer-examples-ffapp-deploy \
  --namespace linzer-hub --create-namespace \
  -f ./linzer-examples-ffapp-deploy/values-local-k3s.yaml

# Production profile
helm upgrade --install linzer-hub ./linzer-examples-ffapp-deploy \
  --namespace linzer-hub --create-namespace \
  -f ./linzer-examples-ffapp-deploy/values-prod.yaml
```

### 6.4 GitOps Sync (ArgoCD & Flux)

Ready-to-apply declarative sync manifests live under `linzer-examples-ffapp-deploy/gitops/`:

- **ArgoCD:** [argocd-application.yaml](../../linzer-examples-ffapp-deploy/gitops/argocd-application.yaml) (`kubectl apply -f linzer-examples-ffapp-deploy/gitops/argocd-application.yaml`)
- **Flux v2:** [flux-kustomization.yaml](../../linzer-examples-ffapp-deploy/gitops/flux-kustomization.yaml) (`kubectl apply -f linzer-examples-ffapp-deploy/gitops/flux-kustomization.yaml`)
