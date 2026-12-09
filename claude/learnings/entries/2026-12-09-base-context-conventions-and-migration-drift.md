---
date: 2026-12-09
type: failure
scope: global
source: basemicroservices, web
status: new
---
**Lesson:** When a DbContext does not derive from the app's base context (e.g. a Finbuckle `EFCoreStoreDbContext`), the base's attribute conventions (`[Encrypted]`, soft-delete filters) silently do not apply: put each convention in a shared `ModelBuilder` extension and call it from every context, after `base.OnModelCreating`. Before trusting a "migrations match the model" claim, generate a throw-away migration and diff it; a hand-written migration with a stub snapshot can be far off.
**Evidence:** BaseMicroservices Tenant: `[Encrypted]` was ignored on the Finbuckle store context; its hand-written `Init` differed from the model in ~360 column lines while the memory bank recorded "zero drift".
**Apply to:** `ef-entity` and `new-microservice` skills; any audit that grades persistence.
