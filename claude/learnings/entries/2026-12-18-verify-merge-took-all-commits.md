---
date: 2026-12-18
type: failure
scope: global
source: BaseMVS, web
status: new
---
**Lesson:** After Ahmed says "merged", run `git merge-base --is-ancestor <branch tip> origin/Development` before building on it. A commit pushed after the merge (or while it was happening) is left out; open a small follow-up PR with it right away.
**Evidence:** BaseMVS #26 merged at `2a0c742`; the second commit `a593265` (seat totals, openapi) was missing and went into #27.
**Apply to:** every "merged" reply before porting to an app or stacking work.
