---
date: 2026-12-19
type: failure
scope: global
source: Baraem, web
status: new
---
**Lesson:** Before proposing a "still to do" line from `.agents/STATE.md` (or a plan) as a PR, check in the code that it is not already done; STATE lines go stale when later work does them in passing.
**Evidence:** Baraem STATE item 3 said "activate the manual payment methods"; the proposal listed it as a PR, but `PaymentMethodCatalog.Seeds` already seeds InstaPay, Vodafone Cash and bank transfer as active. The PR was dropped after approval.
**Apply to:** the start-of-session proposal step (agents-memory skill): grep the code for each to-do before listing it.
