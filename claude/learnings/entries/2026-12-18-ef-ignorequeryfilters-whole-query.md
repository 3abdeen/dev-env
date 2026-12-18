---
date: 2026-12-18
type: failure
scope: global
source: Baraem, web
status: promoted (claude/agents/security-reviewer.md)
---
**Lesson:** EF Core `IgnoreQueryFilters()` turns off the filters for the whole query, outer query included, even when written inside a subquery: for an 'every branch' check, run a separate query instead of a subquery with `IgnoreQueryFilters()`.
**Evidence:** A Baraem handler used `IgnoreQueryFilters()` in a subquery to check across branches and silently lost the tenant and branch filters on the outer query too.
**Apply to:** Any EF Core handler mixing filtered and unfiltered reads; `security-reviewer`.
