# RESUME: start here in a new session

_Last updated: 2026-12-05_

## Where we are
- **Planning is done.** Plan v0.2 passed three review rounds:
  - round 1: 12 agents;
  - round 2: CTO, tech lead, security, design;
  - round 3: one combined check.

  The record is in `docs/05-reviews/plan-review-2026-12-05.md`.
- **M0 so far:** #3 folders, #4+#5 XcodeGen project / Makefile / lint (no-imitated-glass
  rule proven), #6 test seams + `AppEnvironment`, #7 `NotchGeometry` (16 tests, one fixture
  measured on Avra's 13.6" MacBook Air M2). Left: #8 token fixtures, spikes S1–S7 (#9–#15).
- **Repo is public** (ADR-0009): secret scanning, CodeQL, dependency-review on. Merge
  commits only, branches must be up to date (`docs/06-process/GITHUB_RULES.md`).
- **Decided by Avra:**
  - Price: ₹399 India / US$4.99 elsewhere, lifetime (ADR-0007).
  - 72h trial, 7-day refunds.
  - Licence server: Cloudflare Workers + D1.
  - macOS 26+ on Apple Silicon only (ADR-0003).
  - Feel close to Droppy with all assets our own; brand questions are asked on the go (Q7).
- **Team:** 18 agents (CLAUDE.md §5). The `product-designer` is the heart of the front end:
  every UI milestone starts with its spec ("D first"). Skills: impeccable (vendored),
  taste (user-level, website only), the Liquid Glass skills, `review-handoff`.
- **GitHub:**
  - Milestones: Setup, M0–M7, G.
  - Labels: `area/*`, `size/*`, `type/*`, `agent/*`, `needs-avra`, `blocked`.
  - Issue templates: task, spike, bug.
  - M0 has 13 issues, #3–#15.
  - CI ported from Project_Adrian: `ci-ok`, labels, conventions, AI review, Dependabot,
    CodeRabbit config.
- **Merged:** #1, #2, #16–#22, #24, #25.

## Do next, in order
1. Read CLAUDE.md fully.
2. A zoom-out review is due (8 PRs merged since the plan review). Run it after S1, which is
   the first real windowing result.
3. #8 (fixtures, licensing-engineer, follow the test-key rules in LICENSING.md §3), then S1
   (#9) → S2 (#10, can stop the project). S3/S4 in parallel. Then S5, S6, S7.
4. Local build: Xcode 27.2 is installed. `make run DEVELOPMENT_TEAM=` builds ad hoc until
   Avra signs Xcode back in to his Apple ID (STATUS Blockers); then `make run` uses the
   Personal Team from the git-ignored `.env`.
5. End of M0: zoom-out review, `review-handoff` prompt, demo for Avra.

## Things to remember
- Save credits: use agents only where they add real quality. In review rounds 2+, send
  only the changed parts to the reviewers who asked for changes (CLAUDE.md §5).
- Sprint code reviews are delegated: write the prompt (`review-handoff`), Avra runs it
  elsewhere, and we verify and fix what he pastes back.
- The free AI reviewers (GitHub Models) currently post nothing: the endpoint returns a
  plain "OK". See STATUS "Noticed, not fixed".
- CodeRabbit skips bot PRs (Dependabot); review those yourself (release notes + pinned
  SHA). Copilot review is out of quota; don't block on it.
- The "not hackable" honesty note is in LICENSING.md §1. Walk Avra through LICENSING v0.2
  before M5.
- Test hardware: a 13.6" MacBook Air M2 with a notch (measured). Island mode is tested with
  `forceIsland`. Q27 is still open for an external display.
- After `make project`, new Swift files are picked up; running xcodebuild without it misses
  them.
- The highest-risk spike is S2 (#10): native glass in a non-key panel may look foggy. If it
  fails, stop and ask Avra. We never imitate the glass.
