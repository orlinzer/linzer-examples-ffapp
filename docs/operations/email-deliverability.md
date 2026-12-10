# Email Deliverability & One-Click Unsubscribe (`TEC-009`)

Linzer Hub implements RFC 8058 one-click unsubscribe headers, bounce suppression, and DNS authentication templates.

## 1. Recommended DNS Records (Production Domain)

- **SPF (`TXT @`):** `v=spf1 include:_spf.linzerhub.example -all`
- **DKIM (`TXT selector1._domainkey`):** `v=DKIM1; k=rsa; p=<PUBLIC_DKIM_KEY>`
- **DMARC (`TXT _dmarc`):** `v=DMARC1; p=quarantine; rua=mailto:dmarc@linzerhub.example; pct=100; adkim=s; aspf=s`

## 2. Verified Application Controls

- Outbound notification emails include `List-Unsubscribe: <.../api/v1/unsubscribe/:token>` and `List-Unsubscribe-Post: List-Unsubscribe=One-Click`.
- `POST /api/v1/unsubscribe/:token` disables `marketing` notifications without requiring authentication.
- `POST /api/v1/webhooks/email-bounce` verifies HMAC-SHA256 webhook signatures (`x-webhook-signature`), deduplicates `event_id` in `processed_webhook_events`, and records hard-bounced addresses in `email_suppressions` so subsequent non-security email sends are skipped cleanly.
