# Implementation plan

Status: draft v0.2 (2026-12-05). This version folds in plan-review round 1 (12 reviewers;
see `docs/05-reviews/plan-review-2026-12-05.md`). Avra OKs it before building starts.
Milestones run in order, and each one ends with a zoom-out review and a `review-handoff`
prompt (CLAUDE.md §8).

**Two rules for every milestone:**
- **D first (design gate).** A milestone that changes UI starts with task D. The
  `product-designer` writes the spec in `docs/07-design/specs/<feature>.md`: the flow,
  every state, real sizes, glass grouping, motion, copy and accessibility. The
  `design-critic` approves it before any UI code is written. The milestone ends with
  screenshots checked against the DESIGN.md §5 checklist (light/dark × notch/island ×
  Reduce Transparency / Increase Contrast / Reduce Motion, on the three test wallpapers).
- **Measured, not guessed.** Each performance criterion says how it is measured:
  os_signpost for timings, `scripts/measure-idle.sh` (a 60 s `top -l` sample, closed state,
  then open and idle), and XCTest `measure {}` for search. Numbers go in the PR.

**Where spikes run:**
- **API spikes (S3–S5):** on macOS 27 (the dev Mac runs 27.2) and in a free macOS 26
  virtual machine.
- **Glass and notch spikes (S1, S2, S6):** a real notched Mac on 27, plus a non-notched
  display or forced island mode. macOS 26 is checked again in the M7 beta.
- Hardware available: Q27.

## M0: Foundations and spikes

Goal: an empty app that builds and launches with no Dock icon, with the test seams in
place, and the risky platform questions answered before anything is built on them.

Tasks (each is a GitHub issue in milestone M0; at most 2 code-writing agents at once):

| # | Issue title | Owner | Files | Depends on | Check | Size |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | chore(repo): pillar folder skeleton with a README per pillar | macos-engineer | App/{Notch,Shelf,Modules,Licensing,Settings,DesignSystem,Core}, AppTests/, LicenseServer/, Website/, fixtures/, scripts/, .env.example | none | Tree matches CLAUDE.md §2 | S |
| 2 | build(repo): XcodeGen project.yml, LSUIElement, hardened runtime, Personal Team Debug signing, Apple Events entitlement | macos-engineer | project.yml, App/Core/NotchGoblinApp.swift | 1 | `make project && make run`, no Dock icon | S |
| 3 | build(repo): Makefile, SwiftLint (no imitated glass rule), swift-format | macos-engineer | Makefile, .swiftlint.yml, .swift-format | 2 | `make lint` green; a seeded `.blur(` fails | S |
| 4 | feat(core): test seams Clock, SecureStore, ScreenProvider, SessionState + one wiring point | macos-engineer | App/Core/Seams/, AppTests/Core/ | 2 | Fakes injected; `make test` offline in under 30 s | M |
| 5 | feat(notch): NotchGeometry pure function + tests | macos-engineer | App/Notch/, AppTests/Notch/ | 4 | 14", 16", external and no-notch cases pass | S |
| 6 | test(repo): shared signed-token fixtures folder | licensing-engineer | fixtures/tokens/ | 1 | README + one sample fixture | XS |
| S1 | spike(notch): panel level, hover, drag detection, click pass-through | macos-engineer | spike/s1 → ADR | 2 | Table rule below | M |
| S2 | spike(design): native glass in a non-key panel | ui-engineer | spike/s2 → ADR | S1 | Table rule below | M |
| S3 | spike(media): Now Playing routes | tech-researcher | spike/s3 → ADR | 2 | Table rule below; feeds Q19 | S |
| S4 | spike(hud): volume, brightness, backlight HUD | tech-researcher | spike/s4 → ADR | 2 | Table rule below; feeds Q20 | S |
| S5 | spike(clipboard): changeCount poll and privacy alert | macos-engineer | spike/s5 → ADR | 4 | Table rule below | S |
| S6 | spike(notch): displays and Spaces | macos-engineer | spike/s6 → ADR | S1 | Table rule below; feeds Q25 | S |
| S7 | perf(core): idle baseline + scripts/measure-idle.sh | qa-engineer | scripts/, spike/s7 → ADR | S1 | Under 0.5% CPU and 80 MB | S |

**Order:** 1 → 2 → 3/4 → 5. Then S1 → S2 is the critical chain, because S2 can stop the
project under ADR-0003. S3 and S4 run in parallel with it (tech-researcher). S5, S6 and S7
follow.

**Spike pass/fail rules:**

