---
date: 2026-12-24
type: failure
scope: global
source: Baraem, web
status: new
---
**Lesson:** When test data is changed straight in the database (a due date moved back), change every table that holds the same fact, and suspect the test data first when two screens disagree.
**Evidence:** Only the invoices' due dates were moved, not the contract's instalments: the statement showed 0 overdue and receivables 5,380. It looked like a bug and was not.
**Apply to:** runs of a web app on a real API with backdated data.
