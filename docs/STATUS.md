# Status

_Last updated: 2026-12-05_

## Milestone progress

| Milestone | State |
| --- | --- |
| Setup (docs, agents, skills, workflow) | Done: PR #1 (plan) and PR #2 (CI, bots) merged |
| Plan review (all reviewer agents) | **Done**: 3 rounds, approved; record in `docs/05-reviews/plan-review-2026-12-05.md` |
| M0 Foundations + spikes | Ready: 13 issues (#3–#15) in GitHub milestone M0 |
| M1–M7 | Not started |

## Done
- Initial scaffold: CLAUDE.md, docs, 8 agents, 6 skills, PR template.
- Team and skills (2026-12-05): 9 new agents (marketing, sales, backend, web, product/brand/motion
  design, market and tech research), impeccable vendored, taste installed user-level (ADR-0006).
- Market and users research: `docs/00-vision/MARKET_AND_USERS.md`. Price set: ₹399 India / US$4.99 elsewhere, lifetime (Q1 answered, ADR-0007).

## In progress
- M0 #4 + #5 (one PR): `project.yml`, agent app entry, entitlements, Makefile, SwiftLint
  with the no-imitated-glass rule, swift-format. Built and tested by CI's macOS job: this Mac
  has no Xcode yet (Blockers).
- Done 2026-12-05: repo made public by Avra. Turned on secret scanning + push protection,
  Dependabot alerts and security fixes, CodeQL default setup; added the `dependency-review`
  CI job. History scanned: no secrets or private emails.
- Done 2026-12-05: adopted Avra's GitHub rules (`docs/06-process/GITHUB_RULES.md`): merge
  commits only, up-to-date branches required. #17–#19 were squashed before this.
- Done 2026-12-05: Dependabot #17 (setup-node v7.1.0) merged after Claude's review; Claude
  now owns CI/CD (CLAUDE.md §7).

## Next
1. M0, in issue order: #3 skeleton → #4 project → #5 lint / #6 seams → #7 NotchGeometry →
   #9 S1 → #10 S2 (critical: can stop the project), with #11 S3 / #12 S4 in parallel, then
   #13 S5, #14 S6, #15 S7.
2. Answers needed from Avra: Q27 (test hardware) before the spikes; Q19/Q20 after S3/S4;
   Q5, Q14, Q15, Q18 before M5; Q2 before M6; Q17, Q26, Q29, Q30 before the growth track.

## Blockers
- **Xcode is not installed on Avra's Mac** (only Command Line Tools), so nothing can be built
  or run locally; `brew install xcodegen swiftlint` also needs it. Avra: install Xcode from
  the App Store, open it once, sign in with your Apple ID (Settings › Accounts) for the free
  Personal Team. Until then CI's macOS job is the build check.
- CodeRabbit is enabled (Q31 yes) and the main ruleset requires `ci-ok`. Copilot
  review is still out of quota; we don't block on it.

## Noticed, not fixed
- The free AI reviewers (GitHub Models) post nothing: on 2026-12-05 the endpoint answers every
  request with a plain `OK` instead of JSON. Project_Adrian's reviewer fails the same way.
  CodeRabbit and CI are unaffected. Fix: find the current GitHub Models endpoint and update
  `ai_review.py` (in both repos).
- Market risk: Droppy supports macOS 14+, we need 26+ for native glass (MARKET_AND_USERS §2).
- At ₹399 / $4.99, merchant-of-record fees take about 15–16% of each sale (MARKET_AND_USERS §5).

## Last review
- Plan review 2026-12-05: 3 rounds, 12 + 4 + 1 reviewer passes; approved.
