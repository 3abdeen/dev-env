---
date: 2026-12-25
type: environment
scope: basemvs-family
source: Baraem, web
status: new
---
**Lesson:** Split the Integration suite by how long the parts take, not by how many tests they have, and make the last part "everything the others leave out" so that no test is skipped.
**Evidence:** In Baraem's run with four processes, `.Features.Nursery.E` (94 tests) took 12 minutes while 311 others took 7, so the whole run waited for one part. BaseMVS and Facility360 take 3 minutes with three processes.
**Apply to:** Baraem's full run: split `.Nursery.E` further before adding processes (4 cores; more overloads the machine).
