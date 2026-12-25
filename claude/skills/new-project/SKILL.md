---
name: new-project
description: Start a new .NET project from Ahmed's templates (BaseMVS / BaseCMS / BaseMicroservices) and give it the shared AI setup — AGENTS.md + .agents/ memory, a CLAUDE.md bridge, and dev-env services. Also use to add the Claude bridge to an existing repo.
---
<!-- dev-env -->
# New project / onboard a repo

## A. New app from BaseMVS (template v3)
BaseMVS v3 is a modular monolith with tenancy and billing always on, and a `dotnet new` template. Every `BaseMVS` name becomes the app's name: solution, projects, namespaces (`BaseMVS.Domain` → `ClinicHub.Domain`), assemblies, test settings, database names, docs. The app gets its own `UserSecretsId`, a fresh `README.md`, `.agents/STATE.md`, roadmap and `memory/15-template-upstream.md`, and none of the template's history. It ships `AGENTS.md`, `CLAUDE.md` and `.agents/`, so part B is not needed.

1. Ask for the app name (PascalCase letters and digits, e.g. `ClinicHub`) and the folder.
2. Clone the template on `Development` (v3 lives there; `master` is the April 2026 template) and install it. After a `git pull` there, install again with `--force`.
   ```
   git clone --branch Development https://github.com/3abdeen/BaseMVS <template-folder>
   dotnet new install <template-folder>
   ```
3. Make the app, and write the template's commit id (`git -C <template-folder> rev-parse --short HEAD`) in its `.agents/STATE.md`: part D needs it.
   ```
   dotnet new basemvs -n <AppName> -o <app-folder>
   ```
   File modes are not kept: run scripts as `bash scripts/<name>.sh`.
   (`new-project.sh` beside this file is the older way, from before the namespaces carried the app's name. Do not use it.)
4. Local setup, from the app's `README.md` (never commit any of it):
   - GitHub Packages token with `read:packages` in the user-level NuGet config, for `IQueryableHelper`.
   - User secrets on `src/Presentation/API`: `JWT:Key`, `Encryption:Key`, `ConnectionStrings:DefaultConnection`, `ConnectionStrings:AuditConnection`.
   - Development shows the two platform account passwords in the console on every start. Any other environment refuses to start until both are set (`Docs/configuration.md`).
5. Build and test before the first commit: `dotnet build <AppName>.slnx`, `dotnet test <AppName>.slnx`. On Windows the SQL Server tests use LocalDB; with Docker, `bash scripts/test_with_sqlserver.sh`.
6. Git: `git init -b main`, first commit, then `git branch Development`. Push to a new GitHub repo only when the owner asks for one. From then on, every task is one branch off `Development` and one PR into `Development`.
7. The app's first steps (modules to keep, plans and prices, keys, the app's plan) are in its `.agents/STATE.md` Current Block.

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

## D. Bring an app up to date with BaseMVS
A base fix made in an app goes to the template first (the app's `.agents/memory/15-template-upstream.md`). The other way round, one commit in the app per merged template PR:
1. Find the template commit the app has. When it is not written down: export both trees, rename the template's (names in files and paths), and `diff -rq` it with the app's first commit; the right commit differs by 0 to 2 files.
2. For each template merge after it, oldest first:
   ```
   git -C <BaseMVS> diff --binary <previous> <merge> -- . ':!.agents' ':!README.md' \
     | sed 's/BaseMVS/<App>/g; s/BASEMVS/<APP>/g; s/basemvs/<app>/g' > pr.patch
   git apply --index pr.patch
   ```
   A patch that fails touches something the app changed: port that part by hand, with its test.
3. By hand: `.agents/memory/` (known issues, decisions, lessons), `STATE.md`. Rebuild what is generated (`python3 scripts/build_dev_docs.py`, `openapi.json`) when the app differs from the template there.
4. Run every suite of the app. The SQL Server variable has the app's name (`CLINICHUB_TEST_SQLSERVER`).
