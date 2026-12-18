---
date: 2026-12-18
type: decision
scope: basemvs-family
source: BaseMVS (M0 item 3, PR #28), web
status: new
---
**Lesson:** When a new dimension (e.g. membership kind) must narrow every tenant-wide audience, put the default on the shared scope extensions (`WhereActiveTenantMembers` / `WhereTenantMembers`, `kinds = Staff`) so all callers narrow at once, and pass `All` explicitly only where a manager action must reach anyone. When a `[HasQuota]` applies only for some values of a request, implement `IConditionalQuotaRequest.AppliesQuota(key)` on the command (checked in `QuotaGateBehaviour`); do not split the command in two.
**Evidence:** Parents must not be seats or in staff audiences; about 12 call sites were covered by changing 2 extension methods, and the guardian invitation skips `[HasQuota(Seats)]`.
**Apply to:** `cqrs-feature`, tenancy and billing changes in BaseMVS-family apps (Baraem port).
