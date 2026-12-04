# scripts

Build, sign, notarise and DMG scripts (`release.sh`, ARCHITECTURE.md §8), idle-CPU
measurement, and screenshot helpers. The Makefile calls them.

**Never here:** credentials. Signing and notarisation read them from the login Keychain
(`notarytool` profile, Sparkle EdDSA key), never from files in the repo.
