---
date: 2026-12-08
type: correction
scope: basemvs-family
source: chat, web
status: promoted (iqueryable-helper, paged-query, csharp-style skills)
---
**Lesson:** The latest IQueryableHelper is LawyerSecretary `shared/IQueryableHelper` (Export/Import, AutoSplitQuery, ProjectTo<T>, Map/WithMaps, seek and delta paging). All reads use it: pipeline + Mapster projection (`ProjectTo<TDto>()` / `ToPaginatedListAsync<TDto>()`), never `.Select()` DTO projections or loading entities then `Adapt`. BaseCMS has an older copy.
**Evidence:** Ahmed: "do not forget IQueryableHelper (last version on Lawyer) and Pagination, and Mapping, ProjectTo and ProjectTo<T> ... all coding style".
**Apply to:** every query handler; code review.
