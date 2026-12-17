---
date: 2026-12-17
type: failure
scope: basemvs-family
source: BaseMVS, web
status: new
---
**Lesson:** An after-commit (outbox) handler that must act on "the rows this operation changed" takes them from the event (ids, or the operation's own timestamp), never from a status query: a status also matches rows that an older operation changed.
**Evidence:** Offboarding sign-out selected members by `Status == Removed` and also force-logged-out people removed months earlier; fixed by carrying `OffboardedAtUtc` on `TenantOffboardedDomainEvent`.
**Apply to:** `integration-event` skill (domain events and outbox handlers).
