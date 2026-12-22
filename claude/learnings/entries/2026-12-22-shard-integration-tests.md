---
date: 2026-12-22
type: environment
scope: global
source: Baraem + BaseMVS, web
status: new
---
**Lesson:** The integration suite waits more than it computes, and every SQL fixture makes its own GUID-named database, so it can run in three `dotnet test --no-build --filter` processes at once, beside the four small suites. Use complementary filters and check that the three totals add up to the whole suite.
**Evidence:** BaseMVS on 4 cores: every suite in 2m39 in three shards. Shards by `FullyQualifiedName~`: (1) `.Features.Security.` or `.Features.Nursery.`; (2) `.Features.Identity.`, `.Features.Chat.` or `.Features.Tenants.`; (3) everything else (`!~` of all five, joined with `&`). Totals: BaseMVS 100+162+179 = 441, Baraem 177+162+183 = 522.
**Apply to:** BaseMVS family. Make the filtered runner from the repo's own `scripts/test_with_sqlserver.sh` (a temporary copy, not committed). Never make it from another repo's copy by renaming: that also changed the SQL login settings and failed 135 tests at 1 ms each.
