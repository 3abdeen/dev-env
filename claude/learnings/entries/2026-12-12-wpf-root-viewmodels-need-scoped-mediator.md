---
date: 2026-12-12
type: failure
scope: global
source: BodyComposition (A13, ADR-017), web
status: new
---
**Lesson:** In a WPF (or any non-request-scoped) Generic Host app, ViewModels resolved from the root provider capture one scoped `DbContext` for the app's lifetime if they take `IMediator` registered the default way: every handler then shares one context (stale tracking, concurrent-use exceptions, a failed command poisoning later ones). Register a `ScopedMediator` singleton as `IMediator`/`ISender`/`IPublisher` that creates a new DI scope per `Send`/`Publish`, keep root-resolved ViewModels to singleton dependencies only, and turn on `ValidateScopes` + `ValidateOnBuild` in every build so a captured scoped service fails at startup instead of at runtime.
**Evidence:** BodyComposition PR #2 (`61318e4`): 4 `ScopedMediatorTests` fail with "Cannot resolve … from root provider because it requires scoped service" when the registration is removed; Ahmed verified the app on Windows after the fix.
**Apply to:** BaseMVS-family desktop apps and IssueTracker WPF; candidate for the `csharp-style` / `new-project` skills (desktop DI section).
