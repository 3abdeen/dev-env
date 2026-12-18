---
date: 2026-12-18
type: decision
scope: basemvs-family
source: Baraem (M5), web
status: new
---
**Lesson:** Keep app-specific audiences out of template services: Baraem's parent push is `IGuardianNotifier` in the Nursery module, adding in-app Notification rows (pushed after commit through the outbox), not a method on the template's `IUserPushNotificationService`, so template files stay app-agnostic.
**Evidence:** The plan said to add `SendToGuardiansOfAsync` to `IUserPushNotificationService`; it was built in the module instead and reused by M5 to M9 (per-child, per-account, and one-guardian notices).
**Apply to:** Ports of template features into apps; `vertical-slice-task`.
