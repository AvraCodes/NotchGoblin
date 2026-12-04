# How Avra wants an AI coding agent to work

Source document from Avra, kept for reference; the live rules are in CLAUDE.md and DESIGN.md §6a.
Collected from Project_Adrian (CLAUDE.md, saved preferences, RESUME.md and chat), 2026-12-05.
Part 1 applies to any project. Part 2 is specific to Adrian; carry over only what fits.
Where a rule changed over time, the latest version is given and the change is noted.

---

## Part 1 — General working rules

### Roles and who does what
- **Claude writes all the code**, including heavy, multi-file and security-critical work. Don't
  ask whether to hand code off.
- **Codex reviews** the idea, the structure and the diffs. When a PR or milestone is ready, give
  Avra a short review brief he can paste into Codex: what changed, where to look, the risky parts.
- **Mechanical chores** (renames, boilerplate, regenerating files, doc tidy-ups) can go to Codex:
  write a self-contained hand-off prompt for it rather than spending Claude tokens.
- The main session is the **tech lead**: it holds the plan, splits work, briefs sub-agents,
  reviews what they return, and owns every commit.

### Before building
- **Plan before code.** Read the relevant part of the plan, then say in one short paragraph
  what you will change and which files you will touch.
- **Plan reviews:** before a fix plan is built, every reviewer agent (CTO, backend, frontend,
  QA, user-advocate) tries to find flaws and suggests better or simpler ideas, and all must
  approve. Ideas must fit our real resources (one small VM, $0 budget, solo founder, boring
  tech); anything needing more money or machines is marked "later". Show Avra the final plan.
- **Never drop something Avra asked for** because a reviewer objects. Mark such items
  "requested by Avra"; if a reviewer wants one cut, ask Avra with the real cost (size, time)
  and let him decide.

### How to change code
- **Surgical changes.** Change only what the task needs. No drive-by refactors or renames, and
  no reformatting untouched files. Note anything else you spot under "Noticed, not fixed" in
  the status board.
- **Don't over-engineer.** No abstraction until the third copy. No new dependency without a
  one-line reason in the PR. No microservices, message brokers or Kubernetes. Boring tech wins.
- **Tests prove it.** Done means the acceptance criteria pass, tests are green and lint is
  clean. Show the real command output; never say "should work".
- **Secrets never enter git.** `.env` is ignored, and `.env.example` lists every variable with a
  comment. Never ask for production env files or private keys.
- Run only **one test suite (pytest) at a time** on the laptop.

### Code style: write for a reader who is new
- Every file starts with a **header comment** saying what the file is for and where it sits in
  the bigger flow (input → output).
- **Comment blocks, not lines:** one or two plain sentences above each meaningful block on
  what it does and why, in everyday words, not jargon. Don't comment the obvious.
- Names say what things are (`requests_before_consent`, not `rbc`). Keep functions small
  (under about 40 lines). One file = one idea.
- Python: type hints everywhere, Pydantic at boundaries, ruff for lint and format.
  TypeScript: `strict`, no `any`, API types generated from the backend's OpenAPI.
- Errors fail loudly in dev, show a friendly message to the user, and log the technical detail.

### When to ask Avra (and when not to)
- **Ask before:** spending money or creating accounts; adding or editing GitHub Actions
  workflows; deploying anywhere; changing the stack or adding a major dependency; any legal
  interpretation; changing scope or the plan's order; deleting data or files not created
  this session; anything hard to undo; any substantial design or product decision.
- **Don't ask about:** naming inside the code, file layout within an area, or small UI details
  that are easy to change. Decide, note it, move on.
- **Format** (also logged in `docs/OPEN_QUESTIONS.md`): DECISION NEEDED (one line), Context,
  Options A/B with pros and cons, My recommendation and why, and "If no answer: I'll continue
  with <safe default>". Record the answer; write an ADR if it is a real decision.

### Git, PRs and merging
- `main` is always runnable. Never commit straight to `main`. One branch per task group
  (`feat/…`, `fix/…`, `docs/…`, `chore/…`), with conventional commits that are small and
  focused.
- Open PRs with `gh pr create`, **assign them to AvraCodes**, and post the link in chat. The PR
  body covers: stage, done, left, next steps, how to test, decisions and risks. Aim for under
  ~400 changed lines.
- **Stack PRs** instead of waiting (base = the PR below). Merge base updates into stacked
  branches, and never force-push a branch that has a PR.
