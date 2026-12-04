# Design language

Avra's bar: **"the pinnacle of design"**, with **exact native Liquid Glass**. This file is
the rulebook that every UI task and the `design-critic` agent check against.

## 1. Principles

1. **It belongs to macOS.** It should feel like Apple shipped it. Use system glass, SF Pro,
   SF Symbols, system spring animations and system sounds where possible.
2. **Quiet until needed.** Closed, the app is invisible: just the notch. Open, the content
   comes first, the chrome stays light, and nothing blinks for attention.
3. **Physical motion.** Everything springs from the notch and back into it. Use one motion
   language: the pill morphs into the shelf, cards rise in with a short stagger.
4. **Our personality, in small doses.** The goblin appears only in empty states, onboarding
   and moments of delight (Q7), never in the middle of a task.
5. **Droppy as the feel reference (Q7, Avra 2026-12-05).** Where this file leaves a choice
   open, match how Droppy feels: layouts, density, interactions and motion. Never copy its
   icon, illustrations, words or assets. Ask Avra about brand choices as they come up (accent
   colour, sounds, icon, how much goblin). Log each answer in OPEN_QUESTIONS.md.

## 2. Liquid Glass rules (from Apple's guidance; see the skills)

- **Use the real thing only:** SwiftUI `.glassEffect(_:in:)`, `GlassEffectContainer`,
  `.buttonStyle(.glass / .glassProminent)`, `glassEffectID` for morphs, and AppKit
  `NSGlassEffectView` / `NSGlassEffectContainerView`. Never use blur, `Material` or shader
  imitations in place of glass. Avra rejected recreations.
- Glass is for the **navigation and control layer** (the shelf surface, its controls, the
  pill). Content (file thumbnails, album art, clipboard rows) sits *on* glass and is not
  glass itself.
- Glass can't sample other glass, so group nearby glass in **one `GlassEffectContainer`**.
  Apply `.glassEffect` **after** layout and appearance modifiers.
- Use `.regular` everywhere in v1. `.clear` has no adaptive behaviour, so it breaks Reduce
  Transparency and Increase Contrast. Use `.identity` to turn glass off conditionally.
  While the shelf is closed, no glass view exists at all.
- Use tint sparingly and only to mean something (for example, a recording indicator), never
  for decoration.
- The camera area is solid black. **Closed = only the black notch shape, no glass.** On a
  display without a notch, the closed island is a small black pill of the same shape
  (spec in `notch-and-island.md`), and it shows hover with a subtle grow. No glass there
  either.
  Opening, the glass shelf grows out from under the black cap, which is drawn on top inside
  the same container. Spike S2 confirms this on real hardware, along with how glass looks
  in a non-key panel. If it looks foggy when inactive, we stop and ask Avra. We never
  imitate the glass.
- Accessibility: the system adapts glass for Reduce Transparency and Increase Contrast. We
  check that our content stays readable, and we swap morphs for fades with Reduce Motion.

**When glass changes after a macOS update** (Avra mentioned "iOS 27" glass): we target
whatever the current SDK ships. The `liquid-glass` skill is verified for macOS 27; check
Apple's docs for any new 27-only options and gate them with `#available(macOS 27, *)`.

## 3. Layout and type

- The closed pill is the notch's width by its height. The open shelf is about 640 × 220 pt
  by default and grows by module. Corners are **concentric**
  (`ConcentricRectangle` / `.containerConcentric`), and the black cap blends into the
  shelf's top edge.
- Use an 8 pt spacing scale (4 for tight spots). Type uses **semantic system text styles**
  (`.caption`, `.callout`, `.body`, `.headline`, `.title3`), never raw point sizes, with
  `.monospacedDigit()` for timers and stats. Hit targets are at least 28 × 28 pt.
- Exact sizes per screen (the 14", the 16", the island pill, the shelf per module, overflow,
  thumbnail and row sizes, SF Symbol weight and scale) live in `Tokens.swift` and the specs
  in `docs/07-design/specs/`. The product-designer writes them in each milestone's D task.
