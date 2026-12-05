# fixtures

Shared test data that both the Swift tests and the server tests check, so the two sides
agree on the token format. `tokens/` holds licence and trial tokens signed with a **test-only**
key.

**Never here:** a production key or token, or real customer data.

The test key's private half is in this public repo, so tokens signed with it are worth
nothing outside tests: they carry `kid: "test-1"`, which Release builds reject, and the test
public key must never appear under `App/` (LICENSING.md §3).