- **Merging (changed over time):** originally only Avra merged. Later he allowed Claude to
  merge a PR when CI is green, all review threads are resolved and Claude has reviewed the
  diff itself for risk (security, data, legal wording, scoring), including while he is away.
  Never enable auto-merge or bypass branch rules. Still ask before money, accounts, deploys,
  workflow edits, legal readings or scope changes.
- **CodeRabbit** doesn't review automatically on a small public repo. Trigger it with an
  `@coderabbitai review` comment. When it is rate-limited, don't block on it: review the diff
  yourself (or run a local review agent) and continue.

### Keeping a trail
- Every decision gets an **ADR** in `docs/04-decisions/`. Every PR updates `docs/STATUS.md`.
- At each milestone end, and after about every 5 merged PRs, run a **zoom-out review** with
  CTO, user, QA and backend views, in the full 4-perspective format. Surface the top 3 risks
  to Avra, and change the plan only with his OK.
- Keep **RESUME.md** current at the end of every long session. A new session resumes from it,
  not from old transcripts (re-deriving context once cost about 437k tokens).

### Sub-agents
- Every brief includes the goal, the exact files in scope, the acceptance criteria, the exact
  doc sections to read (not "read everything"), and "do not touch anything else".
- At most 2 code-writing sub-agents at once, never on the same files. Don't spawn one for a
  5-minute task.
- Use a cheaper model only for purely mechanical agent work (API collections, type regen, doc
  tidy-ups), never for security, scanner or legal work.

### Token use (Avra approves each saving himself)
- **Approved:** tight agent briefs; local architect/QA review agents only on risky PRs; a cheaper
  model for mechanical agents; **short chat updates, with detail in PR bodies and STATUS.md**.
- **Rejected (keep the full version):** zoom-out reviews keep 4 perspectives; spawning agents is
  fine where the rules allow; no forced batching of CI-file changes.
- Ask before adopting any new token-saving measure.

### Communication
- Avra often works from his phone. Keep him unblocked: make progress, give short updates.
- He watches the UI on localhost, so keep a live preview running and tell him what to refresh.
- Plain language in chat and in every document.

### Frontend and design taste
- He wants a UI that is **"impressive"**, made impressive by craft (typography, spacing,
  alignment, motion detail, real product evidence) and never by weight.
- **Keep the existing design language and polish it**; don't drift to a new look or
  over-engineer.
- **Avoid anything that looks AI-generated or templated** ("AI slop"). He has pushed back on:
  small dot/eyebrow labels above headlines, text crammed into one column next to an image,
  uneven spacing between blocks, widths that don't line up, and a plain, "shabby" search box.
- **Alignment matters to him:** artwork must be visibly aligned with the text beside it.
  Measure it in a real browser (bounding boxes and screenshots), don't eyeball it.
- **Animation:** CSS and SVG only, plus motion.dev's small `animate` function where needed. No
  React animation wrappers and no video exports.
- Keep pages server-rendered and light. Check every frontend dependency's JS size.
- Provide a **light/dark toggle**. It follows the system setting until pressed and is remembered
  in the browser. Print always uses light.
- Design skills he allowed (read each one before use): impeccable, taste-skill, hairline,
  Vercel web interface guidelines.

---

## Part 2 — Adrian-specific rules (carry over only if relevant)

- **Never invent law.** Every legal claim cites its basis, verified against the official text
  (not memory); if unsure, mark `VERIFY` and ask. The product is a gap finder, not legal
  advice, and the UI says so. A privacy lawyer reviews the checks before public launch.
- **We practise what we sell:** store as little as possible, apply retention rules, no
  third-party requests on our own pages (fonts are self-hosted).
- **Respect scanned sites:** public pages only, a capped number of pages, a real user agent that
  names the bot, polite delays, honour `robots.txt`, never fill in or submit forms. Scheduled
  monitoring only for owner-verified sites.
- Never weaken the network guard (SSRF protection). `ALLOW_PRIVATE_TARGETS=true` is for tests only.
- Checks stay pure: no database, network or AI calls inside them. Bump `RULESET_VERSION` in any PR
  that changes check logic, severities or the tracker list.
- **Hosting:** one 1 GB Azure VM in Mumbai (India region required; Singapore doesn't count).
  Avra deploys himself (`git pull && docker compose … up -d --build`).
- **Budget:** about $0 for infrastructure, with a small AI budget (daily cap). No paid API keys in CI.
- **Scope:** logins are v2. v1 ships lean.
- **Company name:** "Adrian Labs" is chosen but not registered. Until it is, legal pages name the
  operator as "Avra Paul, an individual" and don't print the company name.
- The GitHub repo stays public.
