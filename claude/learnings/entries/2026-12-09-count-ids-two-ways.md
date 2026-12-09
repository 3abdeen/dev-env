---
date: 2026-12-09
type: failure
scope: global
source: basemicroservices, web
status: new
---
**Lesson:** When counting items parsed from spec documents (gaps, requirements, endpoints), cross-check the parser against a plain grep of every ID (`grep -rhoE "PREFIX-[A-Z]+-[0-9]+" | sort -u | wc -l`). Specs mix formats: headings in one file, a table in another.
**Evidence:** a spec import was reported with 3 items fewer than it held, because one file listed them in a table; found only when a generated page showed that module with zero items.
**Apply to:** any import or audit of external specs; progress parsers.
