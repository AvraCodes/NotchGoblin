# Implementation plan

Status: draft v0.1 (2026-12-05). **Before building starts, this plan goes through the
`plan-review` skill** (every reviewer critiques it, and all of them approve), then Avra OKs
it. Milestones are in order; each one ends with a zoom-out review.

## M0: Foundations (first session)

Goal: an empty app builds, launches as a menu-bar-less agent app, and CI is ready to switch
on (asking Avra first).

Tasks:
1. `project.yml` (XcodeGen): the app target `NotchGoblin`, `LSUIElement = YES`, hardened
   runtime, the macOS 26 deployment target, and the test target. `make project` generates
   the `.xcodeproj` (git-ignored).
2. A Makefile with setup, project, run, test and lint. `.swiftlint.yml` and
   `.swift-format`.
3. The folder skeleton from CLAUDE.md §2 with header comments. `.env.example` for the
   licence server.
4. **Spikes (throwaway branches; findings go in ADRs):**
   - S1: notch detection plus a borderless panel above the menu bar on the notch, with no
     menu-bar flicker. Check it on a notched and a non-notched screen.
   - S2: `.glassEffect` inside that panel. Does it render correctly over the desktop and
     over full-screen apps? Morphing pill → shelf.
   - S3: Now Playing on macOS 26: what still works without private frameworks? (**VERIFY**)
   - S4: system HUD replacement: can we suppress the system bezel on macOS 26? (**VERIFY**)
5. A CI workflow draft written but **not committed** until Avra approves (CLAUDE.md §7).

Acceptance criteria:
- `make setup && make project && make run` launches the app with no Dock icon.
- `make test` and `make lint` are green.
- S1 and S2 screenshots are in the PR, plus ADRs for each spike's outcome.

## M1: Notch shelf and design system (F1, F2, F9 skeleton)

- `NotchGeometry`, `NotchPanel`, `NotchController`, `NotchHoverDetector`.
- `DesignSystem`: glass surfaces, spacing, type scale, motion curves, sounds (optional).
- Pill ↔ shelf morph with `GlassEffectContainer` + `glassEffectID`.
- Island mode, multi-display settings.
- Accessibility: Reduce Motion (no morph, just a fade), Reduce Transparency (system handles
  the glass; check contrast).

Acceptance criteria:
- Hovering opens the shelf in under 120 ms; it closes on leave after a configurable delay.
- No click-through problems: menu bar items next to the notch still work.
- Idle CPU is under 0.5%.
- The design-critic approves screenshots in light and dark mode.

## M2: File tray (F3)

- A drag-target strip that appears while a drag happens; drop to shelve.
- Shelf grid, Quick Look, drag-out (`NSItemProvider` / file promises), remove, clear.
- Persistence with bookmarks; files that have been moved or deleted show as "missing".

Acceptance criteria: drag from Finder, Safari, Photos and Mail into the shelf and back out
into Finder, Slack and Mail. The shelf survives a relaunch.

## M3: Clipboard history (F4)

- A pasteboard watcher on `changeCount`, polling only while the app is active and the Mac
  is unlocked.
- Ignore concealed and transient types (`org.nspasteboard.ConcealedType` and friends) and
  password manager apps.
- Encrypted storage, search, pins, paste-back.

Acceptance criteria: a 1Password copy is never stored. 200 items search in under 50 ms.

## M4: Now Playing, HUDs, calendar, battery (F5–F8)

Built on whatever the spikes S3/S4 proved. Each module can be turned off and pauses when
the shelf is closed.

## M5: Licensing and trial (F10)

- Licence server (Q3) with tests, signing key as a secret, payment webhook (Q1, Q15).
- `LicenseGate`, `TrialClock`, `LicenseClient`, Keychain store, signature self-check.
- Paywall screen and key entry UI, deactivation.
- Threat list from LICENSING.md §6 turned into tests where possible.

Acceptance criteria: every row of the threat table has a test or a written manual check.
The security-reviewer approves. The app locks at 72h. A valid key unlocks it offline.

## M6: Release pipeline (F11)

- Signing, notarisation, DMG, Sparkle appcast, update gating with a licence token.
- A website download page and buy button (the marketing site is a separate small project,
  **Q16**).

Acceptance criteria: a fresh Mac downloads the DMG, it opens without Gatekeeper warnings,
the trial starts, purchase → key → unlock works end to end in the provider's sandbox mode.

## M7: Launch polish

- Onboarding, empty states with the goblin personality (Q7), sounds, localisation hooks.
- A user-advocate and design-critic full pass, then a beta with 10–20 users.

## After v1.0

v1.1 → v1.2 → v2.0 → v3.0 as listed in PRD §5, re-planned after the v1 zoom-out review.
