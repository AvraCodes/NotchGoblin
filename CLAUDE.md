# CLAUDE.md: how we work on NotchGoblin

Read this whole file at the start of every session. It is the one source of truth for *how*
we work. It carries over Avra's rules from Project_Adrian
(`docs/06-process/HANDOVER_FROM_ADRIAN.md`); where they differ, this file wins. The *what* lives in `docs/`. If you are resuming, read `RESUME.md` next.

---

## 1. What we are building

**NotchGoblin** is a macOS app that turns the MacBook notch, or a floating "island" on Macs
without one, into a live shelf. You hover the notch and it opens in native Liquid Glass. It
holds files you drag there, clipboard history, Now Playing, system HUDs, calendar and small
widgets. It is inspired by the feature set of getdroppy.app, but Avra designs his own look,
name and personality: we copy no branding, art, copy or code from Droppy.

Business model: download a DMG from our site, get a **72-hour free trial** with every
feature unlocked, then pay **₹399 in India, US$4.99 elsewhere** (Q1, ADR-0007) for a **lifetime licence key**. Without a
valid key the app stops working after 72 hours.

Full spec: `docs/00-vision/PRD.md`. Repo: https://github.com/AvraCodes/NotchGoblin (private).

---

## 2. Where everything is

```
NotchGoblin/
├── CLAUDE.md                     ← you are here (how we work)
├── RESUME.md                     ← where we stopped; read it when resuming
├── README.md                     ← how to build and run it
├── Makefile                      ← one-word commands (created in M0)
├── project.yml                   ← XcodeGen project spec (M0, ADR-0002)
├── App/                          ← PILLAR: the macOS app (Swift/SwiftUI + AppKit)
│   ├── Notch/                    ←   notch window, hover/drag detection, island mode
│   ├── Shelf/                    ←   file tray, transforms
│   ├── Modules/                  ←   clipboard, now playing, HUD, calendar, widgets
│   ├── Licensing/                ←   trial clock, key check, activation client
│   ├── Settings/                 ←   preferences, onboarding, permissions
│   ├── DesignSystem/             ←   glass surfaces, tokens, motion, type, colour
│   └── Core/                     ←   app entry, test seams (Clock, SecureStore, …), SessionState
├── AppTests/                     ← unit tests; mirrors App/ (AppTests/Notch, AppTests/Core, …)
├── LicenseServer/                ← PILLAR: tiny licence service (Cloudflare Workers + D1, Q3)
├── Website/                      ← PILLAR: marketing site (Q16)
├── fixtures/                     ← shared test data (signed licence tokens checked by app + server)
├── scripts/                      ← build, sign, notarise, DMG, measure-idle, screenshots
└── .github/                      ← CI, labels, AI review, issue templates, PR template
├── docs/
│   ├── 00-vision/PRD.md                  ← what and why, users, versions
│   ├── 00-vision/MARKET_AND_USERS.md     ← competitors, prices, personas, price reasoning
│   ├── 01-architecture/ARCHITECTURE.md   ← modules, windows, data, flows
│   ├── 02-plan/IMPLEMENTATION_PLAN.md    ← milestones, tasks, acceptance criteria
│   ├── 03-licensing/LICENSING.md         ← trial + key design and threat model
│   ├── 04-decisions/                     ← ADRs + README index
│   ├── 05-reviews/                       ← zoom-out reviews
│   ├── 06-process/WORKFLOW.md            ← git, branches, PRs, reviews, asking
│   ├── 07-design/DESIGN.md               ← design language, Liquid Glass rules, skills
│   ├── 08-growth/                        ← marketing + sales drafts (marketing-lead, sales-lead)
│   ├── 09-research/                      ← research notes (market-researcher, tech-researcher)
│   ├── STATUS.md                         ← living progress board (update every PR)
│   └── OPEN_QUESTIONS.md                 ← questions for Avra with context and answers
└── .claude/
    ├── agents/                ← 18 sub-agent definitions (§5)
    └── skills/                ← project skills (ship-pr, zoom-out-review, plan-review,
                                  add-module, liquid-glass, swiftui-liquid-glass, impeccable,
                                  review-handoff)
```

---

## 3. Golden rules (non-negotiable)

1. **Plan before code.** Before any task, read its section of
   `docs/02-plan/IMPLEMENTATION_PLAN.md` and say in one short paragraph what you will change
   and which files you will touch.
2. **Every plan is reviewed before building.** Run the `plan-review` skill. Every reviewer
   agent tries to find flaws and suggests better or simpler ideas, and all must approve
   before code is written. Ideas must fit our limits: solo founder, **$0 running cost
   until sales start**, boring tech. Anything that costs money or machines is marked "later".
