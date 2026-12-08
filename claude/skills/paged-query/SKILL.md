---
name: paged-query
description: Write or fix a paged/filtered/sorted/searchable list endpoint (grid, table, lookup) — query record, handler with the IQueryableHelper pipeline and Mapster projection, validator page-size cap, controller action.
---
<!-- dev-env -->
# Paged list endpoint

The full IQueryableHelper reference (Map/WithMaps, ProjectTo, seek/delta paging, AutoSplitQuery, Export/Import) is the `iqueryable-helper` skill. This is the checklist for one endpoint.

1. **Query** `Get<Entities>Query : BasePaginatedQuery, IQuery<PagedCommandResult<<Entity>Dto>>` — only domain filters as `init` properties (nullable).
2. **Validator** — cap `PageSize` (e.g. `InclusiveBetween(1, 200)`) and `PageNumber >= 1`, each with `.WithMessage` + `.WithErrorCode`.
3. **Handler**
   ```csharp
   var query = _repository.Query().AsNoTracking();            // BaseCMS: _dbContext.<Entities>.AsNoTracking()
   // domain predicates: if (request.X is { } x) query = query.Where(e => e.X == x);
   if (request.Sorts is null || request.Sorts.Count == 0)
       query = query.OrderByDescending(e => e.CreatedDate);
   var result = await query
       // .Map(m => m.Map<<Entity>Dto>(d => d.ClientName, e => e.Client.FullName))  ← only for virtual/joined fields
       .Search(request.SearchTerm)
       .Filter(request.Filters)
       .Sort(request.Sorts)
       .ToPaginatedListAsync<<Entity>Dto>(request.PageNumber, request.PageSize, cancellationToken);
   return PagedCommandResult.Success(result);
   ```
   Usings: `IQueryableHelper.Search`, `.Filter`, `.Sort`, `.Mapping` (+ `.Common` for `.Map`).
4. **Mapping** — `NewConfig<<Entity>, <Entity>Dto>()` in the area's `IRegister`, with any computed members so the projection stays in SQL.
5. **Controller** — `[HttpGet]` + `[FromQuery]` query, `[HasPermission(... .View)]`, one-liner `HandleCommandResult`.
6. **Verify** — `build-test-runner`; one test that sorts, filters and pages.

Not allowed: `Skip/Take`, hand-written `Contains` search, sort `switch`, `.Select(x => new Dto{…})`, loading entities then `.Adapt<List<Dto>>()`, the obsolete `ToPaginatedListAsync<TSource, TDto>`.
