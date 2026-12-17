---
date: 2026-12-17
type: environment
scope: global
source: BaseMVS, web
status: new
---
**Lesson:** `dotnet new` does not keep the executable bit, and no post-action fixes it cleanly: the .NET 10 CLI reports the chmod action (cb9a6cf3…) as "not supported", and a run-script action (3A7C4B45…) waits at a prompt, hanging any non-interactive run without `--allow-scripts yes`. In templates, call shell scripts as `bash scripts/<name>.sh` in every doc.
**Evidence:** Baraem made from BaseMVS had `scripts/*.sh` as 644; both post-actions tried on BaseMVS PR #23.
**Apply to:** `new-project` skill; any `dotnet new` template with shell scripts.
