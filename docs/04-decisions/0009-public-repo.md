# ADR-0009: The repo is public

Status: Accepted (Avra made the repo public, 2026-12-05)

**Context:** Project_Adrian is public, which makes Actions minutes, CodeQL, secret scanning
and dependency review free. NotchGoblin started private. Avra made it public.
**Decision:**
- Turn on the free security features: secret scanning with push protection, Dependabot
  alerts and security fixes, CodeQL default setup, and a `dependency-review` job inside
  `ci-ok`.
- The licensing design does not change. It never relied on hidden source: only the public
  verification keys ship, and the signing key stays a Worker secret (LICENSING.md §3).
**Consequences:**
- Anyone can read how the trial and token checks work. The trial marker's HMAC key is
  derived in the app, so it was obfuscation, not a secret, before; now it is plainly
  readable. A cracker's job is the same either way: patching the binary.
- Anyone can build the app from source and skip the licence check. We accept that: buyers
  pay for a signed, notarised, updated app, not for hidden code. Avra may want a source
  licence that forbids redistribution (**Q32**, legal text: Avra decides).
- Secrets were never in git (history scanned on 2026-12-05: none). The conventions check
  and push protection keep it that way.
- security-reviewer (2026-12-05) approved the CI job. Follow-ups applied in LICENSING.md:
  test-key isolation (`kid: test-1`, never under `App/`), check-moving called friction
  only, device-hash salt is public, Worker secrets never in `wrangler.toml`. The CI grep
  for the test public key is added with the first fixture (#8). Outside contributors'
  PRs need approval before Actions run.