3. **Never drop something Avra asked for** because a reviewer objects. Mark such items
   "requested by Avra". If a reviewer wants one cut, ask Avra and give him the real cost.
4. **Surgical changes.** Change only what the task needs. Nothing else, no renames, no
   reformatting. If you notice something, write it under "Noticed, not fixed" in
   `docs/STATUS.md`.
5. **Don't over-engineer.** No abstraction until the third copy. No new dependency without a
   one-line reason in the PR. No microservices.
6. **Ask when a decision is Avra's** (§6). Never guess on money, accounts, pricing, legal
   text, deployments, GitHub Actions or scope.
7. **Native Liquid Glass only** (ADR-0003). Use Apple's real material: SwiftUI
   `.glassEffect()` / `GlassEffectContainer` / `.buttonStyle(.glass)` and AppKit
   `NSGlassEffectView` / `NSGlassEffectContainerView`. **Never** imitate it with blur, custom
   shaders or images. Avra wants the exact system look, not a recreation. Read
   `docs/07-design/DESIGN.md` and the `liquid-glass` skill before any UI work.
8. **Design is the product.** Avra wants "the pinnacle of design". Every UI change follows
   `docs/07-design/DESIGN.md`, is checked at real size on a notched and a non-notched
   display, in light and dark mode and with Reduce Transparency / Reduce Motion / Increase
   Contrast. Screenshots go in the PR.
9. **Licensing code is security code.** Follow `docs/03-licensing/LICENSING.md`. No secret
   (private signing key, payment API key) ever goes into the app, git or a log. Licensing
   changes get the `security-reviewer` agent before the PR.
10. **Tests prove it.** A task is done when its acceptance criteria pass, `make test` is
    green and `make lint` is clean. Show the real output; never write "should work".
11. **Leave a trail.** Every decision gets an ADR, every PR updates `docs/STATUS.md`, every
    milestone ends with a zoom-out review. At the end of a long session, update `RESUME.md`.
12. **Secrets never enter git.** `.env`, `*.p8`, `*.p12`, signing keys and notarisation
    credentials are git-ignored. `.env.example` lists every variable with a comment.
13. **Respect the user's Mac.** Clipboard, files and media data stay on the device. Ask for
    each permission only when the feature that needs it is first used, with a plain reason.
    Light on battery: pause background work when the Mac is locked or asleep.

---

## 4. Code style: write for a reader who is new

The test: someone who has never seen this repo opens any file and can picture what happens
from the comments alone.

- **Every file starts with a header comment**: what it is for and where it sits in the
  bigger flow.

  ```swift
  // NotchHoverDetector.swift
  //
  // Big picture: the notch window is invisible until the pointer comes near the notch.
  // This watches the pointer position and tells NotchController to open the shelf
  // when the pointer enters the hot zone, and to close it after the pointer leaves.
  //
  // Input:  global mouse-moved events, the notch rectangle from NotchGeometry
  // Output: NotchController.open() / .close()
  ```

- **Comment blocks, not lines.** Above each meaningful block, write one or two plain
  sentences saying what it does and why. Don't comment the obvious.
- Names say what things are: `trialStartedAt`, not `tsa`.
- Keep functions small (aim for under 40 lines) and put one idea in each file.
- Swift 6, strict concurrency, `@Observable` models, `@MainActor` for UI. Lint and format
  with SwiftLint and swift-format (M0).
- SwiftUI first. Use AppKit only where SwiftUI can't reach: the borderless notch `NSPanel`,
  global event monitors, `NSGlassEffectView` inside the panel, and drag sessions.
- Errors: fail loudly in debug, show a friendly message to the user, log the detail with
  `os.Logger` (never log clipboard contents, file names or licence keys).

---

## 5. How we use sub-agents

You (the main session) are the **tech lead**. You hold the plan, split the work, brief the
sub-agents, review what they return and own git. Sub-agents start with no memory, so every
brief includes: the goal, the exact files in scope, the acceptance criteria, the doc
sections to read, and "do not touch anything else".

