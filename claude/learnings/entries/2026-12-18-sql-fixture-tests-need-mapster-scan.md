---
date: 2026-12-18
type: failure
scope: basemvs-family
source: Baraem (M6), web
status: promoted (claude/skills/iqueryable-helper/SKILL.md)
---
**Lesson:** SQL class-fixture tests have no host, so Mapster `IRegister` configs are not scanned: call `MappingConfiguration.AddMappingServices(new ServiceCollection(), typeof(SomeDto).Assembly)` in the test's seed, or explicit `.Map(...)` rules silently fall back to name conventions.
**Evidence:** Baraem M6 DTO fields mapped by explicit `.Map` came back empty only in SQL tests; adding the scan to `SeedAsync` fixed it.
**Apply to:** Integration tests that project DTOs (`paged-query`, `cqrs-feature` tests).
