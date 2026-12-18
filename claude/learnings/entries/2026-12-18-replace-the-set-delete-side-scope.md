---
date: 2026-12-18
type: failure
scope: basemvs-family
source: Baraem (M2 security review), web
status: promoted (claude/agents/security-reviewer.md)
---
**Lesson:** In a command that replaces a whole list (set A becomes set B), load the existing rows through the caller's scope too: the delete side of the replace must not touch rows the caller cannot see. Add this to every security checklist.
**Evidence:** The M2 security review caught a cross-branch write: a 'replace the set' command loaded the existing rows without the caller's branch scope and deleted another branch's rows.
**Apply to:** `security-reviewer` checklist, `cqrs-feature` for set-replacing commands.
