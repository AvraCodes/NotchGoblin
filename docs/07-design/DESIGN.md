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
- `.regular` is the default. Use `.clear` only over bright media (for example, the Now
  Playing artwork). Use `.identity` to turn glass off conditionally.
- Use tint sparingly and only to mean something (for example, a recording indicator), never
  for decoration.
- The camera area is solid black; glass starts below it ("black at the camera, glass
  below").
- Accessibility: the system adapts glass for Reduce Transparency and Increase Contrast. We
  check that our content stays readable, and we swap morphs for fades with Reduce Motion.

**When glass changes after a macOS update** (Avra mentioned "iOS 27" glass): we target
whatever the current SDK ships. The `liquid-glass` skill is verified for macOS 27; check
Apple's docs for any new 27-only options and gate them with `#available(macOS 27, *)`.

## 3. Layout and type

- The closed pill is the notch's width by its height. The open shelf is about 640 × 220 pt
  by default and grows by module. Corner radius follows the notch's curve.
- Use an 8 pt spacing scale (4 for tight spots). The type scale is SF Pro: 11/13/15/17/22,
  with `.monospacedDigit()` for timers and stats.
- Colours: system semantic colours only. There is one accent (Avra's pick, **Q7**), used for
  the selection state and the primary button.

## 4. Motion

- Default spring: `.smooth(duration: 0.35)`. Opening: `.bouncy(duration: 0.4, extraBounce:
  0.05)`. Closing is faster than opening.
- Stagger module cards by 30 ms. Nothing animates longer than 500 ms.
- Respect Reduce Motion everywhere.

## 5. What reviewers check (design-critic checklist)

- [ ] Native glass only; containers grouped; modifier order correct
- [ ] Light, dark, tinted wallpaper, busy wallpaper, full-screen app behind the shelf
- [ ] Notch on a 14" and 16" MacBook Pro, plus island mode on an external display
- [ ] Reduce Transparency, Increase Contrast, Reduce Motion, VoiceOver labels
- [ ] Text contrast over glass: 4.5:1 for body text
- [ ] Every state designed: empty, loading, error, locked (trial over), permission denied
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
