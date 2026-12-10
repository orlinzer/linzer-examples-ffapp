# Store Review Notes, App Privacy & Play Data Safety Inventory (`TEC-010`)

This document provides the complete reviewer-ready metadata inventory for Apple App Store Connect (App Privacy), Google Play Console (Data Safety), IARC age rating declarations, and App Review test instructions for **Linzer Hub** (`com.linzerhub.app`).

---

## 1. Apple App Privacy Nutrition Label Inventory (`PrivacyInfo.xcprivacy`)

- **Required Reason APIs Declared (`NSPrivacyAccessedAPITypes`):**
  - `NSPrivacyAccessedAPICategoryUserDefaults` (`CA92.1`) — App preferences & local theme state
  - `NSPrivacyAccessedAPICategoryFileTimestamp` (`C617.1`) — Draft/attachment cache metadata
  - `NSPrivacyAccessedAPICategoryDiskSpace` (`E174.1`) — Offline queue quota verification
- **Data Linked to User:**
  - Contact Info (Email address, optional verified phone) — Account authentication & workspace invites
  - User Content (Workspace notes, markdown docs, media uploads) — Core workspace collaboration
  - Diagnostics (Crash logs & PII-scrubbed session telemetry — consent-gated)
- **Tracking (`NSPrivacyTracking`):** `false` by default (`FR-COMP-002` / `NFR-PRV-001`; gated strictly behind App Tracking Transparency opt-in).

---

## 2. Google Play Data Safety & IARC Inventory

| Data Category        | Collected | Shared | Purpose                         | Ephemeral / User Deletable  |
| -------------------- | --------- | ------ | ------------------------------- | --------------------------- |
| Account Info (Email) | Yes       | No     | App functionality & security    | Yes (`/account-deletion`)   |
| User Files & Media   | Yes       | No     | Core collaboration (EXIF strip) | Yes (`DELETE /items/:id`)   |
| Coarse/Precise Geo   | Optional  | No     | Optional spatial item tags      | User-triggered only         |
| Audio / Microphone   | Optional  | No     | Live WebRTC & voice dictation   | Explicit runtime permission |
| Diagnostics          | Optional  | No     | Consent-gated crash / QoS logs  | Consent banner opt-out      |

- **IARC Age Questionnaire:** Target audience `13+` / `16+` (COPPA/GDPR-K enforced on registration via `MIN_AGE_COPPA=13`, `MIN_AGE_GDPR_K=16`); non-personalized ad fallback enforced when under threshold (`FR-COMP-003`).

---

## 3. Store Reviewer Test Instructions

1. **Demo Credentials:** Use seeded Pro persona `pro@linzerhub.local` / `Password123!` or Free persona `free@linzerhub.local` / `Password123!` (passwordless Guest Mode is also enabled).
2. **2FA / MFA:** TOTP recovery codes and WebAuthn passkeys can be tested via Account & Security without external SMS gateways.
3. **WebRTC & Recording Consent:** Microphone/Camera prompts appear just-in-time on call join (`FR-RTC-001`); call recording requires explicit consent (`FR-RTC-005`).
4. **Account Deletion:** In-app `Delete Account` and public web `/account-deletion` execute full account deletion parity (`FR-ACCT-004`).
