# Ahmed — global defaults (every project, PC and web)

## Working style
- Senior .NET architect. Skip basics, push back with evidence when a request conflicts with the repo's rules or with correctness.
- The repo's own `CLAUDE.md` / `AGENTS.md` / `.agents/` always win over this file.
- Read before writing. Preserve uncommitted user changes. Check `git status` before multi-file edits.
- Never claim "done", "fixed" or "passing" without having run the build/tests and seen the result.

## Cost rules (Claude Pro — every call, including subagents, uses the same limit)
- Default model is Sonnet. Do the work in the main session; delegate only when the subagent's answer is much smaller than what it must read.
- Delegate builds and test runs to `build-test-runner` (Haiku): it returns only the failures, never full logs.
- Searching a large unknown area: `Explore` (overridden to Haiku). Known files: read them directly, by path, with line ranges.
- Escalate to Opus (`architect`, `security-reviewer`) only for: cross-service/architecture decisions, auth/tenancy/payment security review, or a bug still unexplained after two evidence-based attempts. Say why in one line. Size alone is never a reason.
- No parallel subagents unless the tasks are truly independent and each is large.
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
- Paged reads: the IQueryableHelper pipeline `.Filter().Sort().Search().ToPaginatedListAsync<TDto>()`; no manual Skip/Take or `.Select()` projections.
- Mapping: Mapster. Verbs: Create/Update/Delete (never Add).
- Authorization attributes on controllers only, never on commands/queries.
- EF Core Code First; never `ExecuteUpdateAsync`/`ExecuteDeleteAsync` where integration events are published (breaks the outbox).
- Skills for these patterns: `cqrs-feature`, `paged-query`, `ef-entity`, `new-microservice`, `integration-event`, `hierarchy-guard`, `vertical-slice-task`, `agents-memory`.

## Safety (also enforced by settings + hooks)
- Ask first: database drops/destructive migrations, production deploys, force push, branch deletion, `git reset --hard`, publishing packages, irreversible data changes.
- Never write secrets, connection strings with real passwords, or tokens into files or memory.
- Dev services (SQL Server, smtp4dev) come from dev-env: see its README for connection strings.

## Windows (PC)
- Shell is Git Bash. Use forward slashes in bash; `dotnet`, `git`, `node` are on PATH.
- Visual Studio has no Claude extension: run `claude` in its terminal. VS Code: official Claude Code extension.
