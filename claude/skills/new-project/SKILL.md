---
name: new-project
description: Start a new .NET project from Ahmed's templates (BaseMVS / BaseCMS / BaseMicroservices) and give it the shared AI setup — AGENTS.md + .agents/ memory, a CLAUDE.md bridge, and dev-env services. Also use to add the Claude bridge to an existing repo.
---
<!-- dev-env -->
# New project / onboard a repo

## A. New app from BaseMVS (template v3)
BaseMVS v3 is a modular monolith with tenancy and billing always on. Its project names and namespaces (`Domain`, `Application`, `Infrastructure`, `API`, `Shared`) never change; only the `BaseMVS` names do (solution, test projects, analyzers, test settings, database names, docs). It already ships `AGENTS.md`, `CLAUDE.md` and `.agents/`, so part B is not needed.

1. Ask for the app name (PascalCase letters and digits, e.g. `ClinicHub`) and the folder.
2. Clone the template on `Development`. v3 lives there; `master` is still the April 2026 template until the owner merges v3 into it.
   ```
   git clone --branch Development https://github.com/3abdeen/BaseMVS <template-folder>
   ```
3. Copy and rename with this skill's script (it copies committed files only, renames, and starts the app's own `.agents` memory; see its header):
   ```
   bash ~/.claude/skills/new-project/new-project.sh <template-folder> <app-folder> <AppName>
   ```
   It stops with an error if any `BaseMVS` name is left. At the end it lists the lines that still describe the template.
4. Rewrite those lines for the app, by hand: the `README.md` intro and its "Starting a new project" section, the `AGENTS.md` intro line and load-order item 6, and the `new-project` line in `.agents/memory/01-architecture.md`.
5. Local setup, from the app's `README.md` "Getting started" (never commit any of it):
   - GitHub Packages token with `read:packages` in the user-level NuGet config, for `IQueryableHelper`.
   - User secrets on `src/Presentation/API`: `JWT:Key`, `Encryption:Key`, `ConnectionStrings:DefaultConnection`, `ConnectionStrings:AuditConnection`.
   - Development shows the two platform account passwords (`superadmin`, `breakglass-admin`) in the console on every start. Any other environment refuses to start until both are set (`Docs/configuration.md`).
6. Build and test before the first commit, with `build-test-runner` (agent): `dotnet build <AppName>.slnx`, then `dotnet test <AppName>.slnx`. On Windows the SQL Server tests use LocalDB. Where Docker is available, `scripts/test_with_sqlserver.sh` runs every CI suite against a throw-away SQL Server container.
7. Git: `git init -b main`, first commit, then `git branch Development`. Push to a new GitHub repo only when the owner asks for one. From then on, every task is one branch off `Development` and one PR into `Development`.
8. The app's first steps (modules to keep, plans and prices, keys, the app's plan) are in its new `.agents/STATE.md` Current Block.

## B. BaseCMS / BaseMicroservices, or an existing repo without the AI setup
1. Copy the template without `.git`, `bin`, `obj`, `brain_backup` and old audit markdown. Rename the solution and projects as that template's own `README.md` / `AGENTS.md` says.
2. Point local config at dev-env services through environment variables (see the dev-env README), never by committing passwords to `appsettings.json`.
3. `AGENTS.md` at the root (short entrypoint, the repo's invariants): reuse the BaseCMS/LawyerSecretary structure.
4. `.agents/`: `STATE.md`, `SELF_UPDATE_PROTOCOL.md`, `plans/PLAN_CONVENTION.md`, `memory/00-INDEX.md` + topic files `01-architecture`, `02-cqrs-mediatr`, `03-persistence-ef`, `09-known-issues`, `10-roadmap`, `11-decision-log` (add others only when needed). A copied template's STATE history, plans and resolved issues are the template's, not the new app's: start them fresh.
5. `CLAUDE.md` at the root, the bridge, so Claude Code and Antigravity read the same memory:
   ```markdown
   @AGENTS.md

   ## Claude Code
   - Read only the Current Block at the top of `.agents/STATE.md`; history on demand.
   - Load memory through `.agents/memory/00-INDEX.md` (1–3 files per task).
   ```
   (BaseMicroservices keeps its entrypoint at `.agents/AGENTS.md` → import `@.agents/AGENTS.md`.)
6. `build-test-runner` (agent) → must build clean before the first commit.
7. Commit on a branch and open a PR; don't push to the default branch directly.

## C. Web sessions
The cloud environment's setup script (dev-env) restores every `.sln`/`.slnx` it finds, so nothing per-repo is needed. Just push the code to GitHub.
