---
date: 2026-12-09
type: decision
scope: global
source: basemicroservices, web
status: new
---
**Lesson:** Every project gets the same two owner views as LawyerSecretary, generated from one data module in `.agents/progress/` (never hand-edited): a plan page in the Lawyer layout (contents, decisions, facts, phases, progress, gaps, open questions) published as a claude.ai artifact whose slug is kept in STATE.md and republished in place, and an .xlsx tracker with dropdowns, status colours, live dashboard formulas, and owner columns kept across regenerations.
**Evidence:** Ahmed asked for "the same files like in lawyer" and "the same excel sheet with colors, drop downs". Built as `progress_data.py` + `build_progress_xlsx.py` + `build_plan_page.py`.
**Apply to:** `new-project` / `agents-memory` (project init), every plan update.
