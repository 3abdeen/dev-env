---
date: 2026-12-18
type: failure
scope: basemvs-family
source: Baraem (M7 security review), web
status: promoted (claude/agents/security-reviewer.md)
---
**Lesson:** A tenant-wide entity (no branch column) edited by branch-limited staff escapes the branch save guard: tenant-wide writes need an explicit 'caller sees every branch' check in the handler.
**Evidence:** M7 security review: branch-limited staff could edit or delete the tenant-wide fee catalog. M9 (parent announcements, tenant-wide with optional branch) applies the same check by hand.
**Apply to:** Any sub-tenant scoping (branches, departments) in BaseMVS-family apps; `security-reviewer`.
