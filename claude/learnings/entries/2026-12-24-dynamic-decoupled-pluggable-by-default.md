---
date: 2026-12-24
type: correction
scope: global
source: Baraem (issue #69, employees), web
status: promoted (claude/CLAUDE.md, claude/skills/ef-entity/SKILL.md)
---
**Lesson:** Design everything dynamic, decoupled, pluggable and standalone by default. A list a customer may want to change (jobs, document types, allowances, reasons) is data: a per-tenant lookup with a fixed code, translated names, an order and on/off, seeded with starters. It is not an enum. A number that is a policy is a setting. Behaviour that varies is a registered strategy or source class, not a `switch`. Keep an enum only where code has a rule for every value (a status, a contract kind), and say why.
**Evidence:** `EmployeeJob`, document type and allowance were written as enums. Ahmed: "why enums while we can make it more dynamics like lookups", then "all must to be dynamic ! who knows what will change/need tomorrow ! everything decoupled, dynamic, pluggable, standalone ... work with it always".
**Apply to:** the design of every new entity, option list, limit and rule, before the first line of code. Baraem's `StaffListItem` and `DocumentType` are the pattern.