| Spike | Question | Pass / fail rule |
| --- | --- | --- |
| S3 Now Playing | What works on 26/27 release builds? Compare MediaRemote through the perl adapter (private, needs an ADR) with AppleScript/ScriptingBridge for Music and Spotify | Pass if the public route works for Music and Spotify. Browser support goes to Avra (Q19) |
| S4 HUDs | Can we show our HUD for volume, brightness and keyboard backlight? Volume can be observed through CoreAudio; the key tap needs Accessibility; brightness and backlight need private frameworks | Volume with public APIs = pass. The rest goes to Avra (Q20) |
| S5 Clipboard | Does polling `changeCount` trigger the macOS 15.4+ pasteboard privacy alert (`accessBehavior`)? What does a 0.5 s poll cost? | Pass if there is no prompt per read, or one clear one-time permission. Cost must be under 0.1% CPU |
| S1 Window, hover, drag | Panel level above the menu bar. `NSTrackingArea` hover while closed. Drag detection with a global `leftMouseDragged` monitor plus the drag pasteboard's `changeCount`, tested with Finder, Safari, Photos and Mail. No accidental opens. **When open, only the drawn shelf takes clicks** (the transparent margins pass clicks through: `ignoresMouseEvents` switched by the open-state monitor). The island hot zone is a thin strip at the top edge, so it never covers app menus | Pass if all of this works with no Accessibility permission |
| S2 Glass in the panel | Native glass in a non-activating, non-key `NSPanel`: SwiftUI `glassEffect` in `NSHostingView` compared with `NSGlassEffectView`. Does it look "inactive" or foggy when the app isn't frontmost? Test the black cap with glass growing from under it, and a morph inside a fixed-size panel | **Pass:** the glass looks the same active and inactive. **Fail:** we stop and take the options to Avra. We do not imitate the glass (ADR-0003) |
| S6 Displays and Spaces | External display above the MacBook, clamshell, auto-hidden menu bar, hot-plugging, full-screen apps, Stage Manager, Mission Control, `sharingType` during screen recording | Write down the behaviour. "Show over full-screen apps?" is Q25 |
| S7 Performance baseline | A closed transparent panel plus SwiftData, measured in Instruments | Idle CPU under 0.5% and under 80 MB |

