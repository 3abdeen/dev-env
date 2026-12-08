---
name: new-microservice
description: Scaffold a new bounded-context service in BaseMicroservices (Domain/Application/Infrastructure/Api) by copying the Support service skeleton and following the platform contracts — Program.cs, ApplicationModule, gateway route, tenancy, outbox.
---
<!-- dev-env -->
# New BaseMicroservices service

Read `.agents/AGENTS.md` first. Ask the user before creating the projects (this touches the solution file and gateways).

## Skeleton
- Copy the 4 projects of `src/Services/Support/` → `src/Services/<Name>/` and rename namespaces, assembly names and folders. Delete Support-specific features, keep the wiring.
- Services never reference another service's projects. Shared contracts go in `src/Contracts/Contracts.IntegrationEvents.<Domain>/` (only when >1 service consumes them) or `Contracts.ServiceClients`.
- Add the projects to the solution.

## Program.cs contract (exactly this order)
```csharp
var builder = MicroserviceHost.CreateBuilder(args);
builder.AddBuildingBlocksApi();
builder.AddInfrastructureServices();
builder.AddApplicationServices();
builder.AddServiceSpecificServices();
var app = builder.Build();
app.UseBuildingBlocksApi();
app.Run();
```
- Application layer self-registers through a class inheriting `ApplicationModule`.
- Infrastructure registers its DbContext **and** `IUnitOfWork` (missing registrations were a real runtime blocker in Support/Localization — check both).

## Persistence & messaging
- Own database per service; tenant-scoped services use Finbuckle DB-per-tenant (`IMultiTenant`, tenant connection from MasterTenantDb).
- MassTransit native EF outbox: `UseBusOutbox()` + `UseEntityFrameworkOutbox<TDbContext>` with InboxState. No custom Outbox table. Verify the consumer-side inbox is actually wired.
- Publish only via `IEventBus.PublishAsync<T>()` from the Application layer — see `integration-event`.

## API & security
- Controllers inherit `ApiControllerBase` (auto `/api/v1/[controller]`), one-liner actions.
- Every request classified for the hierarchy guard — see `hierarchy-guard`; startup fails otherwise.
- Permissions/features as `[PermissionDefinition]` / `[FeatureDefinition]` seeds; enforcement on controllers only.

## Gateways & orchestration
- YARP route in `Gateway.Admin` and/or `Gateway.Public` config.
- Register in the Aspire AppHost / docker-compose the same way the neighbouring services are.

## Verify
`build-test-runner` on the whole solution; then run the service and hit its health endpoint. Record the decision in `.agents` (`agents-memory`).
