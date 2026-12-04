# Rules for maintaining Avra's GitHub (github.com/AvraCodes)

Everything Avra decided about repos, PRs, reviews, CodeRabbit, Dependabot, labels and CI,
collected from Project_Adrian (WORKFLOW.md, ADR-0016, ADR-0017, OPEN_QUESTIONS Q6–Q8, the
`.github/` config, `.coderabbit.yaml` and chat), 2026-12-05. Where a rule changed over time,
the current version is given and the change is noted.

---

## 1. Accounts and permissions
- Claude Code pushes and opens PRs **with Avra's own account** (`AvraCodes`). There is no
  separate bot account (Avra declined one).
- Because of that, GitHub can't record Avra "approving" a PR. **The merge is his approval.**
  There is no approval label and no required approvals (zero, by design).
- The repo is **public** (Avra's choice), which makes Actions minutes, CodeQL and Dependabot free.
- **Ask Avra first before:** adding or editing anything in `.github/workflows/`, rulesets, branch
  protection, secrets, repo settings, GitHub Apps, or anything that costs money or creates an
  account. Editing the PR template is fine without asking.
- **Never put** the user's email, secrets, `.env` files, production env files or keys in a
  repo, commit, PR or comment.

## 2. Branches
- `main` is always runnable and only changes through merged PRs. **Never commit directly to
  `main`.**
- One branch per task group, cut from the latest `main`: `feat/<milestone>-<topic>`,
  `fix/<topic>`, `docs/<topic>`, `chore/<topic>`, `test/<topic>`. Keep branches short-lived
  (1–2 days).
- **Never force-push a branch that has a PR.** To update one, merge the base into it.
- Branches are deleted automatically after merge.

## 3. Commits
- **Conventional Commits** (checked in CI): `type(scope): what changed, in plain words`,
  present tense, one logical change each. An optional body explains why.
- Types: `feat`, `fix`, `docs`, `test`, `refactor`, `chore`, `ci` (also `perf`, `build`,
  `revert`). Scopes are the project's areas (Adrian: `web`, `api`, `db`, `worker`, `scanner`,
  `checks`, `ai`, `reporting`, `fixtures`, `bruno`, `docs`, `repo`).
- Commit only when the step works and tests pass. Never commit `.env`, secrets,
  `node_modules`, `.venv`, screenshots from real sites, or generated media.
- End commit messages with the AI co-author line the harness provides.

## 4. Pull requests
- Open with `gh pr create --base <base> --assignee AvraCodes`, filling in
  `.github/pull_request_template.md`:
  - What this PR does
  - Stage (milestone and %)
  - Done
  - Left in this milestone
  - Next steps
  - How to test (exact commands)
  - Decisions made (ADR / question links)
  - Risks / open questions
  - Screenshots for UI changes
  - The checklist
- **Title:** the change in plain words, with the milestone (e.g. `M2: scanner captures forms…`).
- **Size:** aim for under ~400 changed lines, excluding generated files. Split bigger work.
- **Every PR updates `docs/STATUS.md`** (CI enforces it; a tiny fix can carry the
  `skip-status` label, and Dependabot PRs are exempt).
- **Post the PR link to Avra** in chat with a short summary.
- **Stacked PRs:** don't wait for review. Open the next PR with the previous PR's branch as
  its base. When a base updates, merge it into the branches above. When the PR below merges,
  retarget the next one to `main` (`gh pr edit N --base main`) and merge `main` into it.
- Note any new dependency with a one-line reason in the PR. Say so in the PR when a
  versioned rule set (Adrian: `RULESET_VERSION`) is bumped.

## 5. Merging
- **Original rule (ADR-0017, Q7):** only Avra merges, by hand.
- **Current rule (Avra, later):** Claude may merge a PR itself, including while Avra is away
  ("keep going, auto eval and proceed"), when **all** of these hold:
  1. every required CI check is green;
  2. every review thread is resolved (fix real findings with a new commit; answer wrong
     ones with evidence, then resolve);
  3. Claude has reviewed the diff itself for risk: security, data, legal wording, scoring;
  4. the branch is up to date with `main`.
- **Since CodeRabbit's free limit ran out (2026-12-04):** merge on Claude's own diff review
  plus green CI without waiting for CodeRabbit. Retry CodeRabbit when reviews are available.
- **How:** use "Create a merge commit" (`gh pr merge N --merge`), never squash, so stacked
  PRs stay clean. Stacked PRs have been merged with the `merge-async` REST endpoint pinned
  to the head SHA. Merge stacks **in order**, bottom first.
- **Never** enable auto-merge, never bypass the ruleset, never merge red CI.
- **Still ask Avra** before merging anything involving money, accounts, deploys,
  workflow edits, legal readings or scope changes.
- **After each merge:** run `gh pr update-branch` on every other open PR, so it is retested
  against the new `main` (the ruleset requires PRs to be up to date).

## 6. Protected `main` (ruleset)
- Changes only through PRs. No force pushes, no deleting `main`.
- Required checks must pass, and the **branch must be up to date with `main`**, so every PR
  is tested against exactly what it lands on. (GitHub's merge queue isn't available on
  personal-account repos, so this is the substitute.)
