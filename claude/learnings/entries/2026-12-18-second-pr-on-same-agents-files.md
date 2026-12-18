---
date: 2026-12-18
type: decision
scope: global
source: Baraem, web
status: new
---
**Lesson:** When a second PR from the same session must edit the same `.agents/` files (STATE.md Current Block, roadmap table) as an open PR, cut it from the first PR's branch but keep its base on `Development`, and write "contains #N's commit, merge #N first" in the body; put code-only PRs on a clean branch off `Development` with no `.agents/` edits so they never conflict.
**Evidence:** Baraem #2 (setup + STATE/roadmap) and #4 (plan doc + STATE/roadmap) — #4 cut from #2's branch, base `Development`; #3 (plans seed) touches no `.agents/` file. Keeping the base on `Development` avoids the stale-base merge of 2026-12-12-stacked-pr-merged-into-stale-base.md.
**Apply to:** the agents-memory / PR workflow when several tasks finish in one session.
