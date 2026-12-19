---
date: 2026-12-19
type: environment
scope: basemvs-family
source: Baraem, web
status: new
---
**Lesson:** When several independent PRs branch off `Development` in one session, each appended STATE entry lands at the same place (just before `Notes:`), so the second and later merges conflict on `.agents/STATE.md`; say so in the PR bodies and keep entry numbers in PR order so the merge is resolved by keeping both blocks.
**Evidence:** Baraem PRs #20, #21 and #22 each added entries 20, 21 and 22 before `Notes:` from the same base.
**Apply to:** agents-memory skill (multi-PR sessions); the PR body's merge notes.
