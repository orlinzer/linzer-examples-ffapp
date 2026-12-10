# Stage 5 Verification Report (`v0.5.0` Monetization, Quotas & Optional Ad-Policy Reference Flows)

This document records all automated build, boundary, unit/integration test, live Docker Compose end-to-end, database security, and memory verification results for **Stage 5 (`v0.5.0`)** across **Linzer Examples Full Featured Application** (**Linzer Hub**).

---

## 1. Automated Repository Test & Boundary Matrix (`./run.sh test`)

Executed `npm run verify` across all 6 TypeScript repositories (`6` builds/typechecks, `3` `dependency-cruiser` structural checks, and `21` Vitest suites totaling `77` passing tests):

| Repository                          | Structural / Boundary Check                                                              | Build / Typecheck                                                                 | Unit / Integration Tests                                                                                       | Status |
| ----------------------------------- | ---------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------- | ------ |
| **`linzer-examples-ffapp-shared`**  | `depcruise`: `0` violations (`105` modules, `199` deps across Layers 0–3)                | `tsc` build + `--noEmit` across all 5 `@ffapp/*` packages                         | `5` files, `25 / 25` tests (`contracts` 7, `contrast` 3, `api-client` 2, `core` 8, `ui-web` 5)                 | `Pass` |
| **`linzer-examples-ffapp-bl`**      | `depcruise`: `0` Hexagonal violations (`79` modules, `198` deps; pure domain/ports TS)   | `tsc -p tsconfig.build.json` + `tsc --noEmit`                                     | `7` files, `31 / 31` tests (`env` 3, `domain` 3, `internal-guard` 3, `auth` 8, `stage3` 5, `stage4` 5, `s5` 4) | `Pass` |
| **`linzer-examples-ffapp-gw`**      | `depcruise`: `0` DB-driver violations (`43` modules, `121` deps; zero `pg`/`drizzle`)    | `tsc` + `--noEmit` + `openapi.json` (`3.1.0`, `116` paths)                        | `6` files, `15 / 15` tests (`env` 2, `gw` 2, `auth-edge` 3, `workspace-edge` 2, `stage4-edge` 3, `stage5` 3)   | `Pass` |
| **`linzer-examples-ffapp-desktop`** | Electron `safeStorage`, `NFR-SEC-017` locked `BrowserWindow`, 7-channel IPC & Stage 5 UI | `tsc --noEmit` + `electron-vite build` (main `5.48 kB`, renderer `1,041.52 kB`)   | `1` file, `3 / 3` security tests (`security.test.ts`)                                                          | `Pass` |
| **`linzer-examples-ffapp-mobile`**  | Hardened iOS ATS / Android NSC, `createEntitlementStore`, `shouldRenderAds`, test AdMob  | `tsc --noEmit`                                                                    | `1` file, `2 / 2` tests (`mobile.test.ts`)                                                                     | `Pass` |
| **`linzer-examples-ffapp-web`**     | Nonce CSP middleware, SSR `/billing`, `BillingMonetizationPanel`, `/privacy`..`/status`  | `tsc --noEmit` + `next build` (`/` `167 kB`, `/billing` + `15` routes/middleware) | `1` file, `1 / 1` test (`web.test.tsx`)                                                                        | `Pass` |

---

## 2. Live Docker Compose, Security & End-to-End Integration Checks

### 2.1 Migrations, Idempotent Seed & Role Immutability

- **All `9` `base` containers healthy:** `nginx`, `postgres`, `pgbouncer`, `redis`, `minio`, `mailpit`, `bl`, `gw`, and `web`.
- **Sequential Migrations (`./run.sh seed` run twice):**
  - Run 1 applied `0005_stage5_monetization_quotas.sql` (`usage_meters`, `promo_codes`, `referral_attributions`, `ad_ssv_rewards`, plus `billing_plans.provider_refs`, `workspace_subscriptions.provider_sub_id`, and `trial_reminder_sent_at`), enabled `billing_enabled` & `ads_reference_enabled`, seeded `LAUNCH20`/`PRO50` promos, and reported `Seed complete: 6 personas and 2 workspaces verified idempotently.`
  - Run 2 skipped `0001`–`0005` cleanly and verified idempotent seed completion.
- **Database Role Immutability (`FR-TEN-002`, `NFR-SEC-012`):** Executing `DELETE FROM audit_logs;` as `ffapp_app` returned `ERROR: permission denied for table audit_logs`.

### 2.2 Live Stage 5 End-to-End Assertions (`https://localhost:8443`)

