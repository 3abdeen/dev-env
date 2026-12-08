---
date: 2026-12-08
type: environment
scope: global
source: chat, web
status: promoted (new-project skill; CLAUDE.md bridges in BaseCMS, LawyerSecretary, BaseMicroservices)
---
**Lesson:** Claude Code loads `CLAUDE.md`, not `AGENTS.md`. Every repo that uses Antigravity's `AGENTS.md` + `.agents/` needs a `CLAUDE.md` starting with `@AGENTS.md` (BaseMicroservices: `@.agents/AGENTS.md`). On Windows use the import, not a symlink.
**Evidence:** code.claude.com memory docs; BaseCMS / LawyerSecretary had no CLAUDE.md.
**Apply to:** every new or onboarded repo.