Acceptance criteria:
- `make setup && make project && make run` launches the app with no Dock icon.
- `make test` and `make lint` are green (output pasted in each PR), and CI's `ci-ok` passes
  (needs PR #2 merged by Avra).
- Every spike has an ADR with its outcome, and S1, S2 and S6 have screenshots.
- `NotchGeometry` is a pure function with test examples for the 14" and 16" notched
  screens, an external display and a screen with no notch.
- **Demo for Avra:** a 30-second recording of the app launching with no Dock icon, plus the
  S1/S2 screenshots on a notched and a non-notched display.

## M1: Notch shelf, front door and design system (F1, F2, F9 skeleton, F10 local slice)

- **D:** specs, all approved before any M1 code:
  - `design-tokens.md`
  - `notch-and-island.md`, including the closed island look and the keyboard / VoiceOver
    way in
  - `first-run.md`
  - `settings.md`
  - `permissions.md` (the permission matrix)

  The accent is `Color.accentColor` until Avra picks one (Q7).
- `NotchGeometry`, `NotchPanel`, `NotchController` and `NotchHoverDetector`. The panel has a
  fixed size and is fully transparent. It ignores mouse events while closed. The open/close
  morph happens only in SwiftUI.
- `DesignSystem/`: `Tokens.swift` (spacing, radii, type mapped to system text styles),
  `Motion.swift` (springs that already respect Reduce Motion), `NotchShape.swift`, plus the
  shared motion tokens from the `motion-designer`.
- **The front door.** On first run the shelf opens once by itself with a welcome card, and
  the user drops a first file within 60 seconds. Opening the app again from Finder or
  Spotlight opens Settings. Right-click the pill for Settings, Licence and Quit. The
  onboarding skeleton and the permission-explainer pattern live here.
- **Thin licence slice.** `LicenseGate` and `TrialClock` work against local Keychain data
  only, and the gate is already checked where the shelf opens. M5 adds the server. A
  Debug-only `-licenseState trial|locked|licensed` launch flag keeps dev builds usable
  after 72 hours and makes every state easy to screenshot.
- Island mode and the multi-display settings. Debug launch flags `-forceIsland` and
  `-forceOpen`, and `make screenshots`.

Acceptance criteria:
- From pointer entering the hot zone to the first frame of the shelf takes under 120 ms
  (os_signpost). Closing uses `.smooth(0.25)`. With Reduce Motion, the morph becomes a
  0.15 s fade.
- The shelf never opens by accident: not when dragging a window to the top, revealing the
  full-screen menu bar, or clicking menu items next to the notch.
- Idle CPU is under 0.5%, measured with `scripts/measure-idle.sh`. While closed, no glass
  view exists.
- The design-critic approves the screenshot matrix.

## M2: File tray (F3)

- **D:** `file-tray.md`: drop feedback (the pill bounces and shows a count), the missing
  state, a 500-file case.
- A drag-target strip that appears while a drag happens, on the screen under the pointer.
  Drop a file to shelve it.
- The shelf grid, Quick Look, drag out (`NSItemProvider` / file promises), remove and clear.
- Persistence with bookmarks. Files that have been moved or deleted show as "missing".

Acceptance criteria:
- Drag from Finder, Safari, Photos and Mail into the shelf, and back out into Finder,
  Slack and Mail.
- 500 files stay smooth.
- The shelf survives a relaunch.

## M3: Clipboard history (F4)

- **D:** `clipboard.md`.
- The pasteboard watcher is the one module that runs while the shelf is closed. It uses a
  timer every 0.5–1 s with tolerance, only while the Mac is awake and unlocked (through
  `SessionState`), in the way S5 proved.
- Skip:
  - concealed, transient and auto-generated types (`org.nspasteboard.ConcealedType`,
    `TransientType`, `AutoGeneratedType`, `com.agilebits.onepassword`);
  - anything copied while a password manager is frontmost (1Password, Bitwarden,
    Passwords, Keychain Access).
- Content, previews and thumbnails are encrypted at rest. Images are stored as encrypted
  files on disk, and only thumbnails are held in memory. Search decrypts the ≤200 items
  into memory and searches there. There is no stored search index.
- Search, pins and paste-back.

Acceptance criteria:
- A 1Password copy is never stored.
- Searching 200 items takes under 50 ms (`measure {}`).
- Memory stays under 80 MB with 200 items that include images.
- Nothing is captured while the screen is locked.

## M4: Now Playing, HUDs, calendar, battery (F5–F8)

- **D:** one spec per module.
- Built on whatever S3 and S4 proved, plus Avra's answers to Q19 and Q20.
- Each module can be turned off and pauses when the shelf is closed (except as
  ARCHITECTURE §5 allows).

Acceptance criteria:
- Each module works with its permission granted and degrades with a clear message when it
  is denied (`permissions.md`).
- Idle CPU stays under 0.5% with every module enabled.
- When the app locks, the system HUDs come back.

## M5: Licensing, trial and paywall (F10)

- **D:** `trial-and-licence.md`, following the funnel in `docs/08-growth/FUNNEL.md`:
  - hour 0: the onboarding line "72 hours, everything on, no card";
  - quiet notices at 24h and 2h before the end;
  - the locked state: files can still be retrieved, clipboard history can be read or
    exported, the system HUDs come back, the watcher stops;
  - key entry with a "Paste key" button, the "seats full" error, and "Move licence".
- Server (`backend-engineer`): Cloudflare Worker + D1 as in LICENSING §5. HMAC-verified,
  idempotent webhook (refund and chargeback revoke the key). `keys` and `activations`
  tables. Rate limits. No admin endpoint. vitest with the local D1. Shared signed-token
  fixtures checked by both the Swift tests and the server tests.
- App (`licensing-engineer`): the token verifier (`typ`, `kid`, device, expiry), with the
  public key passed in as a parameter. `TrialClock.evaluate(...)` as a pure function with
  the LICENSING §2 decision table. A self-check pinned to our Team ID (skipped in Debug
  builds). The paywall and key entry UI.
- Merchant of record (Q15) is decided before the webhook work starts.

Acceptance criteria:
- Every row of the threat table (LICENSING §6) has a test or a written manual check.
- A forged or replayed webhook is rejected.
- A refunded key stops working within 24 hours of the next refresh.
- The app locks at 72h, and a valid key unlocks it offline.
- The security-reviewer approves.

## M6: Release pipeline (F11)

- Signing, notarisation, DMG, Sparkle 2 with a **public** EdDSA-signed appcast. DMGs live
  on Cloudflare R2 ($0 egress; Pages caps files at 25 MiB). The Sparkle EdDSA private key lives in the Keychain with an
  offline backup, never in CI or git.
- A changelog page that the Sparkle release notes also use.
- The website download page and buy button (`web-engineer`). Its hosting is Q16.

Acceptance criteria:
- A fresh Mac downloads the DMG and opens it with no Gatekeeper warning.
- The trial starts.
- Purchase → key → unlock works end to end in the provider's sandbox mode.
- **Needs Q2 (Apple Developer account)** before this milestone starts.

## M7: Launch polish and launch

- Empty states with the goblin personality (Q7, asked on the go), sounds, localisation
  hooks.
- A full pass by the user-advocate and the design-critic. The Distinctiveness check
  (DESIGN.md §8). A beta with 10–20 users from the waitlist.
- **Launch assets** (`marketing-lead`, all $0): the landing page, a 30–45 s demo video, a
  press kit (icon, 5 real-size screenshots in light and dark, a 100-word description), the
  changelog, a Product Hunt draft, an r/macapps post (check the subreddit's rules first),
  and a list of Indian communities. Testimonials are used only if real and quoted with
  permission.
- Launch order: soft launch on r/macapps and Indian communities, fix what users find, then
  Product Hunt.

## G: Growth track (alongside M1–M7, if Avra agrees: Q26)

- **G1 (at M1):** a one-page waitlist on Cloudflare Pages + a Worker, $0. Needs the name
  settled (Q17) and a privacy line for the collected emails (legal text: Q30).
- **G2 (from M1):** build in public with 10–20 s screen recordings of the glass morph.
  Avra posts them himself.
- **G3 (at M4):** recruit the M7 beta from the waitlist.

## After v1.0

v1.1 → v1.2 → v2.0 → v3.0 as listed in PRD §5, re-planned after the v1 zoom-out review.
