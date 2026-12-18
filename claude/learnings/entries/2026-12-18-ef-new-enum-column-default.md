---
date: 2026-12-18
type: failure
scope: basemvs-family
source: BaseMVS (M0 item 3), web
status: new
---
**Lesson:** When you add a non-null enum column whose CLR default is not 0 (a property initializer such as `= Staff`), edit the generated migration's `defaultValue: (byte)0` to the real value (e.g. `(byte)1`), so existing rows get a valid value. Do not use `HasDefaultValue` in the model: EF treats the 0 sentinel as "unset".
**Evidence:** `dotnet ef migrations add AddTenantMembershipKinds` generated `defaultValue: (byte)0` (= `None`, an invalid kind) for three columns.
**Apply to:** `ef-entity` skill, migrations step.
