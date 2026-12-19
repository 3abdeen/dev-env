---
date: 2026-12-19
type: failure
scope: basemvs-family
source: baraem, web
status: new
---
**Lesson:** When you restrict who can read an entity (a query filter, a permission that blanks fields), check the business audit log too. It is a second read path: it is tenant-scoped only, and it decrypts `[Encrypted]` old and new values for anyone with `Audit.View`.
**Evidence:** Baraem 47a: the child branch rule and `Children.ViewHealth` were bypassed by `GetBusinessAuditLogs` until an `IAuditVisibilityRule` hid branch-bound entity types and blanked the health properties (found by the security review).
**Apply to:** any privacy or permission change in BaseMVS-family apps; the template's audit handler (Baraem added `IAuditVisibilityRule`, a candidate for upstream).
