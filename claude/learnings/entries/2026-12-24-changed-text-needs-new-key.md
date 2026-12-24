---
date: 2026-12-24
type: failure
scope: basemvs-family
source: Baraem, web
status: new
---
**Lesson:** When the meaning of a seeded text changes, give it a new localization key; never only edit the value in `ar.json` / `en.json`.
**Evidence:** `LocalizationSeeder` inserts missing keys and never overwrites a row (an admin may have edited it). A corrected sentence passed its tests, and the running API on an existing database still answered with the old one. With a new key it changed.
**Apply to:** any text fix in BaseMVS-family apps; check it on a database made before the change.
