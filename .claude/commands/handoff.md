---
description: End-of-session handoff. Updates docs/context/status.md and decisions.md.
---

Write the end-of-session handoff for this repository.

1. Run `git status`, `git log --oneline -15` and `git diff --stat` to see what changed. Note the machine (`hostname`) and the short commit hash.
2. Rewrite `docs/context/status.md` completely, keeping its headings.
   - Carry forward items that are still true. Remove finished ones.
   - For each result, record the real output path, the host and the command and commit that produced it.
   - For runs on another machine, check over `ssh <host>` rather than assuming.
3. Make sure every non-trivial choice from this session is in `docs/context/decisions.md`, newest first, with the reason and the alternatives. Add any task the user said they can now do themselves to "Learned tasks".
4. If the work changed the scope or approach, propose the edit to `docs/context/brief.md`, and make it only if the user agrees.
5. If a decision affects other projects or shared conventions, say so in one line, so the user can record it in the portfolio hub.
6. Ask how many hours this session took, then add a row to the Hours table (date, hours, cumulative, note). Never estimate: if the user doesn't know, write "unknown" and leave the cumulative unchanged.
7. State only what you checked from the repo and this session.
8. Show the diff of the context files and suggest a commit message, such as `docs(context): handoff <date>`. Don't commit unless asked.
