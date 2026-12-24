---
date: 2026-12-24
type: failure
scope: basemvs-family
source: Baraem, web
status: new
---
**Lesson:** When a query is `[Cacheable(IsGlobal = true)]`, never let its handler depend on the caller (role, tenant, permission). Give the privileged answer its own uncached query and route.
**Evidence:** Issue #85: hiding the subscriber count per caller in the public plan query would have cached an admin's answer for everybody.
**Apply to:** `cqrs-feature`, any "show this field only to admins" change; grep the query for `Cacheable` first.
