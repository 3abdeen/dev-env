---
date: 2026-12-23
type: failure
scope: basemicroservices
source: BaseMicroservices, web
status: new
---
**Lesson:** With Refit 15, register clients with `AddRefitGeneratedClient<T>()`, never `AddRefitClient<T>()`. Test a new client over real HTTP, because the mistake compiles.
**Evidence:** `tenants/onboard` answered 500 at runtime: "This interface needs the reflection request builder, which is not installed" (Refit 15.2). The generated registration fixed it with no new package.
**Apply to:** any new interface in `Contracts.ServiceClients`.
