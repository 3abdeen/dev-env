---
name: new-project
description: Start a new .NET project from Ahmed's templates (BaseMVS / BaseCMS / BaseMicroservices) and give it the shared AI setup — AGENTS.md + .agents/ memory, a CLAUDE.md bridge, and dev-env services. Also use to add the Claude bridge to an existing repo.
---
<!-- dev-env -->
# New project / onboard a repo

## A. New project from a template
1. Ask which template (BaseMVS for a modular monolith, BaseCMS for content/admin + public site, BaseMicroservices for multi-tenant SaaS) and the app name.
2. Copy the template (without `.git`, `bin`, `obj`, `brain_backup`, old audit markdown), rename the solution, projects, namespaces and the `[AppName]` placeholder folders (`Modules/[AppName]/`).
3. Point local config at dev-env services through environment variables (see dev-env README), never by committing passwords to `appsettings.json`.
4. `build-test-runner` → must build clean before the first commit.

## B. AI setup (new or existing repo)
1. `AGENTS.md` at the root (short entrypoint, the repo's invariants) — reuse the BaseCMS/LawyerSecretary structure.
2. `.agents/`: `STATE.md`, `SELF_UPDATE_PROTOCOL.md`, `plans/PLAN_CONVENTION.md`, `memory/00-INDEX.md` + topic files `01-architecture`, `02-cqrs-mediatr`, `03-persistence-ef`, `09-known-issues`, `10-roadmap`, `11-decision-log` (add others only when needed).
3. `CLAUDE.md` at the root — the bridge, so Claude Code and Antigravity read the same memory:
   ```markdown
   @AGENTS.md

   ## Claude Code
   - Read only the Current Block at the top of `.agents/STATE.md`; history on demand.
   - Load memory through `.agents/memory/00-INDEX.md` (1–3 files per task).
   ```
   (BaseMicroservices keeps its entrypoint at `.agents/AGENTS.md` → import `@.agents/AGENTS.md`.)
4. Commit on a branch and open a PR; don't push to the default branch directly.

## C. Web sessions
The cloud environment's setup script (dev-env) restores every `.sln`/`.slnx` it finds, so nothing per-repo is needed — just push the code to GitHub.
