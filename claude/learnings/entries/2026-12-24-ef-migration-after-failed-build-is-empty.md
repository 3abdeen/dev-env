---
date: 2026-12-24
type: failure
scope: basemvs-family
source: Baraem, web
status: promoted (claude/skills/ef-entity/SKILL.md)
---
**Lesson:** Run `dotnet ef migrations add --no-build` only after a build that succeeded, and read `Up()` before going on. After a failed build it uses the DLLs of the last good one and writes an empty migration without a word.
**Evidence:** B7 in Baraem: one missing `using` failed the build, the next line of the same command added `EnrollmentProgramChange` with an empty `Up()`. Remove it by deleting its two files and restoring the model snapshot from git, then build and add it again.
**Apply to:** `ef-entity`, every script that chains a build and `dotnet ef`.
