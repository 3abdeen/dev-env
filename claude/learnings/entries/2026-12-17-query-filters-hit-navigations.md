---
date: 2026-12-17
type: failure
scope: basemvs-family
source: BaseMVS, web
status: new
---
**Lesson:** EF global query filters also apply to navigation collections and to every repository read, using the caller's session tenant. A read about another tenant (the tenant being joined) or about a person across tenants must use `IgnoreQueryFilters()`, scope by the tenant id or person, check soft delete explicitly, and be tested from a session in another tenant.
**Evidence:** BaseMVS PlanSeatGuard counted `u.Memberships` and read the subscription through filtered repos. A caller in tenant B saw 0 seats used and "no active subscription" for tenant A. The security review found the count; the SQL Server seat-race test found the subscription read (BaseMVS lesson 28, PR #21).
**Apply to:** `ef-entity`, `cqrs-feature`, `security-reviewer`; related to 2026-12-17-per-tenant-data-needs-session-tenant.md.
