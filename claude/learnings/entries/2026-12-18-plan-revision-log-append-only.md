---
date: 2026-12-18
type: correction
scope: basemvs-family
source: Baraem, web
status: new
---
**Lesson:** Never edit an existing Revision Log line in an `.agents/plans/` plan to record progress (e.g. "Not yet set" → "Set"); record the status in `.agents/STATE.md`, or add a new revision only when the plan itself changes.
**Evidence:** Baraem plan v2.1 line said the 90-day refresh setting was not yet in `appsettings.json`; editing it in place was caught and reverted (PLAN_CONVENTION and append-only rule).
**Apply to:** agents-memory, PLAN_CONVENTION work in every repo with `.agents/`.
