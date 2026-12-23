---
date: 2026-12-23
type: failure
scope: global
source: basemvs, web
status: new
---
**Lesson:** Ahmed merges within minutes. Before pushing to a branch with a PR, or editing the PR's text, check that it is still open, and stop if it is not: a merged PR needs a new one.
**Evidence:** BaseMVS PR 50 was merged before a second commit was pushed to its branch; the check and the edit were in one command, so the merged PR got a wrong title and text (put back) and the commit needed PR 51.
**Apply to:** every follow-up commit on an open PR. See also `2026-12-18-verify-merge-took-all-commits.md`.
