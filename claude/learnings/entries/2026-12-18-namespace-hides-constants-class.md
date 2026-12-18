---
date: 2026-12-18
type: failure
scope: basemvs-family
source: BaseMVS, web
status: new
---
**Lesson:** Never name a new namespace segment after an existing static constants class (e.g. namespace `*.Common.Quotas` next to class `Constants.Quotas`) without checking every file under a sibling namespace of the same name; in such files `Quotas.X` binds to the namespace (CS0234). Use a using alias (`QuotaConstants = ...Constants.Quotas`), as the template's quota classes do.
**Evidence:** BaseMVS M0 item 2: `AnnouncementsQuota` in `BaseMVS.Infrastructure.Services.Quotas` wrote `Quotas.Announcements` → CS0234; `SeatsQuota` already used the alias.
**Apply to:** csharp-style (naming), cqrs-feature, any new `Common/<Name>` folder in BaseMVS-family apps.
