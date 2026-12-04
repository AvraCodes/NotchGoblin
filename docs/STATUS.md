# Status

_Last updated: 2026-12-05_

## Milestone progress

| Milestone | State |
| --- | --- |
| Setup (docs, agents, skills, workflow) | Done (initial scaffold) |
| Plan review (all reviewer agents) | **In progress**: **Done**: 3 rounds, all findings folded into plan v0.2; waiting for Avra's OK |
| M0 Foundations + spikes | Ready: 13 issues (#3–#15) in GitHub milestone M0 |
| M1–M7 | Not started |

## Done
- Initial scaffold: CLAUDE.md, docs, 8 agents, 6 skills, PR template.
- Team and skills (2026-12-05): 9 new agents (marketing, sales, backend, web, product/brand/motion
  design, market and tech research), impeccable vendored, taste installed user-level (ADR-0006).
- Market and users research: `docs/00-vision/MARKET_AND_USERS.md`. Price set: ₹399 India / US$4.99 elsewhere, lifetime (Q1 answered, ADR-0007).

## In progress
- Plan review round 1 done (12 reviewers, all CHANGES NEEDED); folding fixes into the docs.
- GitHub bots and labels like Project_Adrian (ADR-0008), delegated sprint reviews
  (`review-handoff` skill).

## Next
1. Q1, Q3, Q4 and Q7 answered (2026-12-05). Q2 is needed before M6. Q5, Q8, Q14 and Q15 are needed before M5.
2. Run `plan-review`; fold in the fixes; Avra approves.
3. M0: project.yml, Makefile, spikes S1–S4.

## Blockers
- None yet (Q2 blocks M6 only).

## Noticed, not fixed
- The free AI reviewers (GitHub Models) post nothing: on 2026-12-05 the endpoint answers every
  request with a plain `OK` instead of JSON. Project_Adrian's reviewer fails the same way.
  CodeRabbit and CI are unaffected. Fix: find the current GitHub Models endpoint and update
  `ai_review.py` (in both repos).
- Market risk: Droppy supports macOS 14+, we need 26+ for native glass (MARKET_AND_USERS §2).
- At ₹399 / $4.99, merchant-of-record fees take about 15–16% of each sale (MARKET_AND_USERS §5).

## Last review
- None yet.
