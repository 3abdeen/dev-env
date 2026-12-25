---
name: iqueryable-helper
description: Use IQueryableHelper (Ahmed's shared library, the IQueryableHelper package from 3abdeen/IQueryableHelper) for every read query — Search/Filter/Sort, QueryMap virtual properties, Mapster projection with ProjectTo<T>/ProjectToType<T>, ToPaginatedListAsync, seek and delta pagination, AutoSplitQuery, ChunkAsync, TagWithSource, Export and Import.
---
<!-- dev-env -->
# IQueryableHelper — reads, projection, pagination

**Canonical version:** the `IQueryableHelper` package (repo `3abdeen/IQueryableHelper`, 3.0.0 = the former LawyerSecretary copy: Export, Import, SmartSplit, ProjectTo, encrypted-column guard, page size 25 / max 100, Arabic LIKE folds — SQL Server only). Consumers reference the package and map `modelBuilder.UseSearchLike()` in `OnModelCreating`; fixes go to the library repo with a new tag, never into a consumer copy. BaseCMS and other repos still on an old copy or 2.0.0: move them to 3.0.0 instead of re-implementing.

Namespaces: `IQueryableHelper.Search` · `.Filter` · `.Sort` · `.Mapping` · `.Pagination` · `.Common` · `.Delta` · `.Export` · `.Import`.

## Rules
- Every list/grid/lookup query goes through the pipeline. No hand-rolled `Skip/Take`, `Contains` search, sort `switch`, or manual `.Select(x => new Dto{...})` projections in handlers.
- Project to DTOs in SQL (Mapster): `ProjectTo<TDto>()` / `ProjectToType<TDto>()` / `ToPaginatedListAsync<TDto>()`. Never load entities and `.Adapt<TDto>()` a list in memory.
- Mapping rules live in the area's Mapster `IRegister` (`DTOs/<Entity>MappingConfig.cs`); computed DTO members are configured there so projection translates to SQL.
- `AsNoTracking()` for reads (`ToPaginatedListAsync` adds it; add it yourself before `ProjectTo` / `FirstOrDefaultAsync`).
- Pass `cancellationToken` to every async terminal call.

## 1. Paged list (the standard)
```csharp
// Query: domain filters only; PageNumber/PageSize/Filters/Sorts/SearchTerm come from BasePaginatedQuery
public record GetCasesQuery : BasePaginatedQuery, IQuery<PagedCommandResult<CaseMatterDto>>
{
    public Guid? ClientId { get; init; }
    public int? CaseStatusId { get; init; }
}

// Handler
var query = _caseRepo.Query().AsNoTracking();                 // repo family: IRepository<T>.Query(); BaseCMS: _dbContext.X

if (request.ClientId is { } clientId && clientId != Guid.Empty)  // 1. domain predicates
    query = query.Where(c => c.ClientId == clientId);

if (request.Sorts is null || request.Sorts.Count == 0)           // 2. default order only when the client sent none
    query = query.OrderByDescending(c => c.CreatedDate);

var result = await query                                          // 3. pipeline (same order as the library's own ToDeltaPaginationQuery)
    .Search(request.SearchTerm)
    .Filter(request.Filters)
    .Sort(request.Sorts)
    .ToPaginatedListAsync<CaseMatterDto>(request.PageNumber, request.PageSize, cancellationToken);  // Mapster projection + count + page

return PagedCommandResult.Success(result);
```
- `ToPaginatedListAsync<TDto>(this IQueryable ...)` (non-generic source) **projects** with Mapster. `ToPaginatedListAsync(this IQueryable<TDto> ...)` pages an already-projected query. `ToPaginatedListAsync<TSource,TDto>` is **obsolete** — don't use.
- `ToPaginatedListWithTrackingAsync` only when entities must be tracked (rare in reads).
- `BasePaginatedQuery.PageSize` defaults to `int.MaxValue` (= no paging). Public list endpoints: cap it in the validator (`InclusiveBetween(1, 200)` or the repo's constant).
- `.Search()` walks navigation properties: on entities with ignored navigations (e.g. `CreatedBy` on an Application-context entity) it cannot translate. Prefer `.SearchIn(term, x => x.Col, ...)` with explicit columns.
- `SearchTerm` reaches a handler already folded (ة to ه, ى to ي). Never compare it with a `Contains` of your own: `SearchIn` in SQL, `InMemoryTextMatcher.Matches` for rows already in memory.
- `.Filter()` / `.Sort()` run on the **entity**, not the DTO: where the caller must not see some entity fields (parent/customer lists), do not pass client filters or sorts; expose explicit query parameters.
- SQL tests without a host: call `MappingConfiguration.AddMappingServices(...)` first, or `IRegister` `.Map` rules silently fall back to conventions.
- Soft delete: if the entity has no global query filter, add `.Where(x => !x.IsDeleted)` as in LawyerSecretary; never `IgnoreQueryFilters()` in list queries.

## 2. Virtual properties: `.Map(...)` / `.WithMaps(...)`
When the client filters/sorts/searches by a DTO name that isn't an entity column (joined or computed), map it **before** Search/Filter/Sort:
```csharp
var result = await query
    .Map(m => m
        .Map<GetAllUsersDto>(d => d.Roles, u => u.UserRoles.Select(ur => ur.Role))   // DTO property → entity expression
        .Map("ClientName", c => c.Client.FullName))                                  // string name → expression
    .Search(request.SearchTerm)
    .Filter(request.Filters)
    .Sort(request.Sorts)
    .ToPaginatedListAsync<GetAllUsersDto>(request.PageNumber, request.PageSize, cancellationToken);

// one-shot alternative: query.WithMaps(x => new { FullName = x.FirstName + " " + x.LastName })
```
Maps are case-insensitive and inherited by later Filter/Sort/Search calls. `Filter`/`Sort` also accept a map directly: `.Filter(filters, m => m.Map(...))`, `.Sort(sorts, m => m.Map(...))`.

## 3. Single item / detail (projection, not Adapt)
```csharp
var dto = await _repository.Query()
    .AsNoTracking()
    .Where(x => x.Id == request.Id)
    .ProjectTo<LegalMissionTypeDto>()          // = ProjectToType<T>() — SQL selects only DTO columns
    .FirstOrDefaultAsync(cancellationToken);

return dto is null
    ? BaseCommandResult<LegalMissionTypeDto>.Failure(ErrorCode.NotFound)
    : BaseCommandResult<LegalMissionTypeDto>.Success(dto);
```
Use `GetByIdAsync` + `Adapt` only in **commands** that must modify the tracked entity.

## 4. Lookups / dropdowns (non-paged)
`query.Search(term).Sort(sorts).ProjectTo<LookupDto>().ToListAsync(ct)`, or `.ToPaginatedListAsync<LookupDto>(1, request.PageSize, ct)` when the endpoint is a pageable DDL.

## 5. Other pipeline tools
| Need | Use |
|---|---|
| Infinite scroll / huge tables (keyset) | `query.ProjectTo<Dto>().ToSeekPagedListAsync(x => x.Id, request.LastId, pageSize)` → `SeekPaginatedList<T>` (`NextPageKey`, `HasNextPage`) |
| Mobile/offline delta sync | query record `: BaseDeltaPaginatedQuery` (`DeltaToken`), then `query.ToDeltaPaginationQuery(request, x => x.CreatedDate, x => x.ModifiedDate)` (Search+Filter+Sort+delta) → `ToPaginatedListAsync<TDto>` |
| Several collection `Include`s (cartesian explosion) | `.AutoSplitQuery()` — splits only when 2+ independent collection includes exist; never a blanket split |
| Batch processing / exports of big sets | `await foreach (var chunk in query.ChunkAsync(500, ct))` |
| Find a slow query in SQL Profiler/logs | `.TagWithSource()` (adds file:line:method) |
| Flexible filter from the client | `FilteredQuery { PropertyName, Values, Type = FilterType.Equals\|NotEquals\|Contains\|Range\|Between\|In\|NotIn\|LessThan…, Operator = And\|Or }`; `SortedQuery { PropertyName, Direction = ASC\|DESC }` |

Search: splits the term into words; matches `string` properties (and one level of nested navigation), skips `[NotMapped]`/non-SQL-safe properties. Searching a computed DTO field needs a `.Map(...)`.

## 6. Export / Import
```csharp
// DI once: services.AddIQueryableHelperExport(); services.AddIQueryableHelperImport();
await using var file = await query.Search(term).Filter(filters).Sort(sorts)
    .ProjectTo<CaseExportDto>()
    .ToXlsxAsync("cases", new ExportOptions { SheetName = "Cases" }, ct);   // or ToCsvAsync / ToPdfAsync / ToJsonAsync / ExportAsync(ExportFormat.X)
return File(file.Stream, file.ContentType, file.FileName);                  // controller

var result = await stream.ImportAsync<CaseImportDto>(ExportFormat.Xlsx, new ImportOptions<CaseImportDto> { MaxErrors = 100 }, cancellationToken: ct);
// result has rows + ImportRowError(RowNumber, Header, Message); caller decides insert vs CQRS commands
```
- Formats are the extensible `ExportFormat` struct (`Csv`, `Xlsx`, `Pdf`, `Json`, or `new ExportFormat(".ics")` + a registered `IExportStrategy`).
- Import into **purpose-built DTOs**, never domain entities; mark non-importable members `[ImportIgnore]`. CSV/Excel formula-injection guard is built in — don't remove it.
- Fill-in templates for users: `ImportTemplateGenerator.GenerateAsync<TDto>(...)`.
- Export column order/labels: `ExportOptions.Columns`; Arabic/English headers through the repo's localization, not literals.
