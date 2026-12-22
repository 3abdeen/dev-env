---
date: 2026-12-22
type: failure
scope: global
source: Baraem, web
status: new
---
**Lesson:** (1) Renaming an entity and its table makes `dotnet ef migrations add` scaffold `DropTable` + `CreateTable`: rewrite it with `RenameTable` / `RenameIndex` and test it down and up over rows. (2) Replacing `max + 1` with a counter needs the counter started after the existing numbers in the same migration. (3) Run a frontend built on mocks against the real API early, with an account made through the real sign-up, not a seeded one.
**Evidence:** Baraem step 0. The first real run found an owner whose account stayed `Pending` after approval and saw no branch; 2,000 green tests missed it because seeded owners are active.
**Apply to:** Every EF rename; every web app developed on mocks.
