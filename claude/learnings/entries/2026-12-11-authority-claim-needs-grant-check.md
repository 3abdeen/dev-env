---
date: 2026-12-11
type: decision
scope: global
source: basemicroservices, web
status: new
---
**Lesson:** When a fix starts issuing an authority claim (an admin flag, a tier) that some handler gates on, audit what that handler then lets the new holders do, and add the grant limit in the same change: a holder may only grant what it could have built itself (tenant-scoped, permissions it holds). Derive hierarchy claims from the stored tier, never from tenant-editable role names.
**Evidence:** BaseMicroservices #150: issuing `is_admin` alone would have let every Tenant Admin assign platform-created system roles carrying Platform permissions; closed with `IPermissionGrantPolicy.EnsureCanChangeUserRolesAsync`, proven by an integration test red without it.
**Apply to:** `hierarchy-guard` and `cqrs-feature` skills; any auth/claims change in BaseMVS-family apps and BaseMicroservices.
