---
name: integration-event
description: Publish or consume a MassTransit integration event (or domain event) safely with the EF Core outbox/inbox in BaseMicroservices or BaseMVS-family apps — contracts placement, atomic SaveChanges, idempotent consumers.
---
<!-- dev-env -->
# Integration events (outbox-safe)

## Where the contract lives
- Consumed by more than one service → `src/Contracts/Contracts.IntegrationEvents.<Domain>/<Name>IntegrationEvent.cs` (record, past-tense name, only primitive/DTO members, includes `TenantId` when tenant-scoped).
- Internal to one service (saga steps) → `Sagas/<Name>/Events/`.

## Publishing (Application layer only)
```csharp
entity.DoSomething(...);                                   // tracked entity mutation
await eventBus.PublishAsync(new XHappenedIntegrationEvent(...), ct);
await unitOfWork.SaveChangesAsync(ct);                     // ONE SaveChanges commits data + outbox row atomically
```
- Never `ExecuteUpdateAsync` / `ExecuteDeleteAsync` / raw SQL in a handler that publishes: they bypass `SaveChangesAsync` and break outbox atomicity.
- Never publish from Domain or Infrastructure, never `IBus`/`IPublishEndpoint` directly from handlers (use `IEventBus`).
- Commands must be `ICommand<T>` so `TransactionBehavior` wraps them.

## Consuming
- `IConsumer<T>` in the consuming service's Infrastructure (or the repo's consumers folder); thin — map to a command and `Send` it.
- Idempotent: rely on the native inbox (`InboxState`) and make the command safe to repeat (check-then-write by natural key).
- Tenant context outside HTTP: opt into `TenantBehavior` (BehaviourOptions) for consumer/background handlers.
- Retries/redelivery configured per consumer the same way as its neighbours; poison messages go to the error queue — don't swallow exceptions.

## Verify
Build + tests via `build-test-runner`; if there are integration tests with the test harness, run the ones for this consumer.
