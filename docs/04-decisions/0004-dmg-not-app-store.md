# ADR-0004: Ship a notarised DMG, not the Mac App Store

Status: Proposed

**Context:** the app needs global mouse monitoring near the notch, Accessibility access for
HUD keys, media information, and a custom licence model. The App Store sandbox and in-app
purchase rules block or complicate all of these. Avra asked for a DMG.
**Decision:** a Developer ID-signed, hardened-runtime, notarised and stapled DMG from our own
site; Sparkle for updates; a merchant of record for payments.
**Consequences:** needs an Apple Developer account (Q2) and our own payment and licensing
(ADR-0005). No App Store discovery.