- Review conversations must be resolved before merging.
- Zero required approvals (one account; see §1). Revisit when a second human joins.
- Required checks (Adrian):
  | Check | Proves |
  | --- | --- |
  | `backend` | ruff clean; migrations up/down/up; models match migrations; pytest green |
  | `web` | eslint, tsc, `next build` |
  | `contract` | generated API types match the API |
  | `e2e` | DB + API + worker start; every Bruno request passes |
  | `conventions` | commit format; STATUS.md updated; rule-set version bumped when needed |
  | `dependency-review` | no new dependency with a known high-severity vulnerability |
- CI also runs on every push to `main`, and those runs are never cancelled.

## 7. Reviews
- **Who reviews every PR:**
  - **Architect agent** (CTO persona): `review-architect` check + comments.
  - **QA agent** (review-only): `review-qa` check + comments.
  - **CodeRabbit:** advisory comments.
  - **Avra** (or Claude, under §5): decides and merges.
- **In-CI AI reviewers** (`ai-review.yml`) were meant to run free on GitHub Models with the
  workflow token, but GitHub Models answered "OK" to everything, so **Avra parked them**
  (Q8). No paid API keys in CI: Avra's total AI budget was $25.
  - Meanwhile Claude runs the architect and QA agents locally and posts their findings,
    **only on risky PRs** (security, scanner, checks, legal); routine PRs rely on CI and
    CodeRabbit.
- **Reviewer safety** (public repo): the persona, rules and review script come from the
  *target* branch, so a PR can't rewrite its own reviewer. The model gets no tools and the
  checkout doesn't keep the token. Third-party actions are pinned to commit SHAs.
- **Handling findings:**
  - Fix every real one with a new commit and reply on the thread.
  - If one is wrong, reply with evidence instead of changing code.
  - Resolve threads afterwards (`gh api graphql` on `reviewThreads` → `resolveReviewThread`).
- **Codex as reviewer:** when a PR or milestone is ready, give Avra a short brief he can paste
  into Codex: what changed, where to look, the risky parts.
- **Workflow-editing PRs:** a PR that changes `.github/workflows/` runs its own edited
  workflows, so Avra reads those diffs himself (they carry `area/ci`).

## 8. CodeRabbit
- Config: `.coderabbit.yaml`.
  - `profile: chill`: real problems only, not style nits (linters handle those).
  - `request_changes_workflow: false`: advisory, never blocks.
  - `auto_incremental_review: false`, `drafts: false`, `poem: false`, a collapsed walkthrough,
    and a high-level summary.
  - **Path instructions** hold each area to house rules: pure checks plus rule-set bump; never
    weaken the SSRF guard; file header comments; design tokens only in the web app (no
    hard-coded colours, gradients, glassmorphism, emoji or "Powered by AI" badges); workflow
    safety (untrusted PR data, permissions, `pull_request_target`, unpinned actions).
- **In practice it does not auto-review** this repo (small public repo). Trigger it by
  commenting **`@coderabbitai review`** on the PR. It reviews PRs into `main`; it won't
  re-review commits it skipped.
- It is often rate-limited (free plan, about one review per 30 min). **Don't block on it.**
  When it's unavailable, run a local code-review agent with the diffs as files, then continue.

## 9. Dependabot and security
- **Version updates** (`.github/dependabot.yml`): **monthly**, **one grouped PR per
  ecosystem**:
  - Python via `uv` (`/backend`): group `python-deps`
  - npm (`/apps/web`): group `web-deps`
  - GitHub Actions (`/`): group `actions`
  - Commit prefix `chore(deps)`.
- **Deliberately ignored majors** (planned as separate upgrades): `next`, `eslint-config-next`,
  `eslint`, `typescript`.
- **Security updates** arrive as soon as an advisory is published (enabled in repo settings).
- Every Dependabot PR goes through CI like any other and is exempt from the STATUS.md rule.
- **Other free security features on:**
  - CodeQL default setup (Python, TypeScript, Actions); not a blocking rule yet, revisit after
    seeing its noise.
  - Dependabot alerts.
  - Secret scanning with push protection.
  - The `dependency-review` required check.

## 10. Labels
- Applied automatically by `.github/workflows/labels.yml`. **Informational only; they never
  block a merge.**
- **`area/<pillar>`** from changed paths (`.github/labeler.yml`), synced so stale ones are
  removed: `area/api`, `area/db`, `area/worker`, `area/scanner`, `area/security`
  (network-guard files), `area/checks`, `area/ai`, `area/reporting`, `area/web`,
  `area/fixtures`, `area/bruno`, `area/tests`, `area/docs`, `area/ci`.
- **`size/…`**, one per PR, from added + deleted lines excluding generated files (lockfiles,
  generated API types):
  - XS: under 50
  - S: under 150
  - M: under 400
  - L: under 1000
  - XL: 1000 or more

  L and XL signal "probably split this".
- **`skip-status`**: added by hand to waive the STATUS.md rule for a tiny fix.
- An approval label was tried and **dropped** (with one account an agent could add it).

## 11. Housekeeping
- Keep `docs/STATUS.md` (progress board) and RESUME.md (session hand-off) current.
- Log every question to Avra in `docs/OPEN_QUESTIONS.md` with a number, and write an ADR in
  `docs/04-decisions/` for every real decision.
- After every ~5 merged PRs or each milestone, run a zoom-out review (CTO, user, QA, backend)
  and surface the top 3 risks.
- Use the `gh` CLI for all GitHub work. Write `@name` only for real users you mean to notify.
