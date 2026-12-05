# Licensing: the 72-hour trial and lifetime keys

Status: proposed design v0.2 (ADR-0005; plan-review round 1 folded in; Q5, Q14 open). Every change to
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
4. **A crack goes stale (a little):** each version moves its checks around. The source is
   public (ADR-0009), so this is cheap friction, not protection. (Gating updates gives no
   protection, because the DMG is a free download, so updates stay public.)
5. **Paying users are never punished:** the app works offline for a long time and never
   locks someone out because our server is down. Honest trial users are not punished
   either: a clock problem or an unreachable server never cuts the trial short, and the
   trial counts real time (§2).

## 2. Trial (72 hours)

The trial starts at first launch, and three sources record that time:

| Where | What | Why |
| --- | --- | --- |
| Keychain item (a hidden item, not in UserDefaults) | First-launch time and a random install ID, with an HMAC whose key is derived inside the app. This is obfuscation, not a secret | Survives deleting the app or its preferences |
| Licence server: `POST /trial/start` with the device hash | The server records its own first-seen time. For a device it already knows, it returns that **first** time. It returns a **signed trial token** (`typ: "trial"`, `kid`, `starts_at`, `expires_at`, `device_hash`) | Our clock, not the user's; survives a Keychain wipe |
| A file in Application Support, mirroring the Keychain item | Same data | Lets us spot tampering when the sources disagree |

**The trial is one pure function:** `TrialClock.evaluate(sources, wallNow, uptime,
highWater) -> TrialState`, tested row by row against this decision table:

| Situation | Result |
| --- | --- |
| Sources agree | Trial ends at `starts_at + 72h` |
| Sources disagree | Use the **earliest** start time we trust: a valid server token, then the Keychain, then the mirror |
| Keychain wiped, server knows the device | The server's first-seen time comes back |
| Offline at first launch, server never reached | The local trial runs (Keychain + high-water mark). We retry quietly. **No hard lock** for never reaching the server |
| Wall clock moved **back** | Not counted backwards, and not ended early. Time is `effectiveNow = max(wallNow, highWater + uptime elapsed since highWater was saved)`, so the trial keeps counting real time. `highWater` is saved to the Keychain and the mirror every few minutes |
| Clock held in the past for 5 days | `effectiveNow` still advanced through uptime → the trial ends on time |
| Wall clock moved **forward** | Counts as real time (this only hurts the person doing it) |
| Reboot during the trial | Time since boot resets; the high-water mark and wall time carry on |

- **The device hash** is SHA-256 of (the hardware UUID + a per-app salt). The raw UUID never
  leaves the Mac. The app recomputes the hash and compares it with every token it gets.
  The salt is in the public source, so it is not a secret: anyone who knows a Mac's
  hardware UUID can compute its device hash. The hash only ties a token to a Mac; it is
  never treated as proof of anything.
- **Notices:** the user gets a quiet in-shelf notice at 24h and 2h before the end. At hour
  72 the shelf shows the locked state. Onboarding says plainly: "We check in once to start
  your trial. We send an anonymous device ID, never your files or clipboard."
- **Locked state:** shelved files can still be dragged out or revealed. Clipboard history
  can be read, exported or cleared. The system HUDs come back. The clipboard watcher stops.
  New drops are refused with a reason. Buy, Enter key and Paste key are always visible.

## 3. Licence keys

- **The key format** the buyer receives: `NG-XXXXX-XXXXX-XXXXX-XXXXX`, generated with
  `crypto.getRandomValues`. It is only a short identifier; it is *not* trusted on its own.
- **Activation:** the app sends `POST /activate` with `{key, device_hash, app_version}`.
  The server checks the key exists, isn't revoked, and has a free seat (**Q5**: 2 Macs
  recommended). Activating again on the same Mac doesn't use another seat. It returns a
  **licence token** signed with **Ed25519**: `{typ: "licence", kid, key_id, device_hash,
  seats, issued_at, refresh_after, expires_at, edition}`.
