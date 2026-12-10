# Commercial Launch Checklist & ASO Blueprints (`TEC-020`)

Versioned store-launch blueprints and credential renewal tracking checklists for transitioning **Linzer Hub** (`v1.2.0`) from `$0` local/sandbox validation into commercial distribution when budget is approved.

---

## 1. App Store Optimization (ASO) Metadata Templates

### 1.1 English (`en-US`)

- **App Name:** `Linzer Hub — Team Ops & AI`
- **Subtitle:** `Secure Workspaces, RAG & Calls`
- **Promotional Text:** `Multi-tenant workspaces, local-first offline sync, privacy-preserving AI citations, and WebRTC collaboration built with transparent GDPR controls.`
- **Keywords:** `workspace,notes,rag,webrtc,collaboration,privacy,encryption,offline,team,tasks`

### 1.2 Hebrew (`he-IL`, RTL)

- **App Name:** `לינזר האב — מרחבי עבודה ו-AI`
- **Subtitle:** `שיתוף צוותי, RAG ושיחות WebRTC`
- **Promotional Text:** `מרחבי עבודה מאובטחים, סנכרון לא-מקוון, עוזר AI מבוסס מסמכים וחדרי וידאו עם שליטה מלאה בפרטיות.`

---

## 2. Commercial Account, Certificate & Signing-Key Renewal Schedule

| Credential / Account                     | Provider / Cost        | Rotation Cadence | Automated CI Secret Name      |
| ---------------------------------------- | ---------------------- | ---------------- | ----------------------------- |
| Apple Developer Program Enrollment       | Apple (`$99/year`)     | Annual           | `APPLE_TEAM_ID`               |
| App Store Connect API Key (`.p8`)        | Apple                  | Annual           | `APPLE_API_KEY_ID`            |
| APNs Auth Key (`.p8`) & Push Kit Cert    | Apple                  | Non-expiring/1yr | `APNS_AUTH_KEY_P8`            |
| Google Play Console Registration         | Google (`$25 once`)    | Perpetual        | `PLAY_SERVICE_ACCOUNT_JSON`   |
| Android Upload Keystore (`.jks`)         | Google Play App Sign   | 25-year validity | `ANDROID_UPLOAD_KEYSTORE_B64` |
| Desktop Code Signing / Ed25519 Release   | Apple Notarize / WinEV | 1–3 years        | `DESKTOP_UPDATE_SIGNING_KEY`  |
| Backend Ed25519 JWT Signing Key (`JWKS`) | Internal `-bl`         | 90 days / break  | `scripts/rotate-jwks.sh`      |
