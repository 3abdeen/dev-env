---
date: 2026-12-17
type: failure
scope: basemvs-family
source: BaseMVS, web
status: new
---
**Lesson:** When the caller names the target (switch to tenant X, act on item X), the atomic unit re-checks X itself and fails closed before its first write; never pass X as a "preferred" value to a resolver that falls back. Never test a rollback on the EF InMemory provider: it ignores transactions, so the write stays.
**Evidence:** SwitchTenant checked the membership in the handler, then `RotateRefreshTokenAsync` called `ResolveSessionTenantAsync(user, X)`, which fell back to another tenant when X ended meanwhile, and answered success in a tenant nobody asked for (security review of PR-B). The first fix (refuse after the swap, then roll back) still failed its InMemory test with 403: the refresh token stayed revoked.
**Apply to:** `cqrs-feature`, `hierarchy-guard`: commands that take a target id and call a service doing the write; tests of rollback paths (use the SQL Server fixture).
