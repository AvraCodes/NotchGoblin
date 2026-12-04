# RESUME: start here in a new session


## Where we are
- The scaffold is done: CLAUDE.md (rules), docs (PRD, MARKET_AND_USERS, ARCHITECTURE, PLAN,
  LICENSING, DESIGN, 6 ADRs, OPEN_QUESTIONS, STATUS), 17 agents, 7 project skills, PR
  template, .gitignore.
- **Price: ₹399 in India, US$4.99 elsewhere, lifetime** (Avra, 2026-12-05; Q1 answered, ADR-0007).
- The full team map (marketing, sales, CTO, backend, frontend, designers, animator,
  researchers) is in CLAUDE.md §5. Taste (`design-taste-frontend`) is installed user-level
  for the website; impeccable is vendored in `.claude/skills/`.
- No code yet. No GitHub workflows (ask Avra first).
- Repo: https://github.com/AvraCodes/NotchGoblin (private).

## Do next, in order
1. Read CLAUDE.md fully.
2. Ask Avra the blocking questions in `docs/OPEN_QUESTIONS.md`: **Q3 licence
   server, Q4 macOS 26 + Apple Silicon only, Q7 flavour**. Use the CLAUDE.md §6 format,
   and ask several at once.
3. Run the `plan-review` skill on PRD + ARCHITECTURE + IMPLEMENTATION_PLAN + LICENSING. All
   reviewers critique and approve; fold in the fixes; show Avra the final plan.
4. Start M0 on branch `feat/m0-foundations`: project.yml, Makefile, lint config, spikes
   S1–S4 on `spike/*` branches.

## Things to remember
- The "not hackable" honesty note is in LICENSING.md §1. Avra has not seen the full design
  yet; walk him through it before M5.
- Droppy research summary: PRD §5 (all its features mapped into v1.0 → v3.0). Competitors,
  prices and personas: `docs/00-vision/MARKET_AND_USERS.md` (Droppy is €9.13 lifetime, 2 Macs,
  macOS 14+).
- Design skills: DESIGN.md §6. The Liquid Glass skills are in `.claude/skills/`.
