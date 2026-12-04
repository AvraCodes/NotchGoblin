# Licensing: the 72-hour trial and lifetime keys

Status: proposed design (ADR-0005, pending Avra's choices in Q1, Q3, Q5). Every change to
this design or its code is reviewed by the `security-reviewer` agent.

## 1. The honest truth about "not hackable"

NotchGoblin runs on the buyer's own Mac, which they control completely. With enough effort,
anyone can patch the app binary so it skips the check. No offline app can be made
impossible to crack, and the big commercial apps get cracked too. So our goals are:

1. **Casual bypasses fail:** changing the clock, deleting preferences, reinstalling, copying
   a key from a friend, or editing a plist.
2. **Forged keys are impossible:** keys are signed with a private key that never leaves our
   server, so nobody can build a key generator.
3. **Shared or leaked keys get caught and revoked** through activation limits.
4. **A crack goes stale:** each version moves its checks around, and cracked builds can't
   auto-update.
5. **Paying users are never punished:** the app works offline for a long time and never
   locks someone out because our server is down.

## 2. Trial (72 hours)

The trial starts at first launch, and three sources record that time:

| Where | What | Why |
| --- | --- | --- |
| Keychain item (a hidden item, not in UserDefaults) | First-launch time and a random install ID, signed with an HMAC key derived inside the app | Survives deleting the app or its preferences |
| Licence server: `POST /trial/start` with a device fingerprint hash | The server records its own first-seen time and returns a **signed trial token** with `starts_at` and `expires_at` | Our clock, not the user's; survives a Keychain wipe |
| A file in Application Support, mirroring the Keychain item | Same data | Lets us spot tampering when the three disagree |

Rules:
- The trial ends at the **earliest** `expires_at` from any source we trust.
- **Changing the clock:** we store the highest time we have ever seen, using the monotonic
  clock plus a "last seen" timestamp. If the wall clock goes backwards by more than an
  hour, we assume the trial has run out (with a support link for genuine time-zone
  problems).
- **Offline at first launch:** the local trial still runs. We try the server again in the
  background, and the trial must be confirmed by the server before hour 72, otherwise it
  ends anyway.
- **Device fingerprint** = SHA-256 of (the hardware UUID + a per-app salt). It never leaves
  the Mac in raw form.

## 3. Licence keys

- **The key format** the buyer receives: `NG-XXXXX-XXXXX-XXXXX-XXXXX`. This is only a short
  identifier; it is *not* trusted on its own.
- **Activation:** the app sends `POST /activate` with `{key, device_hash, app_version}`.
  The server checks the key exists, isn't revoked, and has a free seat (**Q5**). It returns
  a **licence token**: a JSON payload `{key_id, device_hash, seats, issued_at,
  refresh_after, edition}` signed with **Ed25519**.
- **The app verifies the token offline** using the public key compiled into the app (the
  key appears in several places in the binary, split up and checked separately).
- **Refresh:** every 30 days the app quietly asks the server to refresh the token. If the
  server can't be reached, the app keeps working for a **60-day grace period**, then shows
  a gentle banner. It locks only after 90 days offline (**Q14**: OK?).
- **Deactivation:** in Settings, "Move licence to another Mac" frees the seat. Avra can
  revoke keys (for chargebacks or refunds) with a small admin command.
- The token is stored in the Keychain, bound to the device hash, so copying it to another
  Mac fails.

## 4. Making the app hard to patch

- **Hardened runtime, code signing with Developer ID, and notarisation** (needs an Apple
  Developer account: **Q2**).
- **A code-signature self-check** at launch and at random times later:
  `SecStaticCodeCheckValidity` on our own bundle. A patched binary fails this check.
- **Several separate checks:** the licence state is checked in more than one place (the
  shelf opening, module loading, a timer), with no single `isLicensed` bool to flip. The
  places change between releases.
- **Server-gated features:** auto-updates (Sparkle appcast) need a valid licence token for
  the download URL. Cracked builds stay on old versions.
- **No secrets in the app.** Only the *public* verification key ships. The signing key
  lives only on the licence server, as a secret environment variable.
- We do **not** use heavy obfuscation or anti-debugging tricks. They cause crashes, false
  alarms from antivirus tools and App Review-style problems, while giving little real
  protection.

## 5. Licence server (smallest that works)

Endpoints: `POST /trial/start`, `POST /activate`, `POST /refresh`, `POST /deactivate`,
`POST /webhook/payment` (creates and emails a key after payment), and an admin
`POST /revoke`.

Data per key: `key_id, key_hash, email_hash, created_at, revoked, seats, activations[]`.
Raw keys are stored only as hashes. Email is kept only as long as the payment provider and
tax rules require.

Hosting options (**Q3**):
- **A) Cloudflare Workers + D1** (free tier, $0, global, no server to patch). TypeScript.
- **B) A small FastAPI service on the existing Azure VM** (no new account; the same Python
  stack as Adrian, but it shares a 1 GB VM and its uptime with Adrian).
- **C) The payment provider's built-in licence keys** (for example, Lemon Squeezy
  licences): no server of our own, but there are no signed offline tokens and we depend on
  their API.

Recommendation: **A**, with the payment provider as **merchant of record** (it handles
sales tax and VAT worldwide: **Q1**, **Q15**).

## 6. Threat list (kept up to date by security-reviewer)

| Attack | Defence | Residual risk |
| --- | --- | --- |
| Turn the clock back | Monotonic clock plus a high-water mark; server-signed trial | Low |
| Delete the app and its prefs, reinstall | Keychain item plus the server's first-seen record | Low |
| New macOS user account | The server sees the same device hash | Low |
| Key generator | Ed25519 signatures; only the server has the signing key | None |
| Share a key | Seat limit, activation list, revocation | Medium (until refresh) |
| Copy the token to another Mac | Token bound to the device hash | Low |
| Patch the binary | Signature self-check, scattered checks, update gating | Medium: we accept it |
| Fake licence server (DNS/hosts) | Tokens are signed; a fake server can't sign | None |
| Replay an old token after a refund | Refresh every 30 days, then revocation applies | Low |
