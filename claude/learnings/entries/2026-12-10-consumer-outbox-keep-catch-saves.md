---
date: 2026-12-10
type: failure
scope: global
source: basemicroservices, web
status: new
---
**Lesson:** When moving MassTransit consumers under the EF consumer outbox, never strip every mid-consume `SaveChangesAsync`: a consumer that saves inside try/catch and publishes a failure event from the catch loses that failure path if the save moves to the outbox's final commit. Keep those saves (they run inside the outbox transaction); gate on the `IUnitOfWork` dependency, not on save calls.
**Evidence:** BaseMicroservices #138: 16 Infrastructure consumers (drill/failover/restore, wallet debit) publish `...FailedEvent` from a catch around their save; plan v1 said remove all saves, changed to v2.
**Apply to:** `integration-event` skill, any outbox/inbox retrofit in BaseMicroservices or BaseMVS-family apps.
