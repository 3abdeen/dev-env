---
date: 2026-12-18
type: failure
scope: basemvs-family
source: Baraem (M2/M3), web
status: new
---
**Lesson:** When an app adds its first `ITenantDataSeeder`, test provisioning and tier moves end to end: tenant database operations must save after the seeders run, and a tier move must copy the tenant's rows before seeding the target.
**Evidence:** Baraem's first seeder exposed two template bugs: provisioning did not save after the seeders, and a tier move seeded the target before copying the rows (duplicates or lost data). Fixed in Baraem and in BaseMVS #32.
**Apply to:** `ef-entity`, tenant provisioning / tier-move code in BaseMVS-family templates.