- Colours: system semantic colours only. There is one accent (Avra's pick, **Q7**), used for
  the selection state and the primary button.

## 4. Motion

- Default spring: `.smooth(duration: 0.35)`. Opening: `.bouncy(duration: 0.4, extraBounce:
  0.05)`. Closing: `.smooth(duration: 0.25)`.
- "Opens in under 120 ms" means the **first frame** appears within 120 ms of the pointer
  entering the hot zone. The spring may take longer to settle.
- Stagger module cards by 30 ms. Nothing animates longer than 500 ms. Nothing animates
  while idle.
- With Reduce Motion: `.glassEffectTransition(.materialize)` plus a 0.15 s opacity fade,
  with no bounce and no morph.
- The `motion-designer` owns the motion tokens in `App/DesignSystem/Motion/`.

## 5. What reviewers check (design-critic checklist)

- [ ] Native glass only; containers grouped; modifier order correct
- [ ] Light, dark, tinted wallpaper, busy wallpaper, full-screen app behind the shelf
- [ ] Notch on a 14" and 16" MacBook Pro, plus island mode on an external display
- [ ] Reduce Transparency, Increase Contrast, Reduce Motion, VoiceOver labels
- [ ] Text contrast over glass: 4.5:1 for body text, checked on the **three test
      wallpapers** (plain white, plain black, a busy photo), sampled from screenshots
      with Accessibility Inspector's contrast checker. Text uses `.primary` / `.secondary`
      hierarchical styles
- [ ] Every state in §7 designed and screenshotted
- [ ] The spec in `docs/07-design/specs/` was approved before the code was written
- [ ] Screenshot matrix: light/dark × notch/island × Reduce Transparency / Increase
      Contrast / Reduce Motion (`make screenshots` with `-forceIsland` / `-forceOpen`)
- [ ] Nothing feels like a web page in a window

## 6. Skills to use (Avra's list: use the best design tools available)

| Skill | Where | Use for |
| --- | --- | --- |
| `liquid-glass` (rshankras, MIT, macOS 27-verified) | `.claude/skills/liquid-glass` | SwiftUI and **AppKit** glass APIs, rules, widgets |
| `swiftui-liquid-glass` (Dimillian, MIT) | `.claude/skills/swiftui-liquid-glass` | The review and implementation checklist for glass |
| `impeccable` (pbakaus, Apache-2.0) | `.claude/skills/impeccable` (vendored copy, travels with the repo) | Design critique, polish and audit of every screen, native included; also the marketing site |
| `design-taste-frontend` ("taste", Leonxlnx, MIT, pinned at 952435f) | user-level skill `~/.claude/skills/design-taste-frontend` (39 MB, so not vendored) | **Marketing website only.** It is a web skill with a browser "finish gate"; never use it for the app's SwiftUI |
| `frontend-design` | plugin skill | A clear aesthetic direction for the website and the onboarding |
| `hairline-create` / `hairline-adopt` | user-level skills | Line-art figures for the **marketing website** (not inside the app) |
| `web-interface-guidelines` (Vercel) | user-level skill | The marketing website only |
| `design:accessibility-review`, `design:ux-copy` | plugin skills | Accessibility audit, microcopy, paywall wording |
| `figma:figma-swiftui` | plugin skill | If Avra makes Figma designs, turn them into SwiftUI |
| Apple Human Interface Guidelines | developer.apple.com/design | Final authority over all of the above |

Skills found but **not** added (read, and they overlap): haider-nawaz/liquid-glass-skill (MIT
in plugin.json but no licence file), xenitV1/liquid-glass-skill (cross-platform, web-first).

## 6a. Taste rules Avra set on Project_Adrian (apply to the app and the website)

- **Impressive through craft, never weight:** typography, spacing, alignment, motion detail
  and real product evidence (real screenshots and recordings, never fake UI).
- **Keep the design language and polish it.** Don't drift to a new look.
- **No "AI slop" or templated look.** He has rejected:
  - small dot or eyebrow labels above headlines;
  - text crammed into one column next to an image;
  - uneven spacing between blocks;
  - widths that don't line up;
  - plain, "shabby" inputs such as a bare search box.
- **Alignment is measured, not eyeballed:** artwork lines up visibly with the text beside
  it. Check bounding boxes and screenshots: Xcode's view debugger for the app, a real
  browser for the site.
- **Website only:**
  - Animation is CSS and SVG only, plus motion.dev's small `animate` function where needed.
    No React animation wrappers, no video exports for UI motion.
  - Pages are server-rendered or static and light. Check each dependency's JS size.
  - Fonts are self-hosted; no third-party requests on our own pages.
  - A light/dark toggle that follows the system until pressed and is remembered in the
    browser. Print always uses light.

## 7. States (every one needs a design before its milestone)

| State | Milestone | What the user can do |
| --- | --- | --- |
| Closed (black notch / island pill) | M1 | Hover, drop a file, right-click for Settings / Licence / Quit |
| First run (welcome card, "drop a file here") | M1 | Drop a first file, open Settings |
| Keyboard / VoiceOver open and focus | M1 | Open the shelf with the hotkey (Q23) or the menu bar icon, move with arrows, act with Return |
| Settings | M1 | Choose modules, displays, hover delay, launch at login, licence |
| Drop strip during a drag | M2 | Drop to shelve |
| Dragging a file out | M2 | Drop it in any app; the shelf stays open until the drop ends |
| Empty shelf | M2 | Read the goblin's one-line hint |
| Shelf with files / a missing file | M2 | Drag out, Quick Look, reveal, remove, relink |
| Permission needed / denied | M1–M4 | See why, open System Settings, carry on without it |
| Module loading / error / offline | M3–M4 | Retry, or ignore it |
| Trial notice (24h, 2h) | M5 | Buy, dismiss |
| Locked (trial over or key revoked) | M5 | Get files back, read or export clipboard, buy, enter or paste a key |
| Locked while the shelf is open | M5 | The open shelf morphs to the locked state; nothing in progress is lost |
| Key invalid / seats full / offline at activation | M5 | Fix the key, move the licence, try again later |
| Update available | M6 | Install now or later |

## 8. Distinctiveness (Q7: "close to Droppy" without copying)

Avra wants the feel close to Droppy's. That is allowed. Copying its look is not, and it
would invite a trade-dress claim. Before each UI milestone ends and again before launch:
- [ ] Nothing was traced from Droppy screenshots. Layouts are designed from our specs.
- [ ] Our own shelf shape and proportions, accent, icon, sounds, empty states and words.
- [ ] A side-by-side check against Droppy's current site: no screen could be mistaken for
      theirs.
- A lawyer's review is **later** (it costs money).
