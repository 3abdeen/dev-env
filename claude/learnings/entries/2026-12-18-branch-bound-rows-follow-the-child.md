---
date: 2026-12-18
type: decision
scope: basemvs-family
source: Baraem (M8 security review), web
status: promoted (claude/agents/security-reviewer.md)
---
**Lesson:** A row bound to a person's current sub-tenant (a parent conversation tied to the child's branch) must follow a move: on each write, check the person is in the caller's branch today and move the row (and its children rows) there; a lookup that must find the row in any branch uses its own unfiltered query.
**Evidence:** M8 security review: staff of a branch the child had left could still reply and push; staff of the new branch hit the unique index (500) because the old conversation was hidden by the branch filter.
**Apply to:** Branch-scoped entities keyed by a child or member in Baraem and BaseMVS-family apps; `security-reviewer`.
