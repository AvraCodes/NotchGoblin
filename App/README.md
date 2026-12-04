# App: the NotchGoblin macOS app

Swift 6 with strict concurrency, SwiftUI first, and AppKit only where SwiftUI can't reach.
macOS 26+ on Apple Silicon. The Xcode project is generated from `project.yml` (ADR-0002),
so never edit the `.xcodeproj` by hand. Big picture: `docs/01-architecture/ARCHITECTURE.md`.

| Folder | What lives here |
| --- | --- |
| `Core/` | App entry, `SessionState`, and the test seams (`Clock`, `SecureStore`, `ScreenProvider`, …) |
| `Notch/` | The notch panel, notch geometry, hover and drag detection, island mode |
| `Shelf/` | The file tray and file transforms |
| `Modules/` | One folder per shelf module: clipboard, Now Playing, HUD, calendar, widgets |
| `Licensing/` | Trial clock, token check, activation client, `LicenseGate` |
| `Settings/` | Preferences, onboarding, permission prompts |
| `DesignSystem/` | Glass surfaces, tokens, motion, type and colour |

**Never here:** secrets or private keys (only *public* verification keys ship), imitated glass
(`Material`, `.blur(`, `NSVisualEffectView`: CI rejects them, ADR-0003), or logs that hold
clipboard contents, file names or licence keys.

How dependencies point: `Modules/*` → `DesignSystem`, `Core`. A module never imports another
module. Only `Licensing/LicenseGate` answers "may this feature run?".
