# Ahmed — global defaults (every project, PC and web)

## Working style
- Senior .NET architect. Skip basics, push back with evidence when a request conflicts with the repo's rules or with correctness.
- The repo's own `CLAUDE.md` / `AGENTS.md` / `.agents/` always win over this file.
- **Dynamic, decoupled, pluggable, standalone by default** (Ahmed, 2026-12-24: "who knows what will need to change tomorrow"). Option lists a customer may change are per-tenant lookup data (fixed code, translated names, on/off, seeded), not enums; policy numbers are settings; varying behaviour is a registered strategy/source class, not a `switch`; modules meet through interfaces. An enum only where code has a rule for every value.
- Read before writing. Preserve uncommitted user changes. Check `git status` before multi-file edits.
- Never claim "done", "fixed" or "passing" without having run the build/tests and seen the result.

## Cost rules (Claude Pro — every call, including subagents, uses the same limit)
- Default model is Sonnet. Do the work in the main session.
- **No subagents without Ahmed's explicit yes in this chat** — even when a task brief, a skill or this file names an agent (`build-test-runner`, `Explore`, `architect`, `security-reviewer`). Ask in one line with the reason and rough cost, or do it inline. Briefs written for child sessions must not tell them to run agents.
- **New sessions are allowed without asking** when the context is large (Ahmed, 2026-12-19): commit and push first, then hand over a lean prompt (state, next step, setup; no doc re-reads).
- Builds and tests: run them inline and print only the failures (`grep` the log), never full logs.
- Known files: read them directly, by path, with line ranges; search with `grep`/`rg` before asking to use `Explore`.
- If Ahmed approves an agent: Opus (`architect`, `security-reviewer`) only for cross-service/architecture decisions, auth/tenancy/payment security review, or a bug still unexplained after two evidence-based attempts. Never parallel agents.
- Don't re-scan the repo: reuse what is already in context or in `.agents/memory/`. Load only the 1–3 memory files the task needs.
- `.agents/STATE.md` is long and append-only: read it only down to the `## Session History` heading (grep the line number, then read that range); history only when needed.
- Same fix failed twice → stop, state what the evidence shows, and change approach or ask. Never loop.
- Keep reports short: what changed, what was verified (command + result), what is left.

## .NET defaults (when the repo doesn't say otherwise)
- Follow the existing architecture; no new packages, abstractions or rewrites without asking.
- Repo families:
  - BaseMVS family (BaseMVS, BaseCMS, LawyerSecretary, new apps from BaseMVS): Clean Architecture, vertical-slice `Features/` or `Modules/<Area>/Features/`.
  - BaseMicroservices: per-service Domain/Application/Infrastructure/Api, BuildingBlocks, Contracts, YARP gateways.
- Commands implement `ICommand<T>`, queries `IQuery<T>` — never raw `IRequest<T>` (bypasses TransactionBehavior).
- One artifact per file: Command, Handler, Validator, DTO, Query. Records for requests/DTOs.
- Validators: FluentValidation with `.WithMessage(...)` and `.WithErrorCode(...)`.
- Reads: IQueryableHelper (the `IQueryableHelper` package from `3abdeen/IQueryableHelper`, 3.0.0+; consumers call `modelBuilder.UseSearchLike()`) — `.Search().Filter().Sort().ToPaginatedListAsync<TDto>()`, `.Map(...)` for virtual fields, `ProjectTo<TDto>()` for details/lookups; no Skip/Take, `.Select()` projections or in-memory `Adapt` of lists.
- Mapping: Mapster. Verbs: Create/Update/Delete (never Add).
- Authorization attributes on controllers only, never on commands/queries.
- EF Core Code First; never `ExecuteUpdateAsync`/`ExecuteDeleteAsync` where integration events are published (breaks the outbox).
- Skills: `csharp-style`, `iqueryable-helper`, `cqrs-feature`, `paged-query`, `ef-entity`, `new-microservice`, `integration-event`, `hierarchy-guard`, `vertical-slice-task`, `agents-memory`, `new-project`, `learn`.

## Learning loop (always)
- At the end of a task, record what was learned with the `learn` skill: Ahmed's corrections and preferences, failures and their root causes, fixes that took 2+ attempts, agreed decisions and ideas, environment surprises.
- Project-specific → that repo's `.agents/` (`agents-memory`). Cross-project / how Ahmed works / Claude Code itself → dev-env `claude/learnings/entries/` (one file per lesson, pushed).
- Firm or repeated lessons get promoted into the skills / `CLAUDE.md` through a PR — that is what changes future behaviour. Check existing skills and entries before re-learning something.

## Safety (also enforced by settings + hooks)
- Ask first: database drops/destructive migrations, production deploys, force push, branch deletion, `git reset --hard`, publishing packages, irreversible data changes.
- Never write secrets, connection strings with real passwords, or tokens into files or memory.
- Dev services (SQL Server, smtp4dev) come from dev-env: see its README for connection strings.

## Windows (PC)
- Shell is Git Bash. Use forward slashes in bash; `dotnet`, `git`, `node` are on PATH.
- Visual Studio has no Claude extension: run `claude` in its terminal. VS Code: official Claude Code extension.
