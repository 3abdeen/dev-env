---
date: 2026-12-24
type: failure
scope: basemvs-family
source: Baraem, web
status: promoted (claude/skills/iqueryable-helper/SKILL.md)
---
**Lesson:** `SearchTerm` reaches a handler already folded (ة to ه, ى to ي, punctuation to spaces). Never compare it with a `Contains` of your own on the text as written: use `SearchIn` in SQL and `InMemoryTextMatcher` in memory. Test a search with a name that has ى or ة, and with a number that has a hyphen.
**Evidence:** Baraem, web app on the real API: a list in memory found nothing for `ليلى` or `EN-2026-0001`, and `INV-0001` found four invoices because it was cut at the hyphen. Every test had used a name without those letters.
**Apply to:** list handlers and their tests; `RequestStringTrimmingBehavior` in BaseMVS still cuts numbers at the hyphen (fixed in Baraem with `SearchTerms`).
