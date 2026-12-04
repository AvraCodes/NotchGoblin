---
name: plan-review
description: Use before building any milestone, feature or fix plan in NotchGoblin. Every reviewer agent critiques the plan, suggests better or simpler ideas within our limits, and must approve before code is written.
---

# Plan review

1. Write the plan (goal, files, steps, acceptance criteria, risks) into the plan doc or a
   scratch file. Mark every item that comes from a direct request by Avra as
   **requested by Avra**.
2. Brief these agents **in parallel**, each with the plan, the doc sections it needs, and this
   critic role: *"Find flaws. Propose better or simpler ideas. Limits: solo founder, $0
   running cost until sales, boring tech, macOS 26+, native glass only. Mark anything
   costlier as later. Do not cut 'requested by Avra' items; list them as questions instead.
   End with APPROVE or CHANGES NEEDED and your reasons."*
   - `cto-reviewer`: scope, architecture, risk
   - `macos-engineer` (review-only brief: "do not edit files"): feasibility on real macOS
   - `ui-engineer` (review-only) + `design-critic`: design quality, glass use
   - `qa-engineer` (review-only): testability, edge cases
   - `security-reviewer`: anything touching licensing, secrets or privacy
   - `user-advocate`: is it what users want, and worth paying for?
3. Merge the feedback, fix the plan, and send only the changed parts back to anyone who said
   CHANGES NEEDED. Repeat until everyone approves (at most 3 rounds, then take the
   disagreement to Avra).
4. Show Avra the final plan: a short summary, what changed after the reviews, and any
   questions in the CLAUDE.md §6 format. Build only after his OK.
