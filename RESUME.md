# RESUME: start here in a new session

_Last updated: 2026-12-05_

## Where we are
- **Planning is done.** Plan v0.2 passed three review rounds:
  - round 1: 12 agents;
  - round 2: CTO, tech lead, security, design;
  - round 3: one combined check.

  The record is in `docs/05-reviews/plan-review-2026-12-05.md`. No app code yet.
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
- **Merged:** #1 (plan, docs), #2 (CI and bots), #16 (Avra's Project_Adrian rules, now in
  CLAUDE.md and DESIGN.md §6a; the source is `docs/06-process/HANDOVER_FROM_ADRIAN.md`).

## Do next, in order
1. Read CLAUDE.md fully.
2. CodeRabbit is enabled, Q31 is yes, and the main ruleset (requires `ci-ok`, resolved
   threads) is live. Claude owns CI/CD (CLAUDE.md §7).
3. Start M0 with issue #3 (folder skeleton). Follow the M0 table in IMPLEMENTATION_PLAN:
   one branch and one PR per issue, `Closes #n`, milestone and labels set.
4. Before the spikes (#9–#15), ask Avra Q27: which Macs and displays he can test on.
5. At the end of M0: zoom-out review, then the `review-handoff` prompt for Avra's external
   code review, then a demo for Avra.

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
- The highest-risk spike is S2 (#10): native glass in a non-key panel may look foggy. If it
  fails, stop and ask Avra. We never imitate the glass.
