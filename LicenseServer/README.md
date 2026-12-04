# LicenseServer

The tiny licence service: Cloudflare Workers + D1 (Q3). It handles trial records,
activation and deactivation, token refresh, and the merchant-of-record payment webhook.
Design: `docs/03-licensing/LICENSING.md` §5–§6. Owner: backend-engineer. Built in M5.

Local secrets (`SIGNING_KEY`, `WEBHOOK_SECRET`, `HASH_PEPPER`) go in `.dev.vars`, which is
git-ignored. `.env.example` at the repo root lists them.

**Never here:** secrets in code or git, an admin endpoint (refunds run as a
`wrangler d1 execute` script), raw keys or emails in the database (HMAC with the pepper), or
request bodies in logs.
