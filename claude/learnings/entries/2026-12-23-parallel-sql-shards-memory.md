---
date: 2026-12-23
type: failure
scope: basemvs-family
source: baraem, web
status: new
---
**Lesson:** Run at most two integration-test parts at once on a 16 GB machine. A third fills the memory, and an unrelated endpoint test fails with a 500 after a long wait. Rerun the whole part alone before calling such a failure noise.
**Evidence:** Baraem: three parts together, 0 GB free, `SystemHealth_IsForPlatformStaffOnlyAsync` failed after 88 s; the same part alone: 494 of 494 in 6 minutes.
**Apply to:** splitting the Integration suite to save time.
