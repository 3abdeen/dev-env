---
date: 2026-12-12
type: environment
scope: global
source: BodyComposition, web
status: new
---
**Lesson:** Cloud sessions cannot reach `nuget.pkg.github.com`. To verify a consumer against a private package, `dotnet pack` the library at its release tag into a scratchpad folder and run `dotnet restore --configfile <scratch nuget.config>` (nuget.org + that folder, under the same source key so packageSourceMapping still applies). Never commit a local source. Every repo that consumes private ids (`IQueryableHelper`, `AppShield.*`) needs `packageSourceMapping` in `nuget.config`, so a same-named public package on nuget.org can never be restored instead.
**Evidence:** BodyComposition switched from the IQueryableHelper source copy to package 2.0.0; it restored and built only via a local pack of tag `v2.0.0`. NU1507 warned about the missing mapping.
**Apply to:** any consumer bump of IQueryableHelper / AppShield in a cloud session; the `new-project` skill's nuget.config template.
