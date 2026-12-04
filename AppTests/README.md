# AppTests

Unit tests in Swift Testing. The folders mirror `App/` (`AppTests/Notch`,
`AppTests/Core`, …). Tests use the fakes behind the test seams: no real network, no real
Keychain, no permission prompts. `make test` runs them.

**Never here:** real licence keys, or private keys of any kind. Tests generate their keys at
run time, and shared signed tokens live in `fixtures/`.
