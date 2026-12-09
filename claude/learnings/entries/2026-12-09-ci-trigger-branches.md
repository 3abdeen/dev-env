---
date: 2026-12-09
type: failure
scope: global
source: basemicroservices, web
status: new
---
**Lesson:** When touching a GitHub workflow, check its `on: push/pull_request: branches` against the real branches (`git branch -r`): a workflow aimed at a branch that does not exist never runs and never fails. Add a `dotnet list package --vulnerable --include-transitive` gate while there.
**Evidence:** a CI workflow targeted `main` in a repo that only has `master` and `Development`, so CI had never run.
**Apply to:** `new-project`, any CI change, project audits.
