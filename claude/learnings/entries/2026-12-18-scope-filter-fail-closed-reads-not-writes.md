---
date: 2026-12-18
type: decision
scope: basemvs-family
source: Baraem (M4), web
status: promoted (claude/agents/security-reviewer.md)
---
**Lesson:** A new query filter that narrows rows 'when the scope says so' must fail closed while the scope is unresolved, on reads; do not apply the same rule to writes, because background work (tenant data seeders) writes without a scope.
**Evidence:** Baraem's guardian child filter showed everything before the scope resolved; making reads fail closed fixed it, while a write rule on an unresolved scope broke the seeders at provisioning.
**Apply to:** Query filters / save interceptors added through `IModelFilterContributor` or similar seams.
