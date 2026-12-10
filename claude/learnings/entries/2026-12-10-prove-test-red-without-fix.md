---
date: 2026-12-10
type: decision
scope: global
source: basemicroservices, web
status: new
---
**Lesson:** When a new test is the proof that a bug is fixed, temporarily revert the fix (one line), run the test, see it go red, restore. Report "verified red without the fix" in the commit/plan.
**Evidence:** #138 consumer outbox test timed out with `AddConfigureEndpointsCallback` commented out, passed with it; cost one targeted rebuild (~1 min).
**Apply to:** bug-fix workflow, `build-test-runner` usage, any "Done when" that names a new test.
