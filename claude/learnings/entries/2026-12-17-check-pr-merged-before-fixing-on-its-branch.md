---
date: 2026-12-17
type: environment
scope: global
source: BaseMVS, web
status: new
---
**Lesson:** Before following "fix it on PR branch X", check whether PR X is already merged (`gh api repos/{o}/{r}/pulls/{n} --jq .merged`). If it is, put the fixes on a new branch off the default branch and tell Ahmed.
**Evidence:** The prompt said PR #20 was open and not merged, but it had been merged that morning. The fixes went on the session branch, as the first commit of the next PR.
**Apply to:** session start for any "resume" prompt that names an open PR.