- **The app verifies every token offline**: signature, `typ` (a trial token is never
  accepted as a licence), `kid`, device hash and expiry. The verifier takes the public key
  as a parameter: tests pass a test key pair, and only the app's startup code passes the
  real one. The real public keys (the current one and the next one, for rotation) appear in
  several places in the binary, split up and checked separately.
- **Test key isolation (the repo is public, ADR-0009):** the test key pair's private half is
  effectively public, so anyone can mint tokens with it. Its tokens carry their own `kid`
  (`test-1`). The test public key lives only in `AppTests/`, the server tests and
  `fixtures/`, never under `App/`. The Release verifier accepts only production `kid`s, and
  CI fails if the test public key appears under `App/`.
- **Refresh and refunds:**
  - Under 14 days old: refresh daily, tokens expire after 14 days. This covers the 7-day
    refund window, so a refunded key stops working within about a day of going online.
  - Older keys: refresh every 30 days. Offline, the app keeps working with a gentle banner
    after 60 days.
  - Whether an activated, unrevoked key ever locks for being offline is **Q14**.
    Recommendation: never lock it; only show the banner.
  - The high-water clock rule also applies to token expiry. A paying user is never locked
    by a clock problem.
- **Moving and resetting:** "Move licence to another Mac" in Settings frees the seat. If
  the old Mac is dead or sold, the key can reset its own seats. Moves and resets are capped
  at 3 per 30 days (**Q28**), so one key can't be passed around a group.
- **Paste key** and key entry are both in Settings and on the locked screen. A
  `notchgoblin://activate?key=` link from the purchase page is **later**, after a security
  review.
- The token is stored in the Keychain, bound to the device hash, so copying it to another
  Mac fails.

## 4. Making the app hard to patch

- **Hardened runtime, code signing with Developer ID, and notarisation** (needs an Apple
  Developer account: **Q2**).
- **A code-signature self-check** at launch and at random times later: run
  `SecStaticCodeCheckValidity` with `kSecCSStrictValidate` against a requirement pinned to
  our Team ID (`anchor apple generic and certificate leaf[subject.OU] = "<TEAMID>"`). A
  re-signed, patched binary fails it, and the app falls back to the locked state; it never
  crashes. The requirement also pins `identifier "<bundle id>"`. It runs once more just
  before any lock. It is skipped **only** by compile-time `#if DEBUG` (never by an
  environment variable or plist flag), so dev builds don't lock themselves out.
- **Several separate checks:** the licence state is checked in more than one place (the
  shelf opening, module loading, a timer), with no single `isLicensed` bool to flip. The
  places change between releases, which is friction only: the public commit history shows
  where they moved.
- **Updates are public** (Sparkle 2, EdDSA-signed appcast). Gating them would protect
  nothing.
- **No secrets in the app.** Only the *public* verification keys ship. The Ed25519 signing
  key is a Worker secret, with an offline backup: losing it would break every token. The
  Sparkle EdDSA key lives in Avra's Keychain with an offline backup, never in CI or git.
- **The source is public** (ADR-0009). Nothing here depends on hidden code: anyone can
  read the checks, and only the signing key (never in git) makes a token valid.
- We do **not** use heavy obfuscation or anti-debugging tricks. They cause crashes, false
  alarms from antivirus tools and App Review-style problems, while giving little real
  protection.
- **Logs:** never log keys, tokens, emails, device hashes, clipboard contents or file names,
  in the app (`os.Logger`, never `privacy: .public` for these) or in the Worker (no request
  bodies, including on error paths and in `wrangler tail`).

## 5. Licence server (Cloudflare Workers + D1, Q3 answered)

**Endpoints:** `POST /trial/start`, `POST /activate`, `POST /refresh`, `POST /deactivate`,
`POST /reset-seats`, `POST /webhook/payment`. There is **no admin endpoint**: Avra revokes a
key with a `wrangler d1 execute` script, so there is no endpoint to attack.

