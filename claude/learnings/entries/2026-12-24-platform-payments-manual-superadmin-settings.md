---
date: 2026-12-24
type: decision
scope: basemvs-family
source: Baraem, web
status: new
---
**Lesson:** Payments to the platform are manual and approved for now; a gateway's webhook may record a payment but never approve one. Only the SuperAdmin role (not a permission an Admin can hold) manages the accounts money goes to. A change like this starts in one app, goes to BaseMVS, then to the other apps.
**Evidence:** Ahmed: "all payment for now is manual and needs approve like lawyer", "super admin only has settings for payment", and "these payments logic should add to basemvs, lawyer and facility360 also". Admins held `Admin.Finance.Manage`, so the permission alone would have let them in.
**Apply to:** any payment, wallet or checkout work in BaseMVS, Baraem, Facility360, LawyerSecretary.
