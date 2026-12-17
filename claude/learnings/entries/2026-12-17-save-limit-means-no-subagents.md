---
date: 2026-12-17
type: correction
scope: global
source: BaseMVS, web
status: new
---
**Lesson:** When Ahmed says "save limit", spawn no subagents unless the task truly cannot be done inline. Run builds and tests in the main session and filter the output down to errors and counts (`grep -E " error | warning |Error\(s\)|Passed!|Failed!|Error Message"`).
**Evidence:** He had listed build-test-runner and security-reviewer as allowed. After the build-test-runner call he wrote: "why subagents ! i said i need to save limit as much as you can !". A filtered direct run returned the same facts for less usage.
**Apply to:** `CLAUDE.md` cost rules ("Delegate builds and test runs to build-test-runner") — candidate for promotion: make delegation the exception when usage is the stated constraint.
