---
name: review-handoff
description: Use at the end of each NotchGoblin sprint (a milestone or ~5 merged PRs) to write a self-contained code-review prompt that Avra sends to another agent, and later to process the findings he pastes back. Saves credits; never run the big code review here.
---

# Review hand-off (Avra delegates sprint code reviews)

Avra wants sprint code reviews done by a separate agent he runs himself. Your job is to
write a prompt so complete that an agent with **no memory of this project** can do an
excellent review, then to act on what comes back.

## 1. Write the prompt

1. Find the sprint's range: `git log --oneline <last-handoff-commit>..main` and the merged
   PR numbers (`gh pr list --state merged --limit 20`). Record the start and end SHAs.
2. Create `docs/05-reviews/handoffs/<sprint>-<YYYY-MM-DD>.md` with this structure, filled in
   (no placeholders left):

````
# Code review hand-off: <sprint name> (<date>)

## Prompt (copy everything in this box to the reviewing agent)

```
You are a senior macOS/Swift engineer and security reviewer doing a code review of
NotchGoblin, a paid macOS notch-shelf app (repo: https://github.com/AvraCodes/NotchGoblin,
private; clone it with your own access).

Review exactly this range: <BASE_SHA>..<HEAD_SHA> (PRs #<a>, #<b>, …).
  git clone https://github.com/AvraCodes/NotchGoblin && cd NotchGoblin
  git diff <BASE_SHA>..<HEAD_SHA> --stat
  git diff <BASE_SHA>..<HEAD_SHA>

Read first: CLAUDE.md §3 (golden rules) and §4 (code style), then <the doc sections this
sprint touched, e.g. docs/03-licensing/LICENSING.md §2-3, docs/07-design/DESIGN.md §2>.

What this sprint was meant to do: <2-4 lines from IMPLEMENTATION_PLAN acceptance criteria>.

Focus, in order:
1. Correctness bugs and crashes (concurrency, main-thread UI, optionals, edge cases:
   multiple displays, sleep/wake, clock changes, offline, permission denied).
2. Security and privacy: <sprint-specific, e.g. token checks, secrets, logging of
   clipboard/file names/keys>.
3. Golden-rule breaks: imitated glass, missing header comments, over-engineering, scope
   creep beyond the plan.
4. Tests: does each acceptance criterion have a test that would fail if it broke?
5. Performance: idle CPU, polling, memory (PRD §7 limits).

Rules: do not push, commit or open PRs. Report only real problems, at most 15, ranked.
If you can build (macOS 26+, Xcode 26+): run `make test` and `make lint` and paste output.

Answer in exactly this format, so it can be pasted back:
FINDING <n>
severity: high | medium | low
file: <path>:<line>
problem: <one or two sentences>
evidence: <code quote or reasoning>
fix: <concrete change>
END
Then: VERDICT: APPROVE | CHANGES NEEDED, and one paragraph on overall code health.
```

## Findings pasted back by Avra
(empty until he pastes them)

## What we did with each finding
| # | Verdict (real / not real / later) | Fix commit or reason |
````

3. Commit it on a `docs/review-handoff-<sprint>` branch (or with the sprint's last PR), and
   send Avra a short message: the file path, the SHA range, and "copy the box to your
   reviewing agent, paste the findings back here".

## 2. When Avra pastes findings back

1. Paste them into the file under "Findings pasted back by Avra".
2. Check each finding against the code yourself. Reviewers can be wrong. Mark it real, not
   real (say why), or later (add it to STATUS "Noticed, not fixed").
3. Fix the real ones in small commits on a `fix/review-<sprint>` branch, with tests.
4. Fill in the table, update `docs/STATUS.md`, and open the PR (`ship-pr`).

## Keep it cheap
- No sub-agents for the hand-off itself. Writing the prompt is a 5-minute task.
- The prompt names exact doc sections, not "read everything".
