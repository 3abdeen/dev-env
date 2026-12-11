---
date: 2026-12-11
type: failure
scope: global
source: basemicroservices, web
status: new
---
**Lesson:** When an interface method has `[CallerMemberName]`/`[CallerFilePath]`/`[CallerLineNumber]` parameters (BaseMicroservices `IReadOnlyRepository.GetQueryable()`), stub it with NSubstitute's `ReturnsForAnyArgs`, never `Returns`. The compiler fills those parameters from each call site, so `.Returns(...)` only matches calls made from the test's own line; production code gets a default substitute and EF async operators fail.
**Evidence:** BaseMicroservices CA-12, 2026-12-11: `repository.GetQueryable().Returns(db.Permissions)` → 6 failing tests with "The source 'IQueryable' doesn't implement 'IAsyncEnumerable<Permission>'" thrown from the handler's `ToListAsync`; `ReturnsForAnyArgs` fixed all six.
**Apply to:** unit tests that mock `IRepository`/`IReadOnlyRepository` in BaseMicroservices (and any interface with caller-info defaults).