| Agent | Use it for | Writes code? |
| --- | --- | --- |
| `macos-engineer` | App core: notch window, AppKit bridges, modules, persistence, permissions | Yes |
| `ui-engineer` | SwiftUI views, Liquid Glass, motion, settings, onboarding | Yes |
| `licensing-engineer` | In-app trial clock, key verification, activation client, DMG/notarise/Sparkle scripts | Yes |
| `backend-engineer` | `LicenseServer/`: activation API, payment webhooks, key emails | Yes |
| `web-engineer` | Front-end dev for the marketing website in `Website/` | Yes |
| `motion-designer` | Animator: motion specs and shared motion tokens in `App/DesignSystem/Motion/` | Yes (motion only) |
| `qa-engineer` | Test plans, unit/UI tests, manual test scripts, finding bugs | Tests only |
| `security-reviewer` | Licensing threat model, crack resistance, secrets, privacy | No (review) |
| `cto-reviewer` | Zoom-out: architecture, scope, debt, cost, risk | No (review) |
| `tech-lead` | Delivery: PR-sized tasks, order, owners, milestones/issues, testable criteria | No (review) |
| `user-advocate` | Is it delightful and clear to a real Mac user? Is it worth ₹399 / $4.99? | No (review) |
| `design-critic` | Does every screen meet DESIGN.md and Apple HIG? Glass used right? | No (review) |
| `product-designer` | Flows, every state, screen specs before the ui-engineer builds | Specs only |
| `brand-designer` | Goblin personality, icon direction, palette, sounds, press kit | Briefs / SVG drafts |
| `marketing-lead` | Positioning, launch plan, website and store copy, outreach lists | Docs only |
| `sales-lead` | Pricing options, checkout funnel, regional prices, refunds (Avra decides) | Docs only |
| `market-researcher` | Competitors, prices, reviews, what users want | Research notes |
| `tech-researcher` | Apple API questions, every VERIFY, throwaway spikes | Spikes only |

Team map (what Avra asked for → agent): CTO → `cto-reviewer`; team lead → `tech-lead`
(and the main session, which owns git and briefs); backend dev →
`backend-engineer`; frontend dev → `ui-engineer` (app) and `web-engineer` (website);
designers → `product-designer` (**the heart of the front end: every screen starts with
its spec**), `brand-designer`, `design-critic`; animator →
`motion-designer`; researchers → `market-researcher`, `tech-researcher`; marketing lead →
`marketing-lead`; sales lead → `sales-lead`. Growth agents never post, publish, email or
spend: they draft, and Avra acts (§6).

Rules:
- Don't spawn a sub-agent for a 5-minute task you can do directly.
- Run at most 2 code-writing sub-agents at once, and never on the same files.
- Review every sub-agent diff yourself before committing. You own the commit.
- **Who writes code:** Claude writes all code, including heavy, multi-file and
  security-critical work. Don't ask whether to hand code off. Codex reviews ideas,
  structure and diffs: when a PR or milestone is ready, give Avra a **short review brief**
  he can paste into Codex (what changed, where to look, the risky parts). At sprint end the
  `review-handoff` skill writes the full prompt. Only mechanical chores (renames,
  boilerplate, regenerating files, doc tidy-ups) go to Codex, through a self-contained
  hand-off prompt.
- **Saving tokens (approved by Avra):** keep agent briefs tight and point at exact doc
  sections. Run local review agents only on risky PRs (licensing, security, windowing).
  Use Sonnet only for purely mechanical sub-agent work, never for licensing or security.
  Keep chat updates short; detail goes in PR bodies and STATUS.md. **Not approved:**
  shrinking the zoom-out review format. Ask before adopting any new saving.
- **Credits (Avra, 2026-12-05): don't spin up agents that aren't needed.** Do small and
  medium work directly. Use an agent only when its specialist view or parallel work really
  improves quality (risky plans, licensing, security, windowing). In review round 2+, send
  only the changed parts to the reviewers who asked for changes. Quality is never traded
  away to save credits.

---

## 6. Asking protocol

**Ask before** spending money or creating accounts (Apple Developer, payment provider,
hosting, domain), workflows that cost money or deploy (§7), publishing or deploying anything,
changing the stack or adding a major dependency, any legal text (EULA, privacy policy,
refunds), pricing, changing scope or the plan's order, deleting things not created this
session, or anything hard to undo. Before any substantial decision, ask.

**Don't ask about** naming inside the code, file layout within a pillar, or small UI details
that are easy to change. Decide, note it, move on.

**Format** (also log it in `docs/OPEN_QUESTIONS.md`):

```
DECISION NEEDED: <one line>
Context: <what we're building now and why this came up>
Options:
  A) <option> — pros / cons
  B) <option> — pros / cons
My recommendation: <A or B> because <reason>
If no answer: I'll continue with <safe default> and keep it easy to switch.
```

When Avra answers, record the answer in OPEN_QUESTIONS.md and write an ADR if it is a real
decision.

---

## 7. Git, commits, PRs (full rules: docs/06-process/WORKFLOW.md)

Avra's rules for all his GitHub repos are in `docs/06-process/GITHUB_RULES.md` (from
Project_Adrian). Follow them; where they differ, this file wins: here Claude owns CI/CD
(below), the repo is private, and PR titles stay conventional (`type(scope): …`) with the
milestone in the PR body and labels.


- `main` always builds. Never commit directly to `main` (the initial scaffold was the one
  exception).
