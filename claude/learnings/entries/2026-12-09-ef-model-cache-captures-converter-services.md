---
date: 2026-12-09
type: failure
scope: global
source: basemicroservices, web
status: new
---
**Lesson:** EF Core builds the model once per DbContext type, so a value converter created in `OnModelCreating` keeps the services (e.g. `IEncryptionService`) of the first context ever built. Register such services as one singleton per process, and make every test build its contexts with the same instance; never vary them per context.
**Evidence:** a test asserting that a connection string was stored encrypted passed alone and failed in the full run: earlier tests had built `TenantDbContext` with a pass-through design-time service, and the cached model kept it.
**Apply to:** `ef-entity` skill ([Encrypted] columns), any converter or query filter that captures a service; test fixtures that construct DbContexts by hand.
