---
date: 2026-12-24
type: failure
scope: Baraem
source: Baraem, web
status: new
---
**Lesson:** When a restricted session (a parent) writes or reads a new branch-bound entity, change both halves of the scope: the save guard (else 403) and the read filter (else an empty answer). Test with a restricted scope, and keep "whose row is it" in its own column, not in `CreatedById`.
**Evidence:** Issue #83: a parent's checkout would have answered 403 and its status page 404; every staff-scope test was green. The test contexts do not stamp audit columns either.
**Apply to:** `ef-entity`, every parent-app feature.
