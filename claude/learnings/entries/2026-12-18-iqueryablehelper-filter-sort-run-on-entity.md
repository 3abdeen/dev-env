---
date: 2026-12-18
type: failure
scope: basemvs-family
source: Baraem (M7 security review), web
status: promoted (claude/skills/iqueryable-helper/SKILL.md, claude/agents/security-reviewer.md)
---
**Lesson:** IQueryableHelper `.Filter()` / `.Sort()` run on the entity, not the DTO: never pass client filters or sorts on an endpoint whose caller must not see some entity fields (e.g. parent lists); use explicit query parameters there.
**Evidence:** M7 security review: a parent could probe staff notes through client filters on the parent invoice / attendance / report lists. All parent lists now ignore client filters and sorts.
**Apply to:** `iqueryable-helper`, `paged-query`, any limited-audience list endpoint.
