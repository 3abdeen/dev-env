---
date: 2026-12-19
type: failure
scope: basemvs-family
source: baraem, web
status: new
---
**Lesson:** A visibility rule like "ended within N days" needs the end date limited to today or earlier, or a far-future end date makes the window permanent. Refuse it in the validator, or bound the filter to `end <= today`.
**Evidence:** Baraem 47a: `EndEnrolment`/`TransferEnrolment` accepted `EndedOn = 2100-01-01`, so the old branch kept seeing the child (security review). They now refuse dates after today.
**Apply to:** any time-window access rule over a user-entered date.
