---
name: csharp-style
description: Ahmed's C# coding style for BaseMVS, BaseCMS, LawyerSecretary and BaseMicroservices — file layout, primary-constructor DI, records, results and error codes, Mapster mapping, repository/unit-of-work use, validators, controllers, naming. Use when writing or reviewing any C# in these repos.
---
<!-- dev-env -->
# C# style (taken from the real code)

Order of authority: the file you are editing → the repo's `.editorconfig` / `AGENTS.md` → this skill. Don't reformat code you aren't changing.

## Files & namespaces
- One type per file; file name = type name; folder = namespace (`dotnet_style_namespace_match_folder`). File-scoped namespaces.
- Feature folder holds the whole slice: `<Verb><Entity>Command.cs`, `…CommandHandler.cs`, `…CommandValidator.cs`; queries likewise; `DTOs/<Entity>Dto.cs` + `DTOs/<Entity>MappingConfig.cs`.
- 4-space indent, usings outside the namespace, no unused usings.

## Types
- Requests and DTOs: `public record X : ICommand<…>` / `IQuery<…>` with `{ get; init; }` and safe defaults (`= string.Empty`, `= []`).
- Handlers: primary constructor + explicit `private readonly` fields (the repos' pattern):
  ```csharp
  public class CreateXCommandHandler(IRepository<X> repository, IUnitOfWork unitOfWork)
      : IRequestHandler<CreateXCommand, BaseCommandResult<int>>
  {
      private readonly IRepository<X> _repository = repository;
      private readonly IUnitOfWork _unitOfWork = unitOfWork;
  ```
  `internal sealed` is fine where the module already uses it; otherwise `public class`.
- Methods block-bodied; properties/accessors/lambdas expression-bodied. `switch` expressions over statements; no type `switch` in handlers (strategy registry instead).
- `var`: match the surrounding code (handlers use `var`); `.editorconfig` prefers explicit types for new non-obvious declarations.
- Collection expressions (`[]`), pattern matching (`is null`, `is { } x`), `?.`/`??`.

## Results & errors
- Return `BaseCommandResult` / `BaseCommandResult<T>` / `PagedCommandResult<T>`: `.Success(data)`, `.Failure(ErrorCode.X[, message])`, `PagedCommandResult.Success(list)`.
- `ErrorCode` enum values (`NotFound`, `FieldRequired`, `MaxFieldLength`, `Unauthorized`, `Error`, …) — never numeric literals or ad-hoc strings as codes.
- No hard-coded user-facing text in handlers (the repos' "zero magic strings" invariant): use the repo's localization/resource keys or constants. Existing literals like `"… not found."` are debt — don't copy them into new code.
- Don't wrap whole handlers in `try/catch` to turn exceptions into results; the `UnhandledException` pipeline behaviour does that. Catch only what you handle.
- Logging: `ILogger<T>` with structured templates (`"… {CaseId}"`), never string interpolation.

## Data access
- Commands: `GetByIdAsync` → mutate (via `request.Adapt(entity)` or entity methods) → `UpdateAsync`/`AddAsync` → `_unitOfWork.SaveChangesAsync(ct)` once.
- Reads: `Query().AsNoTracking()` + IQueryableHelper + `ProjectTo<TDto>()` (skill `iqueryable-helper`). No `.Select(x => new Dto {…})` in handlers.
- Soft delete = set `IsDeleted` (+ `IsActive = false` where present), never physical delete of business data.
- `BulkUpdateAsync` / `BulkDeleteAsync` / `ExecuteUpdate*` bypass `SaveChanges`: never in a handler that raises domain/integration events or needs audit.
- `CancellationToken` on every async call.

## Mapping (Mapster)
- `IRegister` per area: `config.NewConfig<Entity, Dto>()`, `config.NewConfig<CreateCommand, Entity>().Ignore(d => d.Id)`, update mappings that ignore keys/audit fields.
- `request.Adapt<Entity>()` for create, `request.Adapt(entity)` for update, `ProjectTo<TDto>()` / `ToPaginatedListAsync<TDto>()` for reads.

## Validators
`: BaseValidator<T>`; each rule chain ends every check with `.WithMessage(...)` and `.WithErrorCode(ErrorCode.X.ToString())` (or the repo's overload); optional fields with `.When(x => !string.IsNullOrEmpty(x.Field))`; cap `PageSize` on list queries.

## Controllers
- `[ApiController]`, `[ApiVersion("1.0")]`, `[ApiExplorerSettings(GroupName = …)]`, `[Tags("English (عربي)")]`, `[Authorize]` at class level; `[HasPermission(Permissions.Area.Action)]` per action (BaseMicroservices: policies/`[RequireFeature]`, `ApiControllerBase`).
- Inject `ISender`; actions are one-liners: `return await this.HandleCommandResult(_sender.Send(command));`
- XML `<summary>` on public endpoints (they feed Swagger).

## Naming
Verbs Create/Update/Delete/Get (never Add); `Get<Entities>Query` for lists, `Get<Entity>ByIdQuery` for detail; bilingual fields `NameArabic` / `NameEnglish` (or `…Ar` / `…En` as the repo does); async methods end in `Async`.