| Capability Verified Over Live TLS Proxy (`nginx` -> `gw`/`web` -> `bl`)                       | Route / Flow                                                                                            | Verified Result                                                                                                         |
| --------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------- |
| **Meta, `/billing`, `/ads.txt` & `/app-ads.txt` (`TEC-019`)**                                 | `GET /api/v1/meta`, `GET /billing`, `GET /ads.txt`, `GET /app-ads.txt`                                  | `version: "0.5.0"`, `stage: "stage-5"`, `/billing` `200`; `/ads.txt` & `/app-ads.txt` serve `200 text/plain`            |
| **Dynamic Catalog, VAT, Promo & Referral Attribution (`FR-BILL-004/005/010`)**                | `GET /billing/catalog?currency=EUR&country=DE`, `POST .../billing/preview`, `POST /referrals/attribute` | `EUR` catalog (`19%` VAT), `LAUNCH20` (`20%`) preview totals `1314` cents; referral attributed idempotently to Pro user |
| **Quota 80% Warning & 100% Hard Block (`FR-BILL-007`)**                                       | `POST /dev/simulators/billing-event`, `POST /workspaces/:wid/items`                                     | `40/50` flags `warning_80: true`; `50/50` blocks `POST .../items` with RFC 9457 `402 QUOTA_EXCEEDED`                    |
| **Checkout, Instant Ad Suppression, Portal & Restore (`FR-BILL-001/002/003`, `ARC-007/008`)** | `POST .../checkout`, `GET /ads/config`, `POST .../items`, `POST .../portal`, `POST .../restore`         | Upgrade sets `active`/`ad_free: true`, `/ads/config` switches `ads_enabled: false`, item creation unblocks `201`        |
| **Webhook State Machine, Dedup & Revocation (`FR-BILL-006/009`)**                             | Signed `POST /api/v1/webhooks/stripe`                                                                   | `renewal_failed` -> `grace_period` (replay `deduplicated: true`) -> `on_hold` -> `active` -> `refund` `revoked` & free  |
| **48h Trial Expiration Reminder Drip (`FR-BILL-008`)**                                        | `start_trial_expiring` + `run_trial_reminders` -> Mailpit API                                           | Dispatches `[Linzer Hub] Your trial for Starter Team Ops ends within 48 hours` to Mailpit once; second run notifies `0` |
| **Ad Policy Consent/COPPA & Rewarded SSV (`FR-BILL-011/012`)**                                | `GET /api/v1/ads/config`, `POST /api/v1/ads/ssv`                                                        | Underage & non-consented requests enforce `personalized: false`; bad SSV returns `401`, valid credits once then dedups  |

### 2.3 Live Memory Budget Audit (`./run.sh verify-ram`, `NFR-PERF-002`)

| Container                  |   Live RSS Usage |                Compose Hard Limit |
| -------------------------- | ---------------: | --------------------------------: |
| `linzer-ffapp-bl-1`        |      `65.19 MiB` |                         `384 MiB` |
| `linzer-ffapp-postgres-1`  |      `57.21 MiB` |                         `448 MiB` |
| `linzer-ffapp-web-1`       |      `55.86 MiB` |                         `320 MiB` |
| `linzer-ffapp-gw-1`        |      `50.09 MiB` |                         `256 MiB` |
| `linzer-ffapp-minio-1`     |      `46.95 MiB` |                         `224 MiB` |
| `linzer-ffapp-mailpit-1`   |      `22.37 MiB` |                          `64 MiB` |
| `linzer-ffapp-nginx-1`     |      `18.64 MiB` |                          `96 MiB` |
| `linzer-ffapp-redis-1`     |       `6.86 MiB` |                          `96 MiB` |
| `linzer-ffapp-pgbouncer-1` |       `3.22 MiB` |                          `64 MiB` |
| **Total Live `base` RSS**  | **`326.39 MiB`** | **`2,048 MiB` (`1,952 MiB` sum)** |

---

## 3. Stage 5 Requirement Exit Gate (`v0.5.0`)

All **177** implementation requirements are tracked individually in [implementation-status.md](../requirements/implementation-status.md) and inside each specification suite in [`docs/requirements/`](../requirements/README.md):

- **Baseline `v0.1.0`–`v0.4.0` Implemented (`97` requirements):** `14` at `v0.1.0` + `24` at `v0.2.0` + `29` at `v0.3.0` + `30` at `v0.4.0`.
- **Newly Completed in Stage 5 (`15` requirements — `Implemented (v0.5.0)`):**
  - `FR-BILL-001`, `FR-BILL-002`, `FR-BILL-003`, `FR-BILL-004`, `FR-BILL-005`, `FR-BILL-006`, `FR-BILL-007`, `FR-BILL-008`, `FR-BILL-009`, `FR-BILL-010`, `FR-BILL-011`, `FR-BILL-012`
  - `ARC-007`, `ARC-008`
  - `TEC-003`
- **Updated Partial Foundations (`2` requirements):** `ARC-002` (`Partial (v0.5.0 -> S7A)`) and `TEC-019` (`Partial (v0.5.0 -> S8)`).
- **Cumulative Status (`177` Total):** **`112` Implemented**, **`20` Partial (`S6`–`S8`)**, **`45` Planned (`S6`–`S8`)**, **`0` remaining `S5` items**. Cleared to proceed to **Stage 6 (`v1.0.0` — Observability, Resilience & Production Ops)**.
