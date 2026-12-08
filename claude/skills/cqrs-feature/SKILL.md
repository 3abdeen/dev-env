---
name: cqrs-feature
description: Add or change a CQRS command or query end to end (request, handler, validator, DTO, Mapster config, controller action) in Ahmed's .NET repos — BaseMVS, BaseCMS, LawyerSecretary, BaseMicroservices or apps built from them.
---
<!-- dev-env -->
# CQRS feature slice

Style details (DI, results, error codes, logging, mapping): `csharp-style`. Reads, projection and paging: `iqueryable-helper`.

The repo's `AGENTS.md` and `.agents/memory/02-cqrs-mediatr.md` (if present) override anything here. Read them first — only those two.

## 1. Find the pattern in this repo (one search, no scan)
- Locate one sibling feature in the same area and copy its shape: `Glob **/Features/<Area>/**` or `**/Modules/<Area>/**`.
- Family check:
  - BaseCMS: `src/Core/BaseCMS.Application/Features/<Area>/{Commands|Queries}/<Verb><Entity>/`, handlers inject `IBaseCmsDbContext`.
  - LawyerSecretary / BaseMVS: `src/Core/Application/Modules/<Module>/<Area>/{Commands|Queries|DTOs}/`, handlers inject `IRepository<T>` (never concrete repositories); Mapster `IRegister` configs live in `DTOs/<Entity>MappingConfig.cs`.
  - BaseMicroservices: `src/Services/<Svc>/<Svc>.Application/Features/<Area>/<Verb><Entity>/`, handlers use `IRepository<T,TId>` / `IReadOnlyRepository<T,TId>`, never a DbContext.

## 2. Files (one type per file, same folder)
| File | Rule |
|---|---|
| `<Verb><Entity>Command.cs` | `public record ... : ICommand<BaseCommandResult<TDto>>` (or `ICommand` / `ICommand<BaseCommandResult>`). Never raw `IRequest<T>`. Verb is Create/Update/Delete, never Add. |
| `<Verb><Entity>CommandHandler.cs` | Primary-constructor DI; `CancellationToken` passed to every async call; returns `BaseCommandResult.Success(...)` / failure with `ErrorCode`. No `switch` on types — use a strategy registry. |
| `<Verb><Entity>CommandValidator.cs` | `: BaseValidator<TCommand>`; every rule has `.WithMessage(...)` **and** `.WithErrorCode(ErrorCode.X)`. No hard-coded user-facing strings where the repo localizes (use its resource keys). |
| `Get<Entity>...Query.cs` | `: IQuery<...>`. Lists: `paged-query`. Detail: `Query().AsNoTracking().Where(x => x.Id == id).ProjectTo<TDto>().FirstOrDefaultAsync(ct)` — not `GetByIdAsync` + `Adapt` (that loads the whole entity). See `iqueryable-helper`. |
| `<Entity>Dto.cs` | record. |
| `<Entity>MappingConfig.cs` | Mapster `IRegister`; `.Ignore(d => d.Id)` on create mappings. No manual `.Select()` projections in handlers. |

## 3. Controller action
- Add to the existing controller for the area; keep the method a one-liner:
  `return await this.HandleCommandResult(_sender.Send(command));` (BaseMicroservices: `this.HandleCommandResult(Mediator.Send(command))` on `ApiControllerBase`, no `[Route]`).
- Authorization lives here only: `[HasPermission(Permissions.X.Y)]` / `[Authorize(Policy = ...)]` / `[RequireFeature(...)]`. Never on the command.
- BaseMicroservices: also classify the request — see the `hierarchy-guard` skill.

## 4. Verify
- Delegate to `build-test-runner`: build the solution, run tests for the area.
- Self-audit before reporting: one type per file · `ICommand`/`IQuery` · validator message + error code · no magic strings · CancellationToken flowed · auth attribute on the endpoint.
