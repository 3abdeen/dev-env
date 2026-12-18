---
date: 2026-12-18
type: failure
scope: basemvs-family
source: Baraem, web
status: promoted (claude/skills/iqueryable-helper/SKILL.md)
---
**Lesson:** On an entity, use `.SearchIn(term, x => x.Col, ...)` with explicit columns, never bare `.Search()`: `.Search()` walks navigation properties, and on an Application-context entity `CreatedBy` is ignored, so the query cannot translate.
**Evidence:** IQueryableHelper `.Search()` on a Baraem Nursery entity failed to translate through the ignored `CreatedBy` (ApplicationUser) navigation; `.SearchIn` with the child's name fixed it.
**Apply to:** `iqueryable-helper`, `paged-query`.
