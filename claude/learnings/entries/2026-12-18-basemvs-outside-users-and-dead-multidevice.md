---
date: 2026-12-18
type: failure
scope: basemvs-family
source: Baraem, web
status: new
---
**Lesson:** Before letting outside users (parents, clients, patients) join a BaseMVS-family tenant, give `TenantMembership` a kind: today every open membership takes a seat (`PlanSeatGuard`, `Seats` quota) and `SendToTenantAsync` / chat groups reach every member. And never promise per-plan multi-device sign-in from `Features.Core.MultiDevice`: no code reads it; single login is only the global `IdentitySettings:SingleLoginEnabled`.
**Evidence:** Baraem design reading 2026-12-17/18 (known issues 40, 41); the same `MultiDevice` gap is in LawyerSecretary (only `SingleLoginEnabled` in `LoginCommandHandler` / `GoogleLoginCommandHandler`).
**Apply to:** any plan that adds non-staff users or sells multi-device access in BaseMVS, LawyerSecretary or an app made from them; fix in the template (Baraem plan §6.3, §6.5).
