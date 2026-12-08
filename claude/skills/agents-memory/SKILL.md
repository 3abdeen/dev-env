---
name: agents-memory
description: Read and update a repo's .agents/ engineering memory (STATE.md, memory/NN-*.md, decision log, known issues, plans) using the append-only SELF_UPDATE_PROTOCOL, cheaply. Use at the start of work in a repo with .agents/, and after any decision, fix or completed task.
---
<!-- dev-env -->
# .agents memory (append-only, token-lean)

The repo's `.agents/SELF_UPDATE_PROTOCOL.md` is authoritative. This skill adds how to do it cheaply.

## Reading (start of a task)
1. `AGENTS.md` is already in context through `CLAUDE.md` — don't re-read it.
2. `.agents/STATE.md`: `grep -n '^## Session History' .agents/STATE.md`, then read only the lines above it (the current block). Read history only when the task needs it — in some repos history is oldest-first, so the latest session is at the end.
3. `.agents/memory/00-INDEX.md`, then only the 1–3 topic files the task needs. Skim `09-known-issues.md` titles (grep `^#`) before touching persistence, uploads, auth or UI components.

## Writing (end of a task, once — not after every edit)
| What happened | Where | How |
|---|---|---|
| Moved to a new task | `STATE.md` | Push the old Current Block into Session History with a dated heading; write the new Current Block. Never delete history. |
| Architectural decision | `memory/11-decision-log.md` | Append `### YYYY-MM-DD — <decision>`: context, decision, consequences. Never rewrite old entries. |
| Bug/pitfall found | `memory/09-known-issues.md` | Append an entry; when resolved, move it to the Resolved Archive with the fix. |
| Milestone status | `memory/10-roadmap.md` | Append status; never rewrite completed phases. |
| New cross-cutting topic | new `memory/NN-topic.md` + a row in `00-INDEX.md` | |
| Plan changed scope | `plans/<plan>.md` | Copy current body to `### vN — superseded YYYY-MM-DD`, write `## Current Plan (vN+1)`, update Revision Log. |

Rules: dated entries, short (facts, file paths, commands — no narrative), no secrets or real connection strings, never copy code wholesale into memory.

## Repo without `.agents/`
Create the convention only if the user asks (see `new-project`). Otherwise keep notes in the repo's `CLAUDE.md` "Project notes" section, edited in place and kept short.
