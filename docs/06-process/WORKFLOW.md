# Workflow: git, PRs, reviews, asking

## 1. Branches
- `main` always builds and is changed only through PRs.
- One branch per task group, cut from the latest `main`: `feat/<milestone>-<topic>`,
  `fix/<topic>`, `docs/<topic>`, `chore/<topic>`, `spike/<topic>` (spikes are never merged;
  their findings go into an ADR).
- Use git worktrees for parallel agents: `git worktree add ../ng-wt/<topic> -b <branch>`.

## 2. Commits
Conventional Commits: `<type>(<pillar>): <what changed, in plain words>`.
Types: feat, fix, docs, test, refactor, chore, ci, perf, build, revert.
Pillars: notch, shelf, clipboard, media, hud, calendar, widgets, licensing, server, design,
settings, release, docs, repo.
Never commit secrets, `.env`, signing material, `*.xcodeproj` (it is generated), DerivedData,
or DMGs.

## 3. Every step is checked
1. **Plan:** read the plan section and write a one-paragraph plan.
2. **Plan review** (`plan-review` skill) for anything bigger than a small fix: every reviewer
   critiques it within our limits, and all of them approve.
3. **Build:** with tests and comments.
4. **Self-verify:** `make lint`, `make test`, run the app, take screenshots for UI.
5. **Specialist review before the PR:** `security-reviewer` for licensing or secrets,
   `design-critic` for UI, `qa-engineer` for risky logic.
6. **PR** (`ship-pr` skill): template filled in, then reviews (your own diff review, CI,
   CodeRabbit if available).
7. **Fix findings** with new commits and reply on every thread.
8. **Merge** (Avra, or Claude under CLAUDE.md §7 rules).
9. **Zoom-out review** at the end of each milestone and every ~5 merged PRs.

## 4. Pull requests
- `gh pr create --base <main or the PR below> --assignee AvraCodes` with
  `.github/pull_request_template.md`. Stack PRs instead of waiting. Merge base updates into
  stacked branches; never force-push a branch that has a PR.
- Title: a conventional commit line, `type(pillar): change in plain words` (the milestone
  goes in the PR's milestone field, not the title). Aim for under ~400 changed lines.
- **Every PR closes an issue** (`Closes #n` in the body) and carries the issue's milestone
  and labels. Every task in the plan is a GitHub issue (template: task, spike or bug) with
  a milestone, `area/*`, `type/*`, the owner `agent/*` label and a size.
- **Spikes** are closed by an ADR PR, never by merging the spike branch.
- Each milestone ends with a **demo** for Avra: a 30-second screen recording or
  screenshots of what now works.
- Post the link to Avra with three lines: what it does, how to test, what he must decide.
- If `gh pr edit --base` fails (Projects-classic GraphQL error), use
  `gh api -X PATCH repos/AvraCodes/NotchGoblin/pulls/N -f base=main`.

## 5. GitHub automation
No workflows exist yet. **Ask Avra before adding any** (CI build/test on macOS runners uses
paid minutes on private repos, so check the free allowance first). Planned required checks
once approved: build, test, lint, conventions (commit format + STATUS.md touched).

## 6. Asking Avra
CLAUDE.md §6. Log every question in `docs/OPEN_QUESTIONS.md`.

## 7. Resuming
At the end of a long session, update `RESUME.md`: where we stopped, open PRs and branches,
what's next, what is waiting on Avra. A new session reads CLAUDE.md, then RESUME.md, and
nothing else unless needed.
