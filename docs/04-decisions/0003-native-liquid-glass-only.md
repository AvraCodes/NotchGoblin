# ADR-0003: Native Liquid Glass only, macOS 26+

Status: Accepted (Q4: macOS 26+, Apple Silicon only; Avra, 2026-12-05)

**Context:** Avra wants "the exact same look and feel, no recreation". Apple ships Liquid
Glass as public API: SwiftUI `glassEffect`, `GlassEffectContainer`, glass button styles, and
AppKit `NSGlassEffectView` / `NSGlassEffectContainerView`, from macOS 26. No third-party
repo is needed, and none exists under AvraCodes (checked 2026-12-05).
**Decision:** use only these APIs. The minimum OS is macOS 26. Never fake glass with
blur, materials or shaders.
**Alternatives:** support macOS 14/15 with a material-based fallback. That widens the
market but is exactly the "recreation" Avra rejected.
**Consequences:** a smaller market at launch (Tahoe and later only). Glass automatically
gets every Apple improvement (macOS 27 refinements included).
