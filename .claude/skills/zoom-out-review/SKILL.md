---
name: zoom-out-review
description: Use at the end of each NotchGoblin milestone and every ~5 merged PRs: steps back to review the project from the CTO, user, design, QA and security views and surfaces the top risks to Avra.
---

# Zoom-out review (full format: Avra declined shortening it)

1. **Gather facts yourself:** milestone and %, PRs merged since the last review, `make test`
   output, OPEN_QUESTIONS, STATUS, and current screenshots of the app.
2. **Run these in parallel** with that fact sheet: `cto-reviewer`, `user-advocate`,
   `design-critic`, `qa-engineer` (runs the tests and the manual script),
   `security-reviewer`.
3. **Write** `docs/05-reviews/review-<milestone>-<YYYY-MM-DD>.md` using the template in
   `docs/05-reviews/README.md`. Merge duplicates and stay specific.
4. **Pick the top 3 risks** with an action each. Scope, order or stack changes go to Avra as
   DECISION NEEDED.
5. **Update** STATUS.md ("Last review"), commit on `docs/review-<milestone>`, open a small
   PR.
6. **Tell Avra:** where we are, the top 3 risks and the decisions needed.
