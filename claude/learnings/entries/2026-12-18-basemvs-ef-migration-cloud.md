---
date: 2026-12-18
type: environment
scope: basemvs-family
source: BaseMVS, web
status: new
---
**Lesson:** In a cloud session, `dotnet ef migrations add` for PlatformDbContext needs `Encryption__Key` set to any random base64 32-byte value (`head -c32 /dev/urandom | base64`). Run `dotnet tool restore` first and pass `--no-build` after a solution build. `SKIP_BUILD=1 scripts/test_with_sqlserver.sh` reuses a **Release** build, so build with `-c Release` first. On a shallow clone of Baraem (default branch `main`), fetch `Development` by name.
**Evidence:** "Encryption:Key is empty" when the design-time DbContext was created; the migration was generated once the variable was set.
**Apply to:** ef-entity skill (cloud notes), BaseMVS-family cloud builds.
