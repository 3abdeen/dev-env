---
date: 2026-12-12
type: failure
scope: global
source: basemicroservices, web
status: new
---
**Lesson:** When PR B is stacked on PR A, merging A first leaves B's base pointing at A's branch, so merging B lands it on that branch and NOT on the integration branch. Before telling the owner to merge a stack, either retarget B to the integration branch right after A merges (`PATCH repos/{o}/{r}/pulls/{n}` with `base`), or check after the merges that B's head is an ancestor of the integration branch (`git merge-base --is-ancestor origin/<B-head> origin/Development`) and report it if not.
**Evidence:** BaseMicroservices PR #15 (#161) merged into `Development` at 10:14:52Z and PR #16 (HR-10, base `s1/161-user-deactivation`) at 10:15:01Z; HR-10 was missing from `Development` and had to ride along in PR #17.
**Apply to:** the PR naming/stacking rule ("for a branch cut from an unmerged one, base the PR on that branch"): add "retarget to `Development` once the base merges, or verify ancestry at the next session start".
