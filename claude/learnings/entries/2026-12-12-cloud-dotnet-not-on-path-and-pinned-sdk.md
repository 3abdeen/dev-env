---
date: 2026-12-12
type: environment
scope: global
source: issuetracker, web
status: new
---
**Lesson:** In cloud sessions, a tool installed by `setup.sh` into `~/.dotnet` is invisible to Claude's shells, because they are non-interactive and never read `~/.bashrc`. Link binaries into `/usr/local/bin`. `dotnet-install.sh --channel` looks the version up on `ci.dot.net`, which is blocked; pass `--azure-feed https://builds.dotnet.microsoft.com/dotnet`. A repo `global.json` with `rollForward: latestPatch` accepts only its own feature band (10.0.116 rejects 10.0.405), so install the pinned version too; in CI use `setup-dotnet` with `global-json-file`.
**Evidence:** `dotnet: command not found` although `/tmp/dotnet-install.log` said "Installation finished successfully" and `/root/.dotnet/sdk/10.0.405` existed. IssueTracker Development pins 10.0.116, and its CI used `dotnet-version: 10.0.x`. Fixed in dev-env PR #7 and IssueTracker PR #1.
**Apply to:** `setup.sh` (done in PR #7); any workflow in a repo that has `global.json`.
