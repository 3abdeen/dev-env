---
date: 2026-12-18
type: failure
scope: basemvs-family
source: BaseMVS (M0 item 5, PR #30), web
status: new
---
**Lesson:** When you replace a config switch with a stored setting, grep the test factories and fixtures for the old config key first. Tests that relied on the override must then opt in through the new mechanism (a seeded setting row or plan). In BaseMVS unit tests, `TestRepository.For(list)` only implements `Query` and `AddAsync`: a test of a delete must wire `DeleteAsync` itself.
**Evidence:** `RelationalWebApplicationFactory` set `IdentitySettings:SingleLoginEnabled=false`. After `ISessionPolicy` replaced it, `MobileSignInSessionTests.ASecondSignIn_KeepsBothSessionsAsync` failed until the test turned the user setting off and seeded a plan with MultiDevice (`TenantPlanSeed`). A settings delete test failed because the double's `DeleteAsync` was a no-op.
**Apply to:** `cqrs-feature` tests and the migration of options into the settings kernel.
