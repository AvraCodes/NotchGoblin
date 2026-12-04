# Architecture

Status: draft v0.2 (2026-12-05, after plan-review round 1). Every assumption marked **VERIFY** must be proven with a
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
- **Closed state:** the closed state is just the black notch shape. A small notch-sized
  hover window carries an `NSTrackingArea`, which needs no permission and costs nothing at
  idle. In island mode the hot zone is a thin strip at the top edge, so it never covers app
  menus. The shelf panel has a fixed size (the largest shelf), is fully transparent and has
  `ignoresMouseEvents = true` while closed, so it never blocks the menu bar. No glass view
  exists while closed.
- **Opening:** the panel takes clicks **only inside the drawn shelf shape**; its
  transparent margins pass clicks through to the menu bar and apps. The morph runs **only
  in SwiftUI**. The
  window never resizes during an animation. A global mouse-moved monitor runs **only while
  the shelf is open**, to time the close-on-leave delay.
- **Drag detection:** a global `leftMouseDragged` monitor (no Accessibility needed) plus a
  check of `NSPasteboard(name: .drag).changeCount`. When a file drag is under way, a thin
  drop strip appears on the screen under the pointer. Proven in spike S1.
- **Displays:** handle `didChangeScreenParameters` (hot-plugging), clamshell mode, an
  external display above the MacBook, an auto-hidden menu bar, full-screen apps and Stage
  Manager (spike S6; Q25).
- **Permissions:** see §10. Each permission is asked for at first use of the feature that
  needs it, with a plain reason.

## 4. Liquid Glass usage (see docs/07-design/DESIGN.md)

- One `GlassEffectContainer` per open panel. Closed, there is only the black notch shape
  and no glass. Opening, the glass shelf grows out from under the black cap, which is drawn
  on top inside the same container (`glassEffectID` + `@Namespace` for the pieces that
  morph). Spike S2 proves this, and also that glass looks right in a non-key panel.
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

**SessionState** (in Core) publishes awake/asleep, locked/unlocked and screen changes from
`NSWorkspace` and distributed notifications. Every module listens to it. **Clipboard is the
one module that runs while the shelf is closed**, polling every 0.5–1 s with timer
tolerance while the Mac is awake and unlocked. Everything else stops when the shelf
closes.

## 6. Data

| Data | Where | Retention |
| --- | --- | --- |
| Shelved files | Security-scoped bookmarks in SwiftData | Until removed (**Q9**: copy files for safety?) |
| Clipboard history | SwiftData, with content, previews and thumbnails encrypted using a key from the Keychain. Images are kept as encrypted files on disk; only thumbnails are held in memory. Search decrypts into memory (no stored index) | Last N items (setting), N = 200 by default |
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
8. Sign the Sparkle appcast entry with the EdDSA key from the Keychain (backed up offline,
   never in CI or git).

The appcast is **public**. DMGs are hosted on Cloudflare R2 ($0 egress; Pages caps files at
25 MiB). Gating updates
behind a licence gives no protection, because the same DMG is a free download.

It needs Avra's Apple Developer account (**Q2**). Credentials come from the Keychain profile
and are never stored in the repo.

## 9. Test seams (four in M0, the rest when first needed)

Everything that touches time, the system or the network goes through a small protocol.
The real version and a fake are wired together in one place at launch, so the tests never
need the real thing.

| Seam | Real | Fake in tests |
| --- | --- | --- |
| `Clock` (M0) | Wall time plus time since boot | Settable time, simulated reboot |
| `SecureStore` (M0) | Keychain | In memory |
| `LicenseTransport` (M5) | URLSession to the licence server | `URLProtocol` stub with fixture tokens |
| `ScreenProvider` (M0) | `NSScreen` | 14"/16" notched, external, no-notch fixtures |
| `PointerEventSource` (only if S1 tests need it) | Tracking area + monitors | Scripted events |
| `PasteboardSource` (M3) | `NSPasteboard.general` | Scripted copies (including concealed types) |
| `SessionState` (M0) | NSWorkspace notifications | Scripted lock/sleep/wake |

## 10. Permissions (each asked at first use, never at launch)

| Permission | Needed by | When it is asked | If refused |
| --- | --- | --- | --- |
| None | Shelf, hover, drag, island | n/a | n/a |
| Pasteboard access (if macOS asks; S5) | Clipboard history | First time the user turns it on | Clipboard module shows "Off: allow access" with a button |
| Automation (Music, Spotify) | Now Playing | First play/pause from the shelf | Shows the track only, controls disabled |
| Accessibility | HUD key interception | User turns on custom HUDs | System HUDs stay |
| Calendar (full access) | Calendar glance | User opens the calendar module | Module hidden with a hint |
| Login item (`SMAppService`) | Launch at login | Settings toggle | Off |

The wording for every prompt is written in `docs/07-design/specs/permissions.md`.