**Data (D1):**
- `keys(key_id, key_hmac, email_hmac, created_at, revoked_at, seats, moves_30d)`
- `activations(key_id, device_hash, app_version, activated_at, last_refresh_at,
  UNIQUE(key_id, device_hash))`
- `trials(device_hash UNIQUE, first_seen_at)`
- `webhook_events(event_id UNIQUE, received_at)`

Keys and emails are stored as HMACs with a server pepper secret, never as plain hashes (an
email list could reverse those). Email is kept only as long as the payment provider and tax
rules require.

**The webhook:**
1. Verify the provider's HMAC over the **raw** body, before parsing, with a constant-time
   compare, and check the timestamp tolerance.
2. Record the event in `webhook_events` **and** mint or revoke **in one D1 batch** (one
   transaction). A repeated event does nothing. If minting fails, nothing is recorded, so
   the provider's retry still works and no paying user is left without a key.
3. `order paid` → mint a key. `refund`, `chargeback` and `dispute` → revoke it (any
   refund, not only within 7 days). Unknown events → 200, ignored.

**`/refresh`** requires the current signed token. When it answers "revoked", the app
deletes the stored token and shows the locked state.

**Rate limits:** the Workers Rate Limiting binding, per IP and per key, on `/activate`,
`/refresh`, `/trial/start`, `/deactivate` and `/reset-seats` (VERIFY it is free; otherwise a counter in
D1 keyed on a salted IP hash that expires within an hour, so no IP address is stored). Free-tier limits to remember: 100k requests/day, 100k D1 writes/day, 10 ms CPU per
request. Ed25519 signing fits.

**Key recovery in v1:** the merchant of record's receipt and customer portal carry the
key ($0, no email code). Our own emailed `/recover` is **later**: it needs an email
provider account.

**Secrets:** `SIGNING_KEY`, `WEBHOOK_SECRET` and `HASH_PEPPER` are Worker secrets. Locally
they live in `.dev.vars` (git-ignored); `.env.example` lists them. They are set only with
`wrangler secret put`, never under `[vars]` in `wrangler.toml` (that file is public). Tests generate their own
keys at run time. Server tests use vitest with `@cloudflare/vitest-pool-workers` and the
D1 migrations. Signed-token fixtures in `fixtures/tokens/` are checked by both the Swift
and the server tests.

## 6. Threat list (kept up to date by security-reviewer)

| Attack | Defence | Residual risk |
| --- | --- | --- |
| Turn the clock back | `effectiveNow` from high-water mark + uptime; server-signed trial | Low |
| Delete the app and its prefs, reinstall | Keychain item plus the server's first-seen record | Low |
| New macOS user account | The server sees the same device hash | Low |
| A macOS virtual machine (new hardware UUID) | None practical | Medium: accepted |
| Block our domain, delete the Keychain item and mirror, repeat the local trial | Server first-seen record when online; we choose "no hard lock" for honest offline users | Medium: accepted |
| Key generator | Ed25519 signatures; only the server has the signing key | None |
| Forged webhook ("free key") | HMAC over the raw body, timestamp check, idempotent events | None |
| Trial token used as a licence | `typ` + `kid` checked on every token | None |
| Token signed with the public test key | Test `kid` (`test-1`) rejected by Release builds; test public key never under `App/` (CI grep) | None |
| Share a key | Seat limit, activation list, moves capped at 3 per 30 days, revocation | Medium |
| Back up the token, move the licence, restore the token | Device-bound tokens, refresh, move cap | Low |
| Copy the token to another Mac | Token bound to the device hash | Low |
| Patch the binary | Team-ID-pinned self-check, scattered checks | Medium: we accept it |
| Fake licence server (DNS/hosts) | Tokens are signed; a fake server can't sign | None |
| Refund and keep using it (blocks our domain) | 14-day token expiry and daily refresh for new keys | Low (up to ~14 days offline) |
| Lose the signing key | Offline backup; the next key ships in the app (`kid` rotation) | Low |
| Sparkle feed or key compromise | EdDSA + Developer ID check by Sparkle; key never in CI | Low |
