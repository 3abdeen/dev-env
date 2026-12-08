---
name: hierarchy-guard
description: Classify every new BaseMicroservices command/query for the V5 hierarchy guard (ITenantWriteCommand, ISkipHierarchyGuard, IHierarchyProtectedCommand) and place authorization correctly. Use whenever a request is added in BaseMicroservices.
---
<!-- dev-env -->
# Hierarchy guard classification (BaseMicroservices V5)

`HierarchyGuardValidator.ValidateAssemblyCoverage()` fails startup if any request is unclassified.

## Tiers (from `IUserContext`)
Root SuperAdmin (`is_root`, seed-only) · Sub SuperAdmin · Primary TenantAdmin (`is_primary_tenant_admin`) · Sub TenantAdmin.

## Pick exactly one marker per request
| Marker | Use for |
|---|---|
| `ITenantWriteCommand` | Writes tenant operational data. Blocks Root/Sub SuperAdmins from writing; reads stay unrestricted. Default for tenant business commands. |
| `ISkipHierarchyGuard` | Safe self-service (own profile, own notifications). **Requires a comment explaining why it is safe.** |
| `IHierarchyProtectedCommand` (`Guid TargetUserId`) | Identity account/tier actions on another user only — not general approval flows. |

Queries: follow what sibling queries in the service use.

## Authorization placement
- `[HasPermission]`, `[HasFeature]`, `[HasQuota]` are **banned** on commands/queries.
- On controllers: `[Authorize(Policy = "...")]`, `[RequireFeature("...")]`, `[Authorize(Policy = "SuperAdminPolicy")]`.
- Non-HTTP callers (consumers, jobs) do an explicit entitlement check before `mediator.Send()`.
- Permissions are dot-separated keys, tenant RBAC only, seeded via `[PermissionDefinition]`.

## Verify
Build and start the service once (startup runs the coverage check), or run the test that calls `ValidateAssemblyCoverage()`.
