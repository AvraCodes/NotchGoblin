---
name: ship-pr
description: Use when a NotchGoblin task group is finished: verifies, gets specialist reviews, commits, pushes and opens a pull request with a full progress update for Avra.
---

# Shipping a pull request

1. **Verify for real:** `make lint`, `make test`, `make run`. For UI, take screenshots in
   light and dark mode, notch and island, and with the accessibility settings on.
2. **Review your own diff** (`git diff main...HEAD`): remove debug code, stray files and
   unrelated changes. Every new block has a plain-English comment.
3. **Specialist review before pushing:** `design-critic` for UI, `security-reviewer` for
   licensing/server/release, `qa-engineer` for risky logic. Fix must-fix items.
4. **Docs:** update `docs/STATUS.md`, any changed docs, and ADRs for decisions.
5. **Commits** follow WORKFLOW.md §2. Squash noise commits before the first push.
6. Push and open the PR:
   `gh pr create --base <main or the PR below> --assignee AvraCodes --title "type(pillar): …" --milestone "<milestone>"` (body says `Closes #<issue>` --body-file <filled template>`
7. **Reviews:** watch `gh pr checks`. Comment `@coderabbitai review` if CodeRabbit is
   available. Fix real findings with new commits, reply to and resolve every thread.
8. **Tell Avra:** the link plus three lines (what, how to test, what he must decide).
   Merge only under the CLAUDE.md §7 rules.
9. If this finishes a milestone or is the ~5th PR since the last review, run
   `zoom-out-review`.
