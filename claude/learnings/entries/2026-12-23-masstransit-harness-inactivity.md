---
date: 2026-12-23
type: failure
scope: basemicroservices
source: BaseMicroservices, web
status: new
---
**Lesson:** In MassTransit harness tests, never call `Published.Select<T>()` without a token in the middle of a test: it waits until the harness is idle, and later waits then give up at once. Pass `new CancellationToken(true)` to read what is there now.
**Evidence:** Two saga tests failed with "was not consumed". A longer inactivity timeout did not help; the canceled token did.
**Apply to:** saga and consumer unit tests that check something was not published and then continue.
