---
name: paged-query
description: Write or fix a paged/filtered/sorted/searchable list query handler using the IQueryableHelper pipeline (BaseMVS family and BaseMicroservices). Use for any "get list / grid / table" endpoint.
---
<!-- dev-env -->
# Paged query (IQueryableHelper standard)

Hand-rolled `Skip/Take`, hand-written `Contains` search, manual sort chains and `.Select()` projections are **not** the standard.

## Query
```csharp
public record Get<Entities>Query : BasePaginatedQuery, IQuery<PagedCommandResult<<Entity>Dto>>
{
    public <Enum>? Status { get; init; }   // domain filters only; Filters/Sorts/SearchTerm/PageNumber/PageSize come from BasePaginatedQuery
}
```

## Handler (canonical shape — from BaseCMS GetContactInquiriesQueryHandler)
```csharp
using IQueryableHelper.Filter;
using IQueryableHelper.Mapping;
using IQueryableHelper.Pagination;
using IQueryableHelper.Search;
using IQueryableHelper.Sort;

public class Get<Entities>QueryHandler(I<App>DbContext dbContext)   // or the repo's read repository
    : IRequestHandler<Get<Entities>Query, PagedCommandResult<<Entity>Dto>>
{
    public async Task<PagedCommandResult<<Entity>Dto>> Handle(Get<Entities>Query request, CancellationToken ct)
    {
        var query = dbContext.<Entities>.AsNoTracking();

        if (request.Status.HasValue)                       // 1. inline domain predicates
            query = query.Where(x => x.Status == request.Status.Value);

        if (request.Sorts == null || request.Sorts.Count == 0)   // 2. default order only when caller gave none
            query = query.OrderByDescending(x => x.CreatedDate);

        var result = await query                           // 3. the pipeline, in this order
            .Filter(request.Filters)
            .Sort(request.Sorts)
            .Search(request.SearchTerm)
            .ToPaginatedListAsync<<Entity>Dto>(request.PageNumber, request.PageSize, ct);

        return PagedCommandResult.Success(result);         // single-arg overload
    }
}
```
- Projection to the DTO happens inside `ToPaginatedListAsync<TDto>` via Mapster — register the mapping in the area's `IRegister` config.
- Tenant/soft-delete filters come from global query filters; never `IgnoreQueryFilters()` in a list query.
- Exports/imports: use IQueryableHelper's `Export`/`ImportAsync` (struct-based `ExportFormat`), import into purpose-built DTOs, not entities.

Verify with `build-test-runner`.
