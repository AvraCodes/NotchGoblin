---
name: add-module
description: Use when adding or changing a NotchGoblin shelf module or widget (clipboard, now playing, HUD, calendar, timers, etc.): walks through the PRD entry, plan review, permissions, module code, glass UI, tests and docs in the right order.
---

# Adding a module

1. **PRD:** find the feature number (F#) and version in `docs/00-vision/PRD.md`. If it
   isn't there, ask Avra (scope).
2. **Feasibility:** which macOS APIs does it need? Are they public on macOS 26+? Which
   permission does it need? Anything private or uncertain → a spike first, then an ADR.
3. **Plan** in IMPLEMENTATION_PLAN.md with acceptance criteria → `plan-review` skill.
4. **Code** in `App/Modules/<Name>/`: `<Name>Module.swift` (conforms to `ShelfModule`), a
   model, a service, compact and expanded views. No imports from other modules. `start()`
   and `stop()` pause all work when the shelf is closed or the Mac is locked.
5. **UI** with the `liquid-glass` skill and DESIGN.md: content on glass, not glass content.
   Design every state: empty, loading, error, permission denied, trial locked.
6. **Permission:** ask at first use with a one-sentence reason; handle denial gracefully.
7. **Tests:** service logic with Swift Testing; add the module to QA's manual script; check
   the idle CPU impact.
8. **Licence:** the module checks `LicenseGate` before it runs.
9. Settings toggle, STATUS.md, then `ship-pr`.
