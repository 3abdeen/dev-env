---
date: 2026-12-24
type: failure
scope: global
source: Baraem, web
status: new
---
**Lesson:** When a balance may not go below zero (drawer, wallet, stock, credit), list every movement that takes from it, undo and void included, and test each one at its limit. A check for what goes out must not run for what comes in.
**Evidence:** Expenses, transfers and refunds checked the cash drawer; voiding a cash receipt did not and took it to -120.50. After that `takesOut > balance` was true for 0 too, so putting cash back in was refused and the drawer was stuck. Found only by clicking through the screens on the real API.
**Apply to:** wallet, cashier and stock code in every repo; reviews of any "void" or "undo" command.
