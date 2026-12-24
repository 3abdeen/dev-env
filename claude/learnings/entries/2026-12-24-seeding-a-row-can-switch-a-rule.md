---
date: 2026-12-24
type: decision
scope: global
source: Baraem, web
status: new
---
**Lesson:** Before seeding business rows (prices, limits, options), read what the first row switches on or off, and whether it can still be undone. Seed once with a marker, leave a group alone when an admin has touched any of it, and let values that become final when they start begin some days later.
**Evidence:** Agreed plan prices for two markets had to be added. One Egyptian row would have stopped the sale of extra branches and children there, and the plans' own prices were already the agreed ones. A price that has started cannot be deleted, so the Saudi ones start after 7 days.
**Apply to:** every `IDataSeeder` with business values; requests like "add the prices".
