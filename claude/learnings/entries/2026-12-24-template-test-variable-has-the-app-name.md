---
date: 2026-12-24
type: environment
scope: basemvs-family
source: Baraem, web
status: promoted (claude/skills/new-project/SKILL.md)
---
**Lesson:** When moving between the template and an app made from it, take the SQL Server test variable from that repo's `SqlServerTestFixture.ServerVariable`: `dotnet new` renamed it (`BASEMVS_TEST_SQLSERVER`, `BARAEM_TEST_SQLSERVER`).
**Evidence:** the BaseMVS integration run was started with Baraem's variable and had to be stopped and started again.
**Apply to:** porting a change with its tests to BaseMVS or another app.
