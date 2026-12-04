# NotchGoblin: Product Requirements

Status: draft v0.1 (2026-12-05). Owner: Avra. Open items are tagged with **Qn** (see
`docs/OPEN_QUESTIONS.md`).

## 1. One paragraph

NotchGoblin lives in the MacBook notch. Hover the notch and a native Liquid Glass shelf opens.
It holds files you are moving around, your clipboard history, the song that's playing, your
next meeting and a few small widgets. Drag a file to the top of the screen and the goblin
keeps it until you need it. On Macs without a notch it floats as an island at the top of
the screen. It feels like part of macOS, because the glass is Apple's own.

## 2. Inspiration and how we differ

The feature set is inspired by getdroppy.app (Droppy). We match its breadth over several
versions but use **our own name, look, words, icons and code**. We copy none of Droppy's
branding, art, copy or source.

Avra's flavour (**Q7**, 2026-12-05): **ask him on the go**. Until he says otherwise, the look and
feel follows Droppy's as closely as we can: the same kind of layouts, density, interactions
and motion. Our name, icon, illustrations, words, sounds and code stay our own; we never copy
Droppy's assets or text. Ideas to put to him as they come up:
- **The goblin hoards your stuff.** A small, tasteful personality: the shelf is the goblin's
  stash. Shown in the empty states, the onboarding and the sounds, never in the way of work.
- **Exact system Liquid Glass**, tuned with care (grouping, morphing, tint), not a
  recreation.
- **Fewer, better features at launch**, each polished to a very high standard, instead of 55
  half-finished ones.

## 3. Who it's for

- **Riya, a designer or developer on a MacBook Pro** who moves files between apps all day
  and wants a temporary place to drop them.
- **Karan, a power user** who already runs a menu bar manager, clipboard manager and media
  controller, and wants one beautiful app that replaces three.
- **People on an iMac, a Mac mini or an external display** who want the island without a
  notch.

## 4. Business model

- A DMG download from our website (not the Mac App Store; see ADR-0004).
- **72-hour free trial** with every feature unlocked and no payment details needed.
- **One-time lifetime licence: ₹399 in India, US$4.99 elsewhere** (Q1, ADR-0007; decided by Avra on 2026-12-05). Market and price context: `MARKET_AND_USERS.md`. It includes updates for the major
  version (**Q6**: all future updates, or updates through v2?).
- One key covers **N Macs** (**Q5**; Droppy allows 2).
- After 72 hours without a key, the app stops working: the shelf and all modules are
  locked. You can still open the window to enter a key or buy one, get your shelved files
  back, and read or export your clipboard history. The system HUDs come back. Quiet
  notices come 24h and 2h before the end (LICENSING.md §2).
- Refunds: **7 days** (Q8, Avra 2026-12-05). The policy wording is Avra's.
- **"Not hackable":** see `docs/03-licensing/LICENSING.md`. No app that runs offline on a
  user's own machine can be made impossible to crack. Our goal is to make cracking costly,
  make each crack short-lived, and catch shared keys, while never hurting paying users.

## 5. Features by version

