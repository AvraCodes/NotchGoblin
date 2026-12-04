# ADR-0006: A full virtual team of agents, and where each design skill lives

Status: Accepted (requested by Avra, 2026-12-05)

**Context:** Avra asked for agents covering marketing, sales, CTO, backend, frontend, design,
animation and research, and for the impeccable, taste and Liquid Glass skills. The scaffold
had 8 engineering and review agents and no growth or research roles.

**Decision:**
- Add 9 agents: `marketing-lead`, `sales-lead`, `backend-engineer`, `web-engineer`,
  `product-designer`, `brand-designer`, `motion-designer`, `market-researcher` and
  `tech-researcher`. Existing agents cover CTO (`cto-reviewer`) and app frontend
  (`ui-engineer`). Server work moves from `licensing-engineer` to `backend-engineer`, so the
  in-app and server sides of licensing are owned and reviewed separately.
- Growth agents (marketing, sales) only write drafts. They never post, publish, email,
  create accounts or spend money (CLAUDE.md §6).
- `impeccable` (Apache-2.0, 608 KB) is vendored into `.claude/skills/` so every session,
  including cloud and phone sessions, has it.
- `design-taste-frontend` ("taste", MIT, 39 MB with assets) is installed user-level at a
  pinned commit (952435f), not vendored. It is a web skill and is used for the website only.

**Alternatives:** vendor taste too (rejected: 39 MB in git for a website-only tool). Fewer,
broader agents (rejected: Avra asked for these roles, and narrow briefs give better results).

**Consequences:** 17 agents to keep in step with the docs. A fresh machine has to install
taste again (README). Docs gain `docs/08-growth/` and `docs/09-research/`, created when
first used.
