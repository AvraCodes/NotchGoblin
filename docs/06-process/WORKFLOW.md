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
6. **PR** (`ship-pr` skill): template filled in, then reviews (your own diff review, the
   bots in §5, CodeRabbit if available).
7. **Fix findings** with new commits and reply on every thread.
8. **Merge** (Avra, or Claude under CLAUDE.md §7 rules).
9. **Zoom-out review** at the end of each milestone and every ~5 merged PRs, plus the
   `review-handoff` prompt for Avra's external code review (§5a).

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

## 5. GitHub automation (ADR-0008, set up like Project_Adrian at Avra's request)

All bots are **advisory**: they comment and label, they never merge. Only `ci-ok` blocks
(the main ruleset below). Claude owns CI/CD and merges by CLAUDE.md §7; Avra can merge too.

| Bot | File | What it does | Cost |
| --- | --- | --- | --- |
| Labels | `.github/workflows/labels.yml` + `.github/labeler.yml` | `area/…` labels from the files a PR touches, one `size/…` label from changed lines | Seconds of free Linux minutes |
| CI | `.github/workflows/ci.yml` (ported from Adrian) | `changes` finds touched pillars; `app` = `make lint` + `make test` on macOS (only when App/project files change); `server` = typecheck + vitest; `website` = build; `conventions` = conventional commits, STATUS.md touched (or `skip-status`), no secret/signing files, no imitated glass (`.github/scripts/check-conventions.sh`); `ci-ok` = the one check to require | Linux jobs: seconds. macOS job: 10x minutes, so it runs only when app files change |
| GitHub Copilot review | requested on each PR (`gh pr edit N --add-reviewer @copilot`) | A second AI code review | Needs a Copilot plan with code review; skipped quietly if not available |
| AI review | `.github/workflows/ai-review.yml` + `.github/scripts/ai_review.py` | Two reviewers (the `cto-reviewer` and `qa-engineer` personas) on GitHub Models, one comment each | Free (GitHub Models free tier) |
| CodeRabbit | `.coderabbit.yaml` (the app must be installed on the repo) | Summary + review on PRs into main; re-review with `@coderabbitai review`. Skips bot PRs (Dependabot): Claude reviews those itself | Free tier, rate-limited; ask Avra before paying |
| Dependabot | `.github/dependabot.yml` | Monthly grouped update PRs (Actions now; Swift/npm when those folders exist) | Free |

Labels: `area/*` (one per pillar), `size/XS…XL` (L and XL mean "consider splitting"),
`type/task`, `type/spike`, `bug`, `agent/<owner>`, `needs-avra`, `blocked`, `plan-review`,
and `skip-status` (a tiny fix that may skip the STATUS.md rule). Issue templates: task,
spike, bug (`.github/ISSUE_TEMPLATE/`).

**Main ruleset** ("main: require ci-ok", id 28784590, active since 2026-12-05): changes reach
main only by PR; `ci-ok` must pass; every review thread must be resolved; no deleting or
force-pushing main. Branches must be up to date with main before merging (Avra's GitHub
rules, `GITHUB_RULES.md` §6). Approvals are not required (solo founder). Merges use merge
commits, never squash. The repo is public (Avra, 2026-12-05), so these are on for free: the `dependency-review` CI
job, CodeQL default setup, secret scanning with push protection, and Dependabot alerts and
security fixes. Watch the free Actions minutes (Settings › Billing); if the macOS job
eats too many, run it only on PRs into main.

## 5a. Code review after each sprint (delegated by Avra)

After each sprint (a milestone, or about 5 merged PRs), Claude **does not** spend credits
running a big code review itself. It runs the `review-handoff` skill, which writes a
self-contained prompt to `docs/05-reviews/handoffs/<sprint>-<YYYY-MM-DD>.md` and posts it
to Avra. Avra sends it to another agent. That agent reports its findings in a fixed format.
Avra pastes the findings back, and Claude verifies each one, fixes the real ones with new
commits and logs the result in the same file. Zoom-out reviews (CLAUDE.md §8) still run here.

## 6. Asking Avra
CLAUDE.md §6. Log every question in `docs/OPEN_QUESTIONS.md`.

## 7. Resuming
At the end of a long session, update `RESUME.md`: where we stopped, open PRs and branches,
what's next, what is waiting on Avra. A new session reads CLAUDE.md, then RESUME.md, and
nothing else unless needed.