Legend: **R** = requested by Avra (all of Droppy's features, eventually).

### v1.0: launch (the core people pay for)

| # | Feature | What it does |
| --- | --- | --- |
| F1 | Notch shelf | Hover the notch (or the island) and a Liquid Glass panel opens with smooth morphing. Clicking outside or moving away closes it. |
| F2 | Island mode | On Macs without a notch, or on an external display, a floating pill sits at the top. Shown on every display, or only on the main one. |
| F3 | File tray | Drag files to the top of the screen and they're held. Drag them out to any app. Multi-select, Quick Look, reveal in Finder, remove, clear all. Files are referenced, not copied (**Q9**). |
| F4 | Clipboard history | Text, links, colours, images and code, with search, pins and a configurable history length. Skips password managers and concealed items. Stored encrypted on the device. |
| F5 | Now Playing | Artwork, title, play/pause/skip and a scrubber for Apple Music, Spotify and the browser. Uses public APIs where they exist (**VERIFY**: MediaRemote access changed in macOS 15.4+). |
| F6 | System HUDs | Volume, brightness and keyboard backlight show in the notch instead of the system bezel. |
| F7 | Calendar glance | The next event and a join button for Zoom, Meet or Teams links. Reads EventKit. |
| F8 | Battery and charging | A brief live activity when you plug in or charge, plus a low-battery warning. |
| F9 | Settings and onboarding | Choose modules, the hover sensitivity, displays and launch at login. Onboarding explains each permission at first use. |
| F10 | Trial and licence | 72-hour trial, buy button, key entry, activation and deactivation, licence status in Settings. |
| F11 | Auto-update | Signed updates from our server through Sparkle (**Q10**). |

### v1.1: quick wins

| # | Feature |
| --- | --- |
| F12 | Transforms on shelved files: zip/unzip, image convert or resize, combine into a PDF, shrink a PDF, rename (all local) |
| F13 | Pinned folders and watched folders (for example, new Downloads appear in the notch) |
| F14 | Live activities: downloads, timers, AirPods battery, Focus changes |
| F15 | Pomodoro, Stay Awake and simple timers |
| F16 | Weather, CPU/RAM/battery stats widgets |
| F17 | Widget layout editor: drag widgets into place, pick a tint and highlight colour |
| F18 | Finder service ("Send to NotchGoblin") and a global hotkey |

### v1.2: media and polish

| # | Feature |
| --- | --- |
| F19 | Synced lyrics (word by word, where a licensed source allows; **VERIFY** licensing) |
| F20 | Up Next queue, a floating mini player |
| F21 | Per-app volume (needs an audio driver: **Q11**, a big task) |
| F22 | Notifications mirrored in the notch (only if public APIs allow; **VERIFY**) |
| F23 | Reminders and natural-language quick tasks |
| F24 | Localisation (start with English, Hindi + top 5) |

### v2.0: power tools

| # | Feature |
| --- | --- |
| F25 | Launcher (a command palette, snippets, unit conversion, calculator) |
| F26 | Window snapping, Dock window previews, menu bar item hiding |
| F27 | On-device OCR (text capture), background removal and voice transcription (Vision/Speech frameworks) |
| F28 | Screenshot and recording capture with markup |
| F29 | Notes (Markdown), emoji picker, quick translate |
| F30 | Coding-agent live activities (Claude Code, Codex, Cursor progress), Xcode build status |
| F31 | Sales tickers (Stripe, Shopify, Gumroad): needs user-supplied API keys stored in Keychain |
| F32 | A plug-in ("Goblin Gear") store for community widgets: needs a security model first |

### v3.0: beyond the Mac (needs a server budget)

| # | Feature |
| --- | --- |
| F33 | iPhone/Android companion: send files, photos and text to the Mac (local network first, LocalSend-style, before any cloud) |
| F34 | Cloud share links that expire (costs money: storage and bandwidth) |
| F35 | End-to-end encrypted clipboard sync between Macs |

Droppy features we will **not** copy one-for-one: third-party brand integrations (for
example, CleanMyMac) and the MacBook camera-island integration, unless Avra asks.

## 6. Non-goals for v1

No accounts or logins (the licence key is the identity). No cloud. No iOS app. No Mac App
Store build. No Intel support: Apple Silicon only (Q4 answered).

## 7. Requirements that apply to everything

- **Minimum macOS: 26 Tahoe** (Q4 answered), because native Liquid Glass only exists there. On
  older systems we would have to recreate the glass, which Avra ruled out.
- **Performance:** idle CPU under 0.5% and memory under ~80 MB with the shelf closed.
  The shelf's first frame appears within 120 ms of the pointer reaching the notch.
- **Privacy:** clipboard and files never leave the Mac. The licence server sees only the
  key, a **salted device hash** (never the raw hardware ID), the app version and the IP
  address of the request (not stored).
  Onboarding says so plainly. No analytics in v1 (**Q12**).
- **Accessibility:** VoiceOver labels, keyboard-only use of the shelf (needs a way in
  without hover: **Q23**), and respect for Reduce Transparency, Reduce Motion and Increase
  Contrast.

## 8. Success for v1

- 100 paid licences in the first 60 days (**Q13**: Avra's target?).
- Trial-to-paid conversion of 8% or more, measured without analytics on the licence
  server as `/activate` count ÷ `/trial/start` count. Downloads come from the host's free
  page statistics. At 8%, 100 sales need about 1,250 trials, which is why the growth
  track (plan G) starts early.
- Fewer than 1 crash per 1,000 sessions.
- Refund rate under 5%.
