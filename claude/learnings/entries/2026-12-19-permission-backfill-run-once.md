---
date: 2026-12-19
type: failure
scope: basemvs-family
source: baraem, web
status: new
---
**Lesson:** A seeder that grants a new permission to existing roles must run once, guarded by a `DataMigrationMarker`, not "idempotently on every start". Otherwise it re-grants the permission after an owner removes it.
**Evidence:** Baraem `ChildHealthPermissionBackfillDataSeeder` (Children.ViewHealth) first matched "starter role without ViewHealth" on every boot (security review); it now writes marker `nursery-children-viewhealth-v1`.
**Apply to:** any data backfill of grants, settings or defaults that users can later change.
