---
date: 2026-12-09
type: correction
scope: global
source: chat, web
status: new
---
**Lesson:** When a plan, script or artifact the user names is not in the checked-out branch, search before asking: `git ls-remote --heads origin`, fetch the likely work branch, list the user's artifacts, and list the attached/available repos. Only ask the user for a file after those come up empty.
**Evidence:** I stopped and asked for the files; the user answered "you attach all what you need". The plan, its generator scripts and the published page were all on a sibling work branch that already contained the integration branch, and a fast-forward was enough.
**Apply to:** the start of any session that references a plan/tracker by name; related to `2026-12-09-check-integration-branch.md`.
