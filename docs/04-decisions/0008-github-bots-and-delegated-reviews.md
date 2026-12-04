# ADR-0008: GitHub bots and labels like Project_Adrian; delegated sprint code reviews

Status: Accepted (requested by Avra, 2026-12-05)

**Context:** Avra asked for the same GitHub reviews, labels and bots as Project_Adrian. He
also asked that sprint code reviews be handed to him as prompts, which he runs with another
agent, and that we save credits. The repo is private, so Actions minutes are limited and
macOS runners cost 10x.
**Decision:**
- Port Adrian's labels workflow (area + size labels), the two AI reviewers on GitHub Models
  (cto-reviewer and qa-engineer personas, read from the target branch), a conventions check
  (commits, STATUS.md, secrets, imitated glass), CodeRabbit config and Dependabot for
  Actions. All advisory, all on Linux runners or free services.
- CI ported from Adrian's ci.yml (Avra asked, 2026-12-05): a `changes` job, a macOS
  `app` job (lint + test) that runs only when app files change, Linux `server` and `website`
  jobs, `conventions`, and one `ci-ok` check to require on main.
- Each PR also requests GitHub Copilot review where the account allows it.
- Sprint code reviews: the `review-handoff` skill writes a self-contained prompt; Avra runs
  it elsewhere; Claude verifies and fixes the findings.
**Alternatives:** a full macOS CI now (accepted, but limited to PRs that touch the app); running big code reviews with our
own sub-agents (rejected: Avra wants to save credits).
**Consequences:** PRs get labels and two free AI comments within minutes. CodeRabbit may be
limited on a private repo. macOS minutes are the one cost to watch.
