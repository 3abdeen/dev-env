---
date: 2026-12-17
type: failure
scope: basemvs-family
source: BaseMVS, web
status: new
---
**Lesson:** When an account can be in more than one tenant, read every per-tenant value (tenant-role permissions, features, member status, role name) for the session tenant explicitly, and put the tenant in the cache key.
**Evidence:** BaseMVS `PermissionService` merged the user's `TenantUserRole`s from every tenant, with no tenant filter. That was harmless with one tenant per user but leaked permissions once multi-membership landed. Fixed in BaseMVS PR #20, lesson 27.
**Apply to:** `cqrs-feature`, `security-reviewer` and any app made from BaseMVS that adds per-tenant data.
