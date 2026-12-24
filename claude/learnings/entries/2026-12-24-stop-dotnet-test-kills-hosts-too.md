---
date: 2026-12-24
type: environment
scope: global
source: Baraem, web
status: new
---
**Lesson:** To stop a `dotnet test` run, end the loop that starts it, then `dotnet test`, then the test hosts by checkout path: killing `dotnet test` alone leaves the hosts running. After resolving a merge, grep every file for `<<<<<<<` / `>>>>>>>`, also Markdown: no build finds those.
**Evidence:** Left-over hosts filled 15 GB and two full runs were wasted. Merge marks in a decision log were committed and only seen while reading the file.
**Apply to:** long test runs in cloud sessions; every merge of `Development`.
