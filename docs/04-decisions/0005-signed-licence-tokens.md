# ADR-0005: Ed25519-signed licence tokens and a server-recorded trial

Status: Proposed (Q3 answered: Cloudflare Workers + D1; still needs Q5, Q14). Revised after plan-review round 1: see LICENSING.md v0.2

**Context:** Avra wants the app unusable after 72 hours without a key, and "not hackable".
No offline app can be made uncrackable; see docs/03-licensing/LICENSING.md §1.
**Decision:** the trial start is recorded in the Keychain, in a mirror file and on the
server (a signed trial token). Keys activate against our server, which returns
device-bound Ed25519-signed tokens that the app verifies offline. Every token carries
`typ` + `kid`. New keys (under 14 days) get 14-day tokens and daily refresh so refunds
stick; older keys refresh every 30 days with a generous offline grace period. A
Team-ID-pinned self-check and scattered checks. Updates stay public (gating protects nothing).
**Alternatives:** an offline-only key check (easily keygen'd or shared); the payment
provider's licence API only (no offline tokens); heavy obfuscation (crashes, antivirus false
alarms, little gain).
**Consequences:** a tiny server to run ($0 on the Cloudflare free tier). Paying users get a banner after 60 days
offline; whether an activated key ever locks offline is Q14 (recommended: never).
