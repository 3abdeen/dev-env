---
date: 2026-12-10
type: failure
scope: global
source: basecms, web
status: new
---
**Lesson:** Always tell a build/test subagent to write its full output to a file in the scratchpad (`... > $SCRATCH/test.log`). A subagent can stop mid-run at the account's usage limit, and its report is then lost; the log file keeps the result.
**Evidence:** BaseCMS V8, 2026-12-10: build-test-runner (Haiku) stopped with "You've hit your 5-hour limit" after starting `dotnet test`; the test run itself finished and `fulltest.log` held every count (853/8/5/2), so nothing had to be run again.
**Apply to:** the prompts given to `build-test-runner` (and its agent definition: default to logging into the scratchpad).
