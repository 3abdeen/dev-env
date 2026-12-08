# Learnings

What Claude learned from working with Ahmed — corrections, failures and their root causes, decisions, ideas, environment quirks — across all projects, from the PC and from the web.

- **`entries/`** — one file per lesson (`YYYY-MM-DD-slug.md`), append-only, pushed straight to the default branch. One file each so PC and web never conflict.
- **Promotion** — firm or repeated lessons are moved into the skills, agents, hooks or `CLAUDE.md` in `claude/` through a PR; the entry is then marked `status: promoted (...)`. That is the step that changes how Claude behaves, because only `claude/` is installed into `~/.claude`.
- **Project-specific** lessons stay in that project's `.agents/` memory, not here.

How: the `learn` skill (`/learn`, `/learn review`).