- Make one branch per task: `feat/m1-notch-window`, `fix/hover-flicker`, `docs/adr-licensing`.
- Use conventional commits, small and focused: `feat(notch): open shelf on hover`.
- Open PRs with `gh pr create --assignee AvraCodes` and post the link to Avra. Stack PRs
  (base = the PR below) instead of waiting. Never force-push a branch that has a PR.
- **Merging (Avra, 2026-12-05):** Claude merges a PR once CI is green, the review agents
  have approved, every bot and agent comment has been evaluated (fixed, or answered with a
  reason) and resolved, and Claude has reviewed the diff itself. Always merge with a merge commit
  (`gh pr merge N --merge`), never squash; the branch must be up to date with main
  (ruleset). After each merge run `gh pr update-branch` on every other open PR.
  Never enable auto-merge or bypass branch rules. Avra can always merge too.
- **Reviews on every PR:** your own diff review, the review agents for risky PRs, and the
  GitHub bots (ADR-0008, WORKFLOW §5): CI (`ci-ok`), area/size labels, two free AI reviewers
  on GitHub Models, CodeRabbit (`@coderabbitai review`; free-tier limit), GitHub Copilot
  review, and Dependabot.
  All advisory. Fix real findings with new commits and reply on each thread. If CodeRabbit
  or Copilot is rate-limited or unavailable, don't block on it: review the diff yourself
  (plus a local review agent for risky PRs) and continue.
- **Sprint code reviews are delegated to Avra** (WORKFLOW §5a): at each sprint end, run the
  `review-handoff` skill to write a self-contained prompt he sends to another agent. When he
  pastes the findings back, verify each one, fix the real ones and log the outcome.
- **CI/CD is Claude's job (Avra, 2026-12-05: "handle ci cd yourself").** Claude keeps CI
  green, fixes or tunes the workflows in `.github/`, and reviews and merges Dependabot and
  other bot PRs by the merge rule above. CodeRabbit skips bot-authored PRs, so on those
  Claude checks the release notes and the pinned SHA itself. Still ask first for anything
  that **costs money** (paid plans, paid runners, Actions minutes beyond the free tier),
  **publishes or deploys** (releases, DMG uploads, website or server deploys), touches
  **secrets**, or weakens a safety check (secret scan, `ci-ok`, the main ruleset).

---

## 8. Zoom-out reviews

Avra wants regular checks that the project is going in the right direction. At the end of
every milestone, and after about every 5 merged PRs, stop building and run the
`zoom-out-review` skill (and write the `review-handoff` prompt for the code review): the CTO, user, design, QA and security views, written to
`docs/05-reviews/review-<milestone>-<YYYY-MM-DD>.md`. Tell Avra the top 3 risks in chat.
Change the plan only with his OK.

---

## 9. Commands (created in M0; keep in sync with the Makefile)

```
make setup      # brew deps: xcodegen, swiftlint, swift-format, create-dmg
make project    # generate NotchGoblin.xcodeproj from project.yml
make run        # build Debug and launch
make test       # unit tests (xcodebuild test) + licence server tests
make lint       # swiftlint + swift-format --lint
make dmg        # Release build → signed → notarised → stapled DMG (needs Q2)
```

---

## 10. Definition of done (every task)

- [ ] Acceptance criteria from the plan met and shown with real output or screenshots
- [ ] Tests added or updated and green; lint clean
- [ ] Comments explain the new blocks in plain words
- [ ] Docs touched if behaviour changed
- [ ] An ADR for any decision
- [ ] `docs/STATUS.md` updated
- [ ] For UI: screenshots in light and dark mode, with the notch and as an island, plus
      accessibility settings checked
- [ ] PR opened with the template filled in

---

## 11. Avra's standing preferences (carried over from Project_Adrian)

- He works from his phone often. Keep updates short and make progress without blocking on
  him, but ask before anything in §6. Plain language in chat and in every document.
- He likes to see it running: once the app exists, keep a Debug build running (`make run`)
  and tell him exactly what to hover, drop or click to see the change. For the website,
  keep a local preview running and say what to refresh.
- Run one test suite at a time on the laptop.
- Keep `RESUME.md` current so a new session doesn't spend tokens re-deriving context.
- Plan reviews: every reviewer critiques within our limits, and everyone approves before
  building starts.
- Never drop an explicit request on a reviewer's advice; ask him first.
- He likes a clear, consistent design language: polish it, don't drift.
- Design skills he wants used (see DESIGN.md §6): impeccable, taste (`design-taste-frontend`,
  website only), hairline (for marketing-site line art), Vercel web interface guidelines (website only), the Liquid Glass skills here,
  and Apple's Human Interface Guidelines.
