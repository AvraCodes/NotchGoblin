# Architecture

Status: draft v0.1 (2026-12-05). Every assumption marked **VERIFY** must be proven with a
spike in M0/M1 before we build on it.

## 1. Stack

| Part | Choice | Why |
| --- | --- | --- |
| Language | Swift 6, strict concurrency | Native, fast, the only real option for system glass |
| UI | SwiftUI, with AppKit where needed | `.glassEffect` and `GlassEffectContainer` are SwiftUI; the notch panel and event monitors are AppKit |
| Minimum OS | macOS 26 Tahoe, Apple Silicon only (Q4 answered) | Native Liquid Glass |
| Project | XcodeGen `project.yml` → generated `.xcodeproj` (ADR-0002) | Readable diffs, no merge conflicts in `.pbxproj` |
| Persistence | SwiftData for shelf and clipboard metadata; files are referenced by security-scoped bookmarks | Built in, no extra dependency |
| Secrets on device | Keychain | Licence token, trial marker, clipboard encryption key |
| Updates | Sparkle 2 (EdDSA-signed appcast) | The standard for DMG apps (**Q10**) |
| Distribution | Developer ID-signed, notarised, stapled DMG (ADR-0004) | The App Store sandbox blocks the global event monitors and media access we need |
| Licence server | Cloudflare Worker + D1 (Q3 answered) | $0, no server to maintain |
| Tests | Swift Testing for logic, XCUITest for a few flows, a manual test script for windowing | |
| Lint | SwiftLint + swift-format | |

## 2. Big picture

```
           ┌──────────────── NotchGoblin.app ────────────────┐
 pointer → │ NotchHoverDetector ─→ NotchController ─→ NotchPanel (NSPanel, borderless,
 drag    → │ DragTargetWindow  ─┘        │               level above the menu bar,
           │                             │               hosts SwiftUI ShelfView)
           │                     ModuleRegistry
           │        ┌──────────┬─────────┼──────────┬───────────┐
           │     Shelf     Clipboard  NowPlaying   HUD     Calendar …   (one folder each)
           │        └──────────┴─────────┴──────────┴───────────┘
           │                     LicenseGate  ←→ Keychain, LicenseClient ──→ licence server
           │                     DesignSystem (glass surfaces, motion, type)
           └──────────────────────────────────────────────────┘
```

## 3. Windows and the notch

- **Finding the notch:** `NSScreen.safeAreaInsets.top > 0`, with
  `auxiliaryTopLeftArea` / `auxiliaryTopRightArea` giving the notch's width. With no notch,
  use island mode. **VERIFY** on a 14" and a 16" MacBook Pro and on an external display.
- **The panel:** a non-activating `NSPanel` (`.borderless`, `.nonactivatingPanel`), level
  `.statusBar + 1` (**VERIFY** that it sits above the menu bar but below system alerts),
  `collectionBehavior` `[.canJoinAllSpaces, .stationary, .fullScreenAuxiliary]`, and a
  transparent background. The SwiftUI root view draws its own glass.
- **Closed state:** when closed, the panel takes up exactly the notch's shape, so nothing
  covers the menu bar. Mouse events pass through except in the hot zone.
- **Hover:** a global `NSEvent` monitor for mouse-moved, throttled, inside the hot zone only.
  Drag detection uses a thin, transparent drag-target window along the top edge, which
  appears only while a drag is happening.
- **Permissions:** Accessibility (for HUD key interception and some media keys). Each one is
  asked for at first use with an explanation.

## 4. Liquid Glass usage (see docs/07-design/DESIGN.md)

- One `GlassEffectContainer` per open panel. The notch "pill" morphs into the open shelf
  using `glassEffectID` + `@Namespace`.
- Module cards inside the shelf are **content**, not glass (Apple's rule: glass is for
  controls and navigation). The shelf surface and its controls are glass.
- AppKit-hosted pieces use `NSGlassEffectView` / `NSGlassEffectContainerView`.
- The "black at the camera" look: the part of the panel that covers the physical notch is
  solid black, so the camera cutout disappears, and glass starts below it. **VERIFY** with
  real hardware screenshots.

## 5. Modules

Each module is one folder in `App/Modules/<Name>/` with:
- `<Name>Module.swift` that conforms to `ShelfModule` (`id`, `title`, `isEnabled`,
  `compactView`, `expandedView`, `start()`, `stop()`);
- its own model and service.

A module never imports another module. It may import DesignSystem and Core. `start()` and
`stop()` let us pause work when the shelf is closed or the Mac is locked.

## 6. Data

| Data | Where | Retention |
| --- | --- | --- |
| Shelved files | Security-scoped bookmarks in SwiftData | Until removed (**Q9**: copy files for safety?) |
| Clipboard history | SwiftData, with content encrypted using a key from the Keychain | Last N items (setting), N = 200 by default |
| Licence and trial | Keychain + a mirror file in Application Support | Until deactivated |
| Settings | UserDefaults | |

## 7. Licence flow

See `docs/03-licensing/LICENSING.md`. `LicenseGate` is the only type that answers "may this
feature run?". It is read from several places, and there is no single bool.

## 8. Build and release

`scripts/release.sh`:
1. `xcodebuild archive` (Release).
2. Export with Developer ID.
3. Sign with the hardened runtime.
4. `notarytool submit --wait`.
5. `stapler staple`.
6. `create-dmg` with a custom background.
7. Sign the DMG.
8. Sign the Sparkle appcast entry.

It needs Avra's Apple Developer account (**Q2**). Credentials come from the Keychain profile
and are never stored in the repo.
