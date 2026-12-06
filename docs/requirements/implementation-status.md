# Requirements Implementation Status (`v0.3.0`) — Linzer Examples Full Featured Application

This document tracks per-requirement implementation status across all **177 implementation requirements** (`97 FR`, `37 NFR`, `18 ARC`, `25 TEC`) mapped to **18 stakeholder needs** (`STK-001`–`STK-018`) at **Stage 3 (`v0.3.0` — Core Workspace UX, Multi-Tenancy, Media & Real-Time)**.

It mirrors the `Status` column inside [functional-requirements.md](./functional-requirements.md), [non-functional-requirements.md](./non-functional-requirements.md), and [architectural-technical-requirements.md](./architectural-technical-requirements.md), backed by verified code artifacts, tests, and live Docker Compose checks recorded in [stage-1-verification.md](../design/stage-1-verification.md), [stage-2-verification.md](../design/stage-2-verification.md), and [stage-3-verification.md](../design/stage-3-verification.md).

---

## Executive Scorecard (`v0.3.0`)

| Requirement Category         |   Total | `Implemented (v0.1.0–v0.3.0)` | `Partial (v0.1.0–v0.3.0 -> SX)` | `Planned (S4–S8)` | Spec Source                                                                                                                                 |
| ---------------------------- | ------: | ----------------------------: | ------------------------------: | ----------------: | ------------------------------------------------------------------------------------------------------------------------------------------- |
| **Functional (`FR-*`)**      |      97 |                            39 |                               3 |                55 | [functional-requirements.md](./functional-requirements.md)                                                                                  |
| **Non-Functional (`NFR-*`)** |      37 |                            11 |                              13 |                13 | [non-functional-requirements.md](./non-functional-requirements.md)                                                                          |
| **Architectural (`ARC-*`)**  |      18 |                            10 |                               5 |                 3 | [architectural-technical-requirements.md](./architectural-technical-requirements.md#2-architectural-requirements-arc-001--arc-018)          |
| **Technical (`TEC-*`)**      |      25 |                             7 |                              12 |                 6 | [architectural-technical-requirements.md](./architectural-technical-requirements.md#3-technical--operational-requirements-tec-001--tec-025) |
| **Total**                    | **177** |                        **67** |                          **33** |            **77** | **All 3 Requirement Suites (100% Tracked)**                                                                                                 |

### Delivery Stages Breakdown ([roadmap.md](../plans/roadmap.md))

| Stage        | Target Tag | Status at `v0.3.0`    | Requirements Completed at Exit / Scheduled                                                    |
| ------------ | ---------- | --------------------- | --------------------------------------------------------------------------------------------- |
| **Stage 0**  | `v0.0.1`   | `Verified Complete`   | ADRs (`ADR-001`–`008`), 7 submodules initialized                                              |
| **Stage 1**  | `v0.1.0`   | `Verified Complete`   | `14` `Implemented (v0.1.0)` + `42` active `Partial` foundations                               |
| **Stage 2**  | `v0.2.0`   | `Verified Complete`   | `24` newly `Implemented (v0.2.0)` (`38` cumulative Implemented); `0` open `S2` items          |
| **Stage 3**  | `v0.3.0`   | `Verified Complete`   | `29` newly `Implemented (v0.3.0)` (`67` cumulative Implemented); `0` open `S3` items          |
| **Stage 4**  | `v0.4.0`   | `Scheduled Next`      | Security Hardening, Notifications, Compliance, SEO & PWA (`17` Planned + S4 Partial closures) |
| **Stage 5**  | `v0.5.0`   | `Scheduled`           | Monetization, Quotas & Ad-Policy Simulators (`13` Planned + S5 Partial closures)              |
| **Stage 6**  | `v1.0.0`   | `Scheduled`           | Observability, Resilience, WAF, Backups & Ops (`10` Planned + S6 Partial closures)            |
| **Stage 7A** | `v1.1.0`   | `Scheduled (Phase 2)` | AI Assistant & Tenant RAG (`10` Planned + S7A Partial closure)                                |
| **Stage 7B** | `v1.1.0`   | `Scheduled (Phase 2)` | WebRTC Real-Time Rooms (`6` Planned)                                                          |
| **Stage 8**  | `v1.2.0`   | `Scheduled (Phase 2)` | Native OS Polish & Store Readiness (`22` Planned + S8 Partial closures)                       |

---

## 1. Fully Implemented Requirements (`67` IDs — `v0.1.0`, `v0.2.0` & `v0.3.0`)

Every requirement below meets its acceptance criteria cleanly and is verified by automated tests or live container checks.

| ID               | Category | Status                 | Implemented Artifacts / Code                                                                                                                    | Verification Evidence                                                                                                         |
| ---------------- | -------- | ---------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------- |
| **FR-AUTH-001**  | `FR`     | `Implemented (v0.2.0)` | `-bl/src/adapters/auth/auth.service.ts`, `-bl/src/domain/auth/password.policy.ts`, `-shared` auth contracts & `AuthAccountPanel`                | Argon2id signup/login, breached-password rejection, `5`-attempt `15`-min lockout (`auth-domain.test.ts` + live E2E)           |
| **FR-AUTH-002**  | `FR`     | `Implemented (v0.2.0)` | `-bl/src/adapters/oidc/mock-oidc.adapter.ts`, `-gw/src/modules/auth/auth.controller.ts`                                                         | OAuth 2.0 + PKCE `code_verifier` S256 verification live (`GET /auth/oauth/:p/start`, `POST .../callback` E2E)                 |
| **FR-AUTH-003**  | `FR`     | `Implemented (v0.2.0)` | `-bl/src/domain/auth/rbac.policy.ts`, `-bl/src/adapters/auth/auth.service.ts`, `-gw` `AuthGuard` + RBAC check route                             | Workspace `owner`/`member` matrix verified (`pro` `200`, non-member `free` `403` live E2E + unit policy tests)                |
| **FR-AUTH-004**  | `FR`     | `Implemented (v0.2.0)` | `-bl/src/adapters/crypto/{totp.adapter.ts,passkey.adapter.ts,column-crypto.ts}`, `mfa_credentials`, `webauthn_credentials`                      | TOTP setup + `8` hashed recovery codes + login enforcement + WebAuthn challenge/verify routes (`auth-domain` + live E2E)      |
| **FR-AUTH-006**  | `FR`     | `Implemented (v0.2.0)` | `-bl/src/adapters/sms/dev-sms.adapter.ts` (`libphonenumber-js`), `-gw` SMS OTP routes                                                           | E.164 normalization (`+14155552671`), allowed-country gate (`+81` -> `403`), OTP verify flow live                             |
| **FR-AUTH-007**  | `FR`     | `Implemented (v0.2.0)` | `-bl/src/adapters/auth/auth.service.ts` (`createGuest`, `migrateGuest`), `users.is_guest`, `AuthAccountPanel`                                   | Guest token issuance (`is_guest: true`) + atomic migration (`is_guest: false`) preserving user record (`201` -> `200`)        |
| **FR-AUTH-009**  | `FR`     | `Implemented (v0.2.0)` | `-bl/src/domain/auth/redirect.policy.ts`, `-shared/packages/core/src/auth/redirect.ts`                                                          | Open-redirect URLs rejected to `/`; safe internal paths + custom app schemes preserved (`core.test.ts` + live OIDC E2E)       |
| **FR-ACCT-001**  | `FR`     | `Implemented (v0.2.0)` | `-bl/src/adapters/crypto/jwks.service.ts`, `-bl/src/adapters/auth/auth.service.ts`, `-gw/src/modules/auth/jwks-verifier.service.ts`             | `15m` EdDSA access JWTs, `14d` SHA-256 rotating refresh tokens & family revocation on token reuse (live E2E `401`)            |
| **FR-ACCT-002**  | `FR`     | `Implemented (v0.2.0)` | `-bl/src/internal/controllers/auth.controller.ts` (`sessions`, `revokeSession`, `revokeOtherSessions`), `AuthAccountPanel`                      | List active device sessions, revoke single session, revoke all other sessions via Gateway & UI panel                          |
| **FR-ACCT-003**  | `FR`     | `Implemented (v0.2.0)` | `-bl/src/adapters/email/mailpit-smtp.adapter.ts`, `verification_tokens`, `-gw` verify/reset routes                                              | Verification email captured in Mailpit + `POST /verify-email` sets `email_verified: true` + password reset flow               |
| **FR-ACCT-004**  | `FR`     | `Implemented (v0.2.0)` | `-bl/src/internal/controllers/account.controller.ts`, `-web/src/app/account-deletion/page.tsx`, `AuthAccountPanel`                              | `DELETE /api/v1/me` soft-deletes user & revokes sessions + public `POST /api/v1/public/account-deletion` & Web page           |
| **FR-ACCT-005**  | `FR`     | `Implemented (v0.2.0)` | `-bl/src/adapters/queue/export-worker.adapter.ts` (`BullMQ`), `-bl/src/domain/auth/export.policy.ts`, `-bl/src/adapters/storage/minio`          | Async `exports` job produces downloadable CSV/JSON payload + `exports/` MinIO S3 object (live E2E poll + `csv_payload`)       |
| **FR-ACCT-006**  | `FR`     | `Implemented (v0.2.0)` | `-bl/src/internal/controllers/account.controller.ts` (`GET/PATCH /internal/v1/me`), `users.notification_prefs`, `AuthAccountPanel`              | Authenticated profile display name & per-channel notification opt-in preferences persisted in Postgres                        |
| **FR-ACCT-007**  | `FR`     | `Implemented (v0.2.0)` | `auth_identities` (`0002_stage2_identity.sql`), `linkIdentity` / `unlinkIdentity` (`400`/`409` last-method guard)                               | Multi-provider linking & safe unlink refusing removal of final authentication credential (`auth-domain` + `-bl` routes)       |
| **FR-ACCT-008**  | `FR`     | `Implemented (v0.2.0)` | `-bl/src/adapters/auth/auth.service.ts` + `-bl/src/adapters/email/mailpit-smtp.adapter.ts`                                                      | Password reset & deletion security event emails dispatched over SMTP into Mailpit on sensitive account mutations              |
| **FR-ACCT-009**  | `FR`     | `Implemented (v0.2.0)` | `-shared/packages/core/src/stores/auth-session.ts` (`createCrossTabSyncChannel` via `BroadcastChannel`), `AuthAccountPanel`                     | Cross-tab sign-out & token-clear synchronization triggered across browser tabs (`core.test.ts` + Web panel)                   |
| **FR-COMP-009**  | `FR`     | `Implemented (v0.1.0)` | `-web/src/components/ClientHome.tsx`, `-desktop/src/renderer/src/App.tsx`, `-mobile/app/index.tsx`, `-bl/scripts/seed.ts`                       | Zero placeholder screens or "Coming Soon" stubs; unimplemented feature flags seeded disabled                                  |
| **FR-UX-001**    | `FR`     | `Implemented (v0.3.0)` | `-shared/packages/ui-web/src/components/WorkspaceHubPanel.tsx`, `-bl/scripts/seed.ts` (`3` starter items)                                       | Onboarding checklist, workspace creation & starter templates live in `WorkspaceHubPanel`                                      |
| **FR-UX-002**    | `FR`     | `Implemented (v0.3.0)` | `-bl/src/internal/controllers/workspace.controller.ts` (`/changelog`), `-gw/src/modules/workspace/workspace.controller.ts`, `WorkspaceHubPanel` | Live `GET /api/v1/changelog` milestone release feed rendered in Hub UI & verified in live E2E                                 |
| **FR-UX-003**    | `FR`     | `Implemented (v0.3.0)` | `-bl/src/domain/items/media.policy.ts`, `-bl/src/adapters/storage/minio.adapter.ts`, `-bl/src/adapters/workspace/workspace.service.ts`          | Presigned upload/put/complete pipeline strips JPEG APP1 `Exif` metadata & generates valid `blurhash` (live E2E + unit)        |
| **FR-UX-004**    | `FR`     | `Implemented (v0.3.0)` | `-bl/src/adapters/security/malware-scanner.adapter.ts`, `-bl/src/adapters/queue/stage3-workers.adapter.ts` (`media-scan`)                       | Quarantined scan worker marks EICAR payloads `infected` & `GET .../media/:mid/download` blocks `infected` with `403`          |
| **FR-UX-005**    | `FR`     | `Implemented (v0.3.0)` | `-bl/src/domain/items/cursor.policy.ts`, `-shared/packages/core/src/stores/workspace-cache.ts`, `WorkspaceHubPanel`                             | Keyset cursor pagination (`has_more`, `next_cursor`) + offline cache store + virtualized/incremental list verified E2E        |
| **FR-UX-006**    | `FR`     | `Implemented (v0.3.0)` | `0003_stage3_workspace_core.sql` (`tsvector` GIN index), `-bl/src/adapters/workspace/workspace.service.ts` (`saved_searches`)                   | Full-text search (`?q=...`), tag/status/visibility filters & saved-search presets CRUD verified live + UI URL sync            |
| **FR-UX-007**    | `FR`     | `Implemented (v0.3.0)` | `-gw/src/modules/realtime/{realtime.service.ts,realtime.controller.ts}`, `-shared` `WsEventTypeSchema`, `-bl` ticket route                      | Authenticated `/ws` + SSE stream (`POST /auth/ws-ticket`), `presence.changed`, `ping`/`pong`, live `item.created` broadcast   |
| **FR-UX-008**    | `FR`     | `Implemented (v0.3.0)` | `-shared/packages/core/src/stores/auth-session.ts`, `-web/src/app/layout.tsx`, `ClientHome.tsx`, `-desktop`, `-mobile`                          | Zero-flash inline script + Light/Dark switch + `BroadcastChannel` cross-tab theme sync                                        |
| **FR-UX-010**    | `FR`     | `Implemented (v0.3.0)` | `0003_stage3_workspace_core.sql` (`import_export_jobs`), `-bl/src/adapters/queue/stage3-workers.adapter.ts` (`imports`)                         | Async CSV/JSON import preview & BullMQ `imports` job worker (`queued` -> `completed`, `100%`, `created_items: 1`) E2E         |
| **FR-UX-011**    | `FR`     | `Implemented (v0.3.0)` | `items.deleted_at` (`0003_stage3_workspace_core.sql`), `-bl/src/adapters/workspace/workspace.service.ts`, `WorkspaceHubPanel`                   | Soft-delete (`DELETE .../items/:id`), `/trash`, `POST .../restore`, `DELETE .../trash` + Undo toast verified E2E              |
| **FR-UX-012**    | `FR`     | `Implemented (v0.3.0)` | `-bl/src/domain/items/pdf.policy.ts`, `-gw` `GET /api/v1/workspaces/:wid/items/:id/pdf`                                                         | Server-side ISO-32000 `%PDF-1.4`..`%%EOF` document export verified (`Content-Type: application/pdf`, `200`) live E2E          |
| **FR-UX-016**    | `FR`     | `Implemented (v0.3.0)` | `WorkspaceHubPanel.tsx` (`Ctrl/Cmd+K` dialog, keyboard navigation & shortcut handlers)                                                          | Interactive `Cmd/Ctrl+K` command palette filtering workspace actions, items & saved searches in Web/Desktop                   |
| **FR-UX-017**    | `FR`     | `Implemented (v0.3.0)` | `-bl/src/domain/items/markdown.policy.ts`, `WorkspaceHubPanel.tsx`                                                                              | Rich Markdown editor, `@mention` extraction & strict HTML/XSS sanitization (`<script>` stripped in live E2E & unit tests)     |
| **FR-UX-019**    | `FR`     | `Implemented (v0.3.0)` | `items.visibility` (`private`/`workspace`/`public`), `user_follows`, `-web/src/app/hub/[slug]/page.tsx`                                         | Item visibility ACL enforcement, author follow toggle & public SSR `/hub/linzer-public-showcase` verified `200` live E2E      |
| **FR-UX-020**    | `FR`     | `Implemented (v0.3.0)` | `items.version`, `-gw/src/modules/workspace/workspace.controller.ts` (`If-Match` / `ETag`)                                                      | Optimistic concurrency `ETag` / `If-Match`: stale `"v99"` returns `412`; `"v1"` increments to `"v2"` (`200` live E2E)         |
| **FR-UX-021**    | `FR`     | `Implemented (v0.3.0)` | `-shared/packages/core/src/stores/workspace-cache.ts`, `WorkspaceHubPanel.tsx`                                                                  | Local draft autosave & unsaved-changes guard wired cleanly into item composer                                                 |
| **FR-UX-023**    | `FR`     | `Implemented (v0.3.0)` | `-gw` media download route (`Content-Disposition: attachment`), `-desktop/src/main/index.ts` native file dialog IPC                             | Authenticated media/PDF downloads & native Electron file picker IPC verified (`-desktop` build + live downloads)              |
| **FR-UX-024**    | `FR`     | `Implemented (v0.3.0)` | `item_comments`, `item_reactions`, `item_activities`, `-bl/src/adapters/workspace/workspace.service.ts`, `WorkspaceHubPanel`                    | Threaded comments (`@mentions`), emoji reaction toggle & chronological activity feed verified live E2E                        |
| **FR-UX-027**    | `FR`     | `Implemented (v0.3.0)` | `-shared/packages/core/src/formatters/index.ts`, `-bl` `PATCH /internal/v1/me`, `WorkspaceHubPanel`, `-mobile/app/index.tsx`                    | Live `timezone` & `regional_prefs` persistence (`PATCH /api/v1/me`) + `formatRegionalDateTime`/`Currency`/`Distance`          |
| **FR-UX-029**    | `FR`     | `Implemented (v0.3.0)` | `-shared/packages/ui-web/src/components/WorkspaceHubPanel.tsx`                                                                                  | Skeleton loading states & actionable empty states on workspaces, items, comments, trash & search                              |
| **FR-TEN-001**   | `FR`     | `Implemented (v0.3.0)` | `0003_stage3_workspace_core.sql` (`workspaces`, `workspace_members`, `workspace_invites`), `-bl` & `-gw` workspace/invite routes                | Workspace creation, expiring invite issuance & accept flow (`201` -> `200` -> `200` `accepted: true` live E2E)                |
| **FR-TEN-002**   | `FR`     | `Implemented (v0.3.0)` | `0003_stage3_workspace_core.sql` (range-partitioned `audit_logs` + `REVOKE UPDATE, DELETE, TRUNCATE`), `-bl` `AuditLogService`                  | Hash-chained HMAC-SHA256 `audit_logs`, `ffapp_app` `DELETE` denied (`psql`), `/admin/audit-logs/verify` (`valid: true`)       |
| **NFR-SEC-001**  | `NFR`    | `Implemented (v0.2.0)` | `-bl/src/domain/auth/password.policy.ts`, `users.failed_login_attempts`/`locked_until`, `-bl/src/adapters/auth/auth.service.ts`                 | Argon2id hashing + breached-password blocklist + per-account `5`/`15m` lockout returning RFC 9457 `423`/`Retry-After`         |
| **NFR-SEC-002**  | `NFR`    | `Implemented (v0.2.0)` | `-gw` `HttpOnly`/`SameSite=Lax` cookie clearing, `-desktop/src/main/index.ts` (`safeStorage` + purge), `@ffapp/core` `AuthSessionStore`         | Encrypted Electron `safeStorage` + storage purge on logout, `HttpOnly` cookie session clearing, shared store reset            |
| **NFR-SEC-003**  | `NFR`    | `Implemented (v0.2.0)` | `-gw/src/modules/auth/csrf.guard.ts`, `-gw/src/main.ts` CORS allowlist, `AuthAccountPanel` `x-csrf-token` header                                | Double-submit cookie (`ffapp_csrf`) + `Origin` allowlist verified (`auth-edge.integration.test.ts` + live `403` E2E)          |
| **NFR-SEC-004**  | `NFR`    | `Implemented (v0.2.0)` | `-bl/src/adapters/crypto/{jwks.service.ts,column-crypto.ts}`, `-gw` `JwksVerifierService` + `/.well-known/jwks.json`                            | Ed25519 `kid`-tagged JWT signing, live JWKS cache/verify, AES-256-GCM versioned column encryption (`APP_ENCRYPTION_KEY`)      |
| **NFR-SEC-007**  | `NFR`    | `Implemented (v0.2.0)` | `-gw/src/main.ts` (`bodyLimit: 1_048_576`), `-gw/src/modules/auth/rate-limit.guard.ts` (Redis sliding window + `Retry-After`)                   | Auth route throttling (`429` + `Retry-After`) & payload cap verified (`auth-edge.integration.test.ts`)                        |
| **NFR-SEC-009**  | `NFR`    | `Implemented (v0.2.0)` | Root `.github/workflows/ci.yml` (`gitleaks/gitleaks-action@v2`), `.env.example`, zero hardcoded prod secrets                                    | Automated Gitleaks secret scan job configured alongside `.env` hygiene across all Stage 2 artifacts                           |
| **NFR-SEC-010**  | `NFR`    | `Implemented (v0.2.0)` | `.github/workflows/ci.yml` (`aquasecurity/trivy-action@v0.36.0`), `.github/dependabot.yml`, lockfiles across all TS repos                       | Automated Trivy FS/image CVE scan & weekly Dependabot SCA/GitHub Actions monitoring configured                                |
| **NFR-SEC-017**  | `NFR`    | `Implemented (v0.1.0)` | `-desktop/src/main/security.ts`, `-desktop/src/main/window.ts`, `-desktop/src/preload/channels.ts`, `index.ts`                                  | `3/3` security tests in `-desktop/test/security.test.ts` + `electron-vite build`                                              |
| **NFR-PRV-005**  | `NFR`    | `Implemented (v0.3.0)` | `-bl/src/domain/items/media.policy.ts` (`stripJpegMetadata`, BlurHash helper), `-bl/src/adapters/workspace/workspace.service.ts`                | Automated JPEG APP1 `Exif` stripping (`exif_stripped: true`) verified via unit test & live presigned media upload E2E         |
| **NFR-I18N-001** | `NFR`    | `Implemented (v0.3.0)` | `-shared/packages/core/src/i18n/index.ts` (`en` LTR & `he` RTL catalogs, `stageBadge`), `-web`, `-desktop`, `-mobile`                           | Full `en`/`he` catalog coverage across Auth & Stage 3 Hub UI + UTC/timezone `Intl` formatting verified (`core.test.ts` + E2E) |
| **NFR-PERF-002** | `NFR`    | `Implemented (v0.1.0)` | `docker-compose.yml` (`9` base services with `mem_limit` sum `1,952 MiB`), `scripts/verify-ram.sh`                                              | `./run.sh verify-ram` measured **`342.94 MiB`** live Stage 3 base RSS (`<= 2,048 MiB`)                                        |
| **ARC-001**      | `ARC`    | `Implemented (v0.1.0)` | Root `.gitmodules` + 7 independent public submodules (`-shared`, `-bl`, `-gw`, `-web`, `-desktop`, `-mobile`, `-deploy`)                        | Recursive clone & `.github/workflows/ci.yml` live across root + all 7 repos on `main`/`dev`                                   |
| **ARC-003**      | `ARC`    | `Implemented (v0.1.0)` | `-gw/src/openapi.ts`, `scripts/export-openapi.ts`, `openapi.json` (`68` paths), `common/problem-details.filter.ts`, `@ffapp/api-client`         | `openapi.json` (`3.1.0`, `68` paths) exported; `@ffapp/api-client` generated; `application/problem+json` live                 |
| **ARC-004**      | `ARC`    | `Implemented (v0.1.0)` | `-shared/packages/tokens/` (`tokens/primitives.json`, `semantic.json`, `scripts/build-tokens.mjs`, `rn-theme.ts`)                               | `@ffapp/tokens` build + WCAG AA contrast unit tests pass in `-shared`                                                         |
| **ARC-005**      | `ARC`    | `Implemented (v0.2.0)` | `-gw` `AuthGuard` + `CsrfGuard` + `RateLimitGuard` + `JwksVerifierService`, `-bl` `InternalTokenGuard` + Argon2id + Ed25519 + RBAC              | End-to-end zero-trust gateway/BL enforcement verified (`auth-edge` + `auth-domain` + live E2E checks)                         |
| **ARC-006**      | `ARC`    | `Implemented (v0.3.0)` | `0003_stage3_workspace_core.sql` (`items` RLS `tenant_isolation`, partitioned `audit_logs`), `-bl` `set_config('app.current_tenant_id')`        | Tenant RLS isolation + HMAC-SHA256 hash-chained `audit_logs` + DB `DELETE` denial verified (`stage3-domain` + live E2E)       |
| **ARC-010**      | `ARC`    | `Implemented (v0.3.0)` | `-bl` `MediaPolicy` + `MinioAdapter` + `MalwareScannerAdapter` + BullMQ `media-scan` + `-gw` presign/put/complete/download                      | Full quarantine -> EXIF strip -> BlurHash -> EICAR AV gate -> clean download flow (`stage3-domain` + live E2E)                |
| **ARC-011**      | `ARC`    | `Implemented (v0.3.0)` | `-gw/src/modules/realtime/`, `-gw/src/modules/workspace/idempotency.interceptor.ts`, `-bl` WS ticket, `-shared` offline stores                  | Live authenticated `/ws` & SSE + `Idempotency-Key` replay + `ETag`/`If-Match` `412` + `@ffapp/core` outbox/cache stores       |
| **ARC-015**      | `ARC`    | `Implemented (v0.1.0)` | `docker-compose.yml` (`base` vs. `observability`, `ai`, `rtc`, `security` profiles) + standalone `linzer-examples-ffapp-deploy`                 | `docker compose config` passes for all profiles; `./run.sh deploy-lint` validates `-deploy` separately                        |
| **ARC-017**      | `ARC`    | `Implemented (v0.1.0)` | `-shared/.dependency-cruiser.cjs` + 5 packages (`contracts`, `tokens`, `api-client`, `core`, `ui-web`) + `-mobile/src/ui/primitives.tsx`        | `depcruise`: `0` violations across `81` modules (`111` deps); consumed in `-bl`, `-gw`, `-web`, `-desktop`, `-mobile`         |
| **ARC-018**      | `ARC`    | `Implemented (v0.1.0)` | `-gw/.dependency-cruiser.cjs`, `-gw/src/client/bl.client.ts`, `-bl/src/internal/guards/internal-token.guard.ts`, `docker-compose.yml`           | `depcruise`: `0` DB drivers in `-gw` (`39` modules); `-bl` isolated on `ffapp_internal` (`4100` refused from host)            |
| **TEC-001**      | `TEC`    | `Implemented (v0.1.0)` | All 8 repositories on `main`/`dev` with `README.md`, MIT `LICENSE`, `.gitignore`, `.env.example`, `docs/`, Conventional Commits                 | Verified across root + 7 submodules via `git status -sb` & `./run.sh validate-md`                                             |
| **TEC-002**      | `TEC`    | `Implemented (v0.1.0)` | `docker-compose.yml` (`name: linzer-ffapp`), `127.0.0.1` port bindings, `${VAR:-default}`, healthchecks, non-root Dockerfiles                   | Clean boot via `./run.sh start` (`9/9` healthy) + `./run.sh test` passes                                                      |
| **TEC-004**      | `TEC`    | `Implemented (v0.1.0)` | `-gw/src/modules/health/health.controller.ts`, `-bl/src/internal/controllers/system.controller.ts`, `env.schema.ts`                             | Live `/healthz` + `/readyz` (`200` / `503`); fail-fast Zod env unit tests pass in `-bl` & `-gw`                               |
| **TEC-012**      | `TEC`    | `Implemented (v0.3.0)` | `-gw` `HttpOnly` sessions, `-desktop` `safeStorage` + purge, `-shared/packages/core/src/stores/workspace-cache.ts`, `BroadcastChannel`          | Encrypted Desktop persistence, cross-tab theme/logout sync & Web/Mobile workspace cache store verified (`core.test.ts`)       |
| **TEC-013**      | `TEC`    | `Implemented (v0.3.0)` | `-bl/src/domain/items/{markdown.policy.ts,media.policy.ts,pdf.policy.ts}`, `tsvector` GIN FTS, `libphonenumber-js` SMS adapter                  | HTML/XSS sanitizer (`markdown.policy.ts`), FTS search, BlurHash/EXIF media policy & ISO-32000 PDF generator verified          |
| **TEC-024**      | `TEC`    | `Implemented (v0.1.0)` | `-shared/package.json` (`workspaces`), dual ESM+CJS `@ffapp/contracts`, standalone submodule CI checkouts                                       | Standalone `verify` & Docker image builds pass with `-shared` workspaces cleanly                                              |
| **TEC-025**      | `TEC`    | `Implemented (v0.1.0)` | `-deploy/Chart.yaml`, `values*.yaml`, 8 subcharts (`gw`, `bl`, `worker`, `web`, `infrastructure`, `observability`, `ai`, `rtc`), `gitops/`      | `./run.sh deploy-lint`: `helm lint --strict` (`0` failed) + `kubeconform` (`13/13` local-k3s, `23/23` prod + `1` CRD)         |

---

## 2. Partially Implemented Foundations (`33` IDs — `v0.1.0–v0.3.0 -> S4–S8`)

These requirements have live working foundations (code, schema, configuration, or tests) already present at `v0.3.0`, while remaining acceptance criteria are scheduled in the indicated stage:

| ID               | Status                    | Live at `v0.3.0` (Code & Tests)                                                                                                | Remaining Work & Target Stage                                                        |
| ---------------- | ------------------------- | ------------------------------------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------ |
| **FR-TEN-003**   | `Partial (v0.3.0 -> S6)`  | Live `/admin` console & `/api/v1/admin/{users,workspaces,audit-logs,audit-logs/verify}` routes guarded by `is_system_admin`    | Moderation queue & DLQ replay (`Stage 4`), live flag toggles & replay UI (`Stage 6`) |
| **FR-SUP-003**   | `Partial (v0.1.0 -> S4)`  | `SystemStatusDashboard` rendering live `/readyz` Gateway/BL/DB/Redis/MinIO checks across clients                               | Public `/status` route & incident notice management (`Stage 4`)                      |
| **FR-SUP-005**   | `Partial (v0.1.0 -> S4)`  | RFC 9457 HTTP error envelopes (`404`/`500`) + `maintenance_mode` flag stored & served in `/api/v1/config`                      | Branded client error/maintenance screens (`401`–`504`, `Stage 4`)                    |
| **NFR-SEC-005**  | `Partial (v0.3.0 -> S4)`  | Stage 3 HTML/XSS sanitization (`markdown.policy.ts`), MIME/byte checks (`media.policy.ts`), Zod DTOs & parameterized Drizzle   | SVG/magic-byte hardening & automated SSRF security test suite (`Stage 4`)            |
| **NFR-SEC-006**  | `Partial (v0.1.0 -> S4)`  | `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Referrer-Policy` in `infra/nginx/conf.d/` & Helmet                | Nonce/hash strict `Content-Security-Policy` & `HSTS` (`Stage 4`)                     |
| **NFR-SEC-008**  | `Partial (v0.1.0 -> S4)`  | `-mobile/plugins/withHardenedSecurity.ts` enforces iOS ATS & Android `cleartextTrafficPermitted="false"`                       | Release manifest prebuild verification in mobile CI (`Stage 4`)                      |
| **NFR-SEC-011**  | `Partial (v0.1.0 -> S8)`  | `-mobile/plugins/withHardenedSecurity.ts` sets `android:allowBackup="false"` (`mobile.test.ts`)                                | R8/ProGuard shrinking rules & WebView allowlist tests (`Stage 8`)                    |
| **NFR-SEC-012**  | `Partial (v0.3.0 -> S6)`  | Separate `ffapp`, `ffapp_app` & `ffapp_retention` roles (`01-init.sql`); `DELETE FROM audit_logs` denied on `ffapp_app`        | Encrypted `age` database backups & restore automation (`Stage 6`)                    |
| **NFR-PRV-001**  | `Partial (v0.1.0 -> S4)`  | `@ffapp/core/src/stores/consent.store.ts` default-off consent state wired in `-mobile`, zero pre-consent telemetry             | CMP opt-in/reject UI & Playwright pre-consent assertions (`Stage 4`)                 |
| **NFR-PRV-003**  | `Partial (v0.1.0 -> S6)`  | `nestjs-pino` log redaction paths (`authorization`, `cookie`, `*.password`, `*.secret`, `*.token`) in `-gw`/`-bl`              | OTel attribute & `rrweb` session-replay scrubbing tests (`Stage 6`)                  |
| **NFR-A11Y-001** | `Partial (v0.3.0 -> S6)`  | WCAG AA `>= 4.5:1` contrast, keyboard `Cmd/Ctrl+K` dialog landmarks in `WorkspaceHubPanel` & `allowFontScaling` in `-mobile`   | Automated Playwright + `axe-core` accessibility CI gate (`Stage 6`)                  |
| **NFR-PERF-003** | `Partial (v0.1.0 -> S6)`  | `PgBouncer` transaction pooling (`:6432`) & `statement_timeout = '10s'` on `ffapp_app` (`01-init.sql`)                         | Nginx Brotli/Gzip, immutable `Cache-Control` & Redis cache busting (`Stage 6`)       |
| **NFR-REL-001**  | `Partial (v0.1.0 -> S4)`  | `app.enableShutdownHooks()` graceful draining configured in `-gw` and `-bl`                                                    | Durable DLQ replay worker & distributed cron locks (`Stage 4`)                       |
| **NFR-REL-004**  | `Partial (v0.2.0 -> S4)`  | `/api/v1` namespacing, OpenAPI `3.1.0` (`68` paths) client, additive `0002`–`0003` migrations                                  | Automated forward minor-version compatibility matrix tests (`Stage 4`)               |
| **NFR-OBS-001**  | `Partial (v0.1.0 -> S6)`  | `RequestIdInterceptor` propagates `x-request-id` & `traceparent` (`-gw` -> `-bl`) + `--profile observability` stack            | OTel trace exporter SDK & Prometheus SLO dashboards/alerts (`Stage 6`)               |
| **NFR-OBS-002**  | `Partial (v0.1.0 -> S6)`  | `nestjs-pino` structured JSON logs in `-gw` & `-bl` with request context                                                       | Crash symbolication source-map/dSYM/R8 archive pipeline (`Stage 6`)                  |
| **ARC-002**      | `Partial (v0.2.0 -> S5)`  | Stage 2–3 Auth/Email/SMS/OIDC/Queue/Crypto/Storage/Malware adapters wired in `-bl` alongside port interfaces (`depcruise` `0`) | Remaining Stripe/StoreKit/Play billing & AI providers (`Stage 5–7`)                  |
| **ARC-008**      | `Partial (v0.1.0 -> S4)`  | Unified `@ffapp/core` default-off consent store live across `@ffapp/core` and `-mobile`                                        | Backend consent audit sync, CMP UI & ad SSV gating (`Stage 4–5`)                     |
| **ARC-009**      | `Partial (v0.3.0 -> S4)`  | Live BullMQ `exports`, `media-scan` & `imports` Redis workers running in `-bl` (`export-worker` + `stage3-workers`)            | Outbound webhook retry workers & persistent DLQ replay console (`Stage 4`)           |
| **ARC-014**      | `Partial (v0.1.0 -> S4)`  | Next.js 15 App Router SSR (`output: 'standalone'`, `/`, `/hub/[slug]`, `/admin`, `/account-deletion`) live in `-web`           | `generateMetadata` JSON-LD & PWA Service Worker (`Stage 4`)                          |
| **ARC-016**      | `Partial (v0.1.0 -> S6)`  | Live `GET /api/v1/config` served from `feature_flags` & `legal_documents` tables (`-bl` -> `-gw`)                              | Redis cache layer, percentage rollouts & force-update gate (`Stage 6`)               |
| **TEC-003**      | `Partial (v0.2.0 -> S5)`  | Idempotent 6-persona seed + Mock OIDC PKCE, Mailpit SMTP, dev SMS OTP & deterministic MalwareScanner adapters live             | Push dev sink & Stripe/store billing webhook simulator (`Stage 4–5`)                 |
| **TEC-005**      | `Partial (v0.2.0 -> S4)`  | `/api/v1` prefix, Stage 2–3 `-bl -> -gw` RFC 9457 error/`Retry-After` preservation & additive SQL migrations (`0002`–`0003`)   | `Deprecation`/`Sunset` headers & multi-step rollback CI (`Stage 4`)                  |
| **TEC-006**      | `Partial (v0.2.0 -> S6)`  | `.github/workflows/ci.yml` across all 8 repos + Stage 2 `security` job (Gitleaks + Trivy + Dependabot)                         | Playwright browser E2E, Lighthouse CWV & `axe-core` gates (`Stage 4–6`)              |
| **TEC-007**      | `Partial (v0.2.0 -> S4)`  | Live active Ed25519 `/.well-known/jwks.json` & RFC 9116 `/.well-known/security.txt` served from `-gw`                          | `/robots.txt`, `/sitemap.xml` & `/manifest.webmanifest` (`Stage 4`)                  |
| **TEC-009**      | `Partial (v0.2.0 -> S4)`  | Live `mailpit` transactional email capture wired to `-bl` verification, password reset & alert SMTP delivery                   | `SPF`/`DKIM`/`DMARC` docs, bounce suppression & RFC 8058 headers (`Stage 4`)         |
| **TEC-010**      | `Partial (v0.1.0 -> S8)`  | `-mobile/plugins/withHardenedSecurity.ts` injects `PrivacyInfo.xcprivacy` & iOS encryption/tracking plist keys                 | App Privacy / Data Safety inventory tables & review notes (`Stage 8`)                |
| **TEC-011**      | `Partial (v0.1.0 -> S8)`  | `-mobile/plugins/withHardenedSecurity.ts` sets `android:allowBackup="false"`                                                   | R8 rules, foreground services & CallKit/WidgetKit targets (`Stage 8`)                |
| **TEC-014**      | `Partial (v0.1.0 -> S6)`  | `nginx:1.27-alpine` HTTPS `:8443`, security headers, unbuffered `/api/` & `/ws` + `crs-setup.conf` scaffold                    | `owasp/modsecurity-crs:4-nginx-alpine` WAF blocking & Brotli/Gzip (`Stage 6`)        |
| **TEC-016**      | `Partial (v0.1.0 -> S8)`  | `-mobile/plugins/withHardenedSecurity.ts` configures iOS ATS & `network_security_config.xml` (`cleartext: false`)              | Prebuild & iOS release ATS CI verification (`Stage 4`/`8`)                           |
| **TEC-021**      | `Partial (v0.1.0 -> S8)`  | `-desktop` Zod-validated IPC channels for `dialog`, `notify`, `updater`, `deeplink` (`src/preload/channels.ts`)                | Live Electron auto-update feed, WebOTP & Expo native bindings (`Stage 8`)            |
| **TEC-022**      | `Partial (v0.1.0 -> S7A)` | `pgvector` container image + `CREATE EXTENSION vector` in `infra/postgres/init/01-init.sql`                                    | `VECTOR(768)` HNSW tables & Reciprocal Rank Fusion RAG (`Stage 7A`)                  |
| **TEC-023**      | `Partial (v0.1.0 -> S8)`  | `PostGIS` installed (`postgresql-17-postgis-3`) + `CREATE EXTENSION postgis` in `01-init.sql`                                  | MapLibre spatial queries, `.ics`/RRULE, QR & Whisper STT (`Stage 8`)                 |

---

## 3. Planned Requirements by Stage (`77` IDs — `S4` through `S8`)

All remaining requirements below are `100%` specified in `docs/requirements/` and designed in [`docs/design/`](../design/README.md), scheduled across Stages 4–8 in [roadmap.md](../plans/roadmap.md) (`0` Stage 3 items remain):

| ID               | Category | Priority | Status          | Target Stage & Multi-Stage Notes                                    |
| ---------------- | -------- | -------- | --------------- | ------------------------------------------------------------------- |
| **FR-AUTH-005**  | `FR`     | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — Mobile biometric / PIN app lock                |
| **FR-AUTH-008**  | `FR`     | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — Native OS credential AutoFill & OTP read       |
| **FR-AUTH-010**  | `FR`     | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — Sign in with Apple iOS parity                  |
| **FR-COMP-001**  | `FR`     | `Must`   | `Planned (S4)`  | Stage 4 (`v0.4.0`) — Equal-weight opt-in cookie consent banner      |
| **FR-COMP-002**  | `FR`     | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — Mobile iOS ATT prompt & Android `AD_ID`        |
| **FR-COMP-003**  | `FR`     | `Must`   | `Planned (S4)`  | Stage 4 (`v0.4.0`) — Pre-signup & public Privacy/ToS routes         |
| **FR-COMP-004**  | `FR`     | `Should` | `Planned (S4)`  | Stage 4 (`v0.4.0`) — Age gating (COPPA/GDPR-K) & legal imprint      |
| **FR-COMP-005**  | `FR`     | `Must`   | `Planned (S4)`  | Stage 4 (`v0.4.0`) — In-app OSS licenses & SBOM screen              |
| **FR-COMP-006**  | `FR`     | `Must`   | `Planned (S4)`  | Stage 4 (`v0.4.0`) — Legal version tracking & re-acceptance         |
| **FR-COMP-007**  | `FR`     | `Should` | `Planned (S4)`  | Stage 4 (`v0.4.0`) — Just-in-time permission rationale UX           |
| **FR-COMP-008**  | `FR`     | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — Universal/App Links & deferred attribution     |
| **FR-BILL-001**  | `FR`     | `Should` | `Planned (S5)`  | Stage 5 (`v0.5.0`) — Stripe Test / StoreKit / Play adapters         |
| **FR-BILL-002**  | `FR`     | `Should` | `Planned (S5)`  | Stage 5 (`v0.5.0`) — Authoritative receipts & cross-app sync        |
| **FR-BILL-003**  | `FR`     | `Should` | `Planned (S5)`  | Stage 5 (`v0.5.0`); native mobile manage sheet polished in S8       |
| **FR-BILL-004**  | `FR`     | `Should` | `Planned (S5)`  | Stage 5 (`v0.5.0`) — Transparent pricing, VAT/tax & refund copy     |
| **FR-BILL-005**  | `FR`     | `Should` | `Planned (S5)`  | Stage 5 (`v0.5.0`) — Promo coupons, offer codes & referrals         |
| **FR-BILL-006**  | `FR`     | `Should` | `Planned (S5)`  | Stage 5 (`v0.5.0`) — Grace periods, dunning & account hold UX       |
| **FR-BILL-007**  | `FR`     | `Should` | `Planned (S5)`  | Stage 5 (`v0.5.0`) — Extensible tier quota engine (`80%`/`100%`)    |
| **FR-BILL-008**  | `FR`     | `Should` | `Planned (S5)`  | Stage 5 (`v0.5.0`) — 48h trial expiry reminders & lifecycle drip    |
| **FR-BILL-009**  | `FR`     | `Should` | `Planned (S5)`  | Stage 5 (`v0.5.0`) — Refund, dispute & Family Sharing revocation    |
| **FR-BILL-010**  | `FR`     | `Should` | `Planned (S5)`  | Stage 5 (`v0.5.0`) — Dynamic catalog SKUs & localized pricing       |
| **FR-BILL-011**  | `FR`     | `Could`  | `Planned (S5)`  | Stage 5 (`v0.5.0`) test ad units; mobile CMP binding in S8          |
| **FR-BILL-012**  | `FR`     | `Could`  | `Planned (S5)`  | Stage 5 (`v0.5.0`) — Rewarded SSV, fixed bounds & ad-free Pro       |
| **FR-NOTF-001**  | `FR`     | `Must`   | `Planned (S4)`  | Stage 4 (`v0.4.0`) — Push token lifecycle & Web Push (VAPID)        |
| **FR-NOTF-002**  | `FR`     | `Must`   | `Planned (S4)`  | Stage 4 (`v0.4.0`) — In-app notification inbox & unread badges      |
| **FR-NOTF-003**  | `FR`     | `Must`   | `Planned (S4)`  | Stage 4 (`v0.4.0`) — Channel fallback, DND & RFC 8058 unsubscribe   |
| **FR-NOTF-004**  | `FR`     | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — Live APNs & FCM mobile provider bindings       |
| **FR-UX-009**    | `FR`     | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — Native Share Sheets, Targets & Shortcuts       |
| **FR-UX-013**    | `FR`     | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — Geolocation, PostGIS radius search & maps      |
| **FR-UX-014**    | `FR`     | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — RFC 5545 `.ics` export, RRULE & reminders      |
| **FR-UX-015**    | `FR`     | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — WidgetKit, Android Glance & rich push actions  |
| **FR-UX-018**    | `FR`     | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — QR generation & native camera scanner          |
| **FR-UX-022**    | `FR`     | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — Adaptive HLS/DASH playback, PiP & lock media   |
| **FR-UX-025**    | `FR`     | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — Platform-native haptic feedback patterns       |
| **FR-UX-026**    | `FR`     | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — Voice dictation & local Whisper STT            |
| **FR-UX-028**    | `FR`     | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — Mobile nav stack & draft state restoration     |
| **FR-RTC-001**   | `FR`     | `Could`  | `Planned (S7B)` | Stage 7B (`v1.1.0`) — Pre-call device lobby & audio fallback        |
| **FR-RTC-002**   | `FR`     | `Could`  | `Planned (S7B)` | Stage 7B (`v1.1.0`) Web/Desktop in-call; mobile screen-share S8     |
| **FR-RTC-003**   | `FR`     | `Could`  | `Planned (S7B)` | Stage 7B (`v1.1.0`) — Multi-party SFU rooms & ICE restart           |
| **FR-RTC-004**   | `FR`     | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — iOS CallKit/PushKit & Android Call UI          |
| **FR-RTC-005**   | `FR`     | `Could`  | `Planned (S7B)` | Stage 7B (`v1.1.0`) — Call recording consent & active banner        |
| **FR-AI-001**    | `FR`     | `Should` | `Planned (S7A)` | Stage 7A (`v1.1.0`) — EU AI Act Art. 50 disclosure & provenance     |
| **FR-AI-002**    | `FR`     | `Should` | `Planned (S7A)` | Stage 7A (`v1.1.0`) — Inference subprocessor disclosure & purge     |
| **FR-AI-003**    | `FR`     | `Should` | `Planned (S7A)` | Stage 7A (`v1.1.0`) — HITL approval gate for AI write tool calls    |
| **FR-AI-004**    | `FR`     | `Should` | `Planned (S7A)` | Stage 7A (`v1.1.0`) — Tenant/ACL RAG citations & floor refusal      |
| **FR-AI-005**    | `FR`     | `Should` | `Planned (S7A)` | Stage 7A (`v1.1.0`) — SSE token streaming, stop/regen & feedback    |
| **FR-AI-006**    | `FR`     | `Should` | `Planned (S7A)` | Stage 7A (`v1.1.0`) — AI token/rate meters on `FR-BILL-007`         |
| **FR-TEN-004**   | `FR`     | `Must`   | `Planned (S4)`  | Stage 4 (`v0.4.0`) — Scoped API keys & HMAC outbound webhooks       |
| **FR-SUP-001**   | `FR`     | `Must`   | `Planned (S4)`  | Stage 4 (`v0.4.0`) — UGC reporting, user blocking & mod queue       |
| **FR-SUP-002**   | `FR`     | `Must`   | `Planned (S4)`  | Stage 4 (`v0.4.0`) — In-app support/bug tickets with trace context  |
| **FR-SUP-004**   | `FR`     | `Must`   | `Planned (S4)`  | Stage 4 (`v0.4.0`) — Searchable help center & FAQ knowledge base    |
| **FR-SUP-006**   | `FR`     | `Must`   | `Planned (S6)`  | Stage 6 (`v1.0.0`) — Backend-driven minimum client force-update     |
| **FR-SUP-007**   | `FR`     | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — Throttled SKStoreReview / Play In-App Review   |
| **FR-SUP-008**   | `FR`     | `Must`   | `Planned (S4)`  | Stage 4 (`v0.4.0`) — Non-disruptive Web Service Worker reload toast |
| **FR-SUP-009**   | `FR`     | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — Signed Desktop update feed & prompt            |
| **NFR-SEC-013**  | `NFR`    | `Must`   | `Planned (S4)`  | Stage 4 (`v0.4.0`) — Inbound webhook HMAC verification & dedup      |
| **NFR-SEC-014**  | `NFR`    | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — Mobile switcher blur & Android `FLAG_SECURE`   |
| **NFR-SEC-015**  | `NFR`    | `Should` | `Planned (S7A)` | Stage 7A (`v1.1.0`) — AI prompt-injection & output safety suite     |
| **NFR-SEC-016**  | `NFR`    | `Should` | `Planned (S4)`  | Stage 4 (`v0.4.0`) — `AttestationProvider` (Turnstile/App Attest)   |
| **NFR-PRV-002**  | `NFR`    | `Should` | `Planned (S7A)` | Stage 7A (`v1.1.0`) — PII redaction & zero third-party AI training  |
| **NFR-PRV-004**  | `NFR`    | `Must`   | `Planned (S6)`  | Stage 6 (`v1.0.0`) — Scheduled TTL purge & `ffapp_retention` drops  |
| **NFR-PERF-001** | `NFR`    | `Should` | `Planned (S6)`  | Stage 6 (`v1.0.0`) — Web CWV Lighthouse CI, virtual list & RSS      |
| **NFR-PERF-004** | `NFR`    | `Could`  | `Planned (S7B)` | Stage 7B (`v1.1.0`) — WebRTC `getStats()` QoS & adaptive bitrate    |
| **NFR-REL-002**  | `NFR`    | `Must`   | `Planned (S6)`  | Stage 6 (`v1.0.0`) — Outbound timeouts, jittered backoff & breakers |
| **NFR-REL-003**  | `NFR`    | `Must`   | `Planned (S6)`  | Stage 6 (`v1.0.0`) — Encrypted backups & `< 60s` restore drill      |
| **NFR-REL-005**  | `NFR`    | `Should` | `Planned (S6)`  | Stage 6 (`v1.0.0`) — ModSecurity OWASP CRS WAF & DDoS flood tests   |
| **NFR-OBS-003**  | `NFR`    | `Should` | `Planned (S6)`  | Stage 6 (`v1.0.0`) — Product analytics taxonomy, masked replay      |
| **NFR-OBS-004**  | `NFR`    | `Should` | `Planned (S7A)` | Stage 7A (`v1.1.0`) — AI retrieval `Recall@k`/MRR & safety CI evals |
| **ARC-007**      | `ARC`    | `Should` | `Planned (S5)`  | Stage 5 (`v0.5.0`) — Unified cross-platform entitlement state       |
| **ARC-012**      | `ARC`    | `Could`  | `Planned (S7B)` | Stage 7B (`v1.1.0`) — WebRTC signaling, `coturn` & LiveKit SFU      |
| **ARC-013**      | `ARC`    | `Should` | `Planned (S7A)` | Stage 7A (`v1.1.0`) — Tenant-isolated AI/RAG & tool-call firewall   |
| **TEC-008**      | `TEC`    | `Should` | `Planned (S4)`  | Stage 4 (`v0.4.0`) — Next.js `generateMetadata`, JSON-LD & SW       |
| **TEC-015**      | `TEC`    | `Must`   | `Planned (S6)`  | Incremental: `rotate-jwks` runbook S4 -> encrypted backup S6        |
| **TEC-017**      | `TEC`    | `Must`   | `Planned (S6)`  | Stage 6 (`v1.0.0`) — Crash symbolication maps/dSYM/R8 pipeline      |
| **TEC-018**      | `TEC`    | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — TestFlight & Google Play CI release templates  |
| **TEC-019**      | `TEC`    | `Could`  | `Planned (S8)`  | Incremental: `/ads.txt` S5 -> Apple AASA & `assetlinks.json` S8     |
| **TEC-020**      | `TEC`    | `Could`  | `Planned (S8)`  | Stage 8 (`v1.2.0`) — ASO metadata & dev cert renewal checklist      |

---

## 4. Maintenance Rule (Per-Stage Exit Gate)

At the close of every roadmap stage (`S4`–`S8`), update **both**:

1. The `Status` column in [functional-requirements.md](./functional-requirements.md), [non-functional-requirements.md](./non-functional-requirements.md), and [architectural-technical-requirements.md](./architectural-technical-requirements.md).
2. This tracker (`docs/requirements/implementation-status.md`) alongside the stage verification report in [`docs/design/`](../design/README.md).
