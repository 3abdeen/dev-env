---
date: 2026-12-12
type: environment
scope: global
source: BodyComposition / IssueTracker, Ahmed's Windows PC
status: new
---
**Lesson:** On Windows, adding the private feed credential must target the user-level config explicitly:
`dotnet nuget add source <url> --name github-3abdeen --username <user> --password <token> --configfile %APPDATA%\NuGet\NuGet.Config`
(or `update source` with the same `--configfile`). Without `--configfile`, `dotnet nuget update source` crashes with `NullReferenceException` when the source is defined only in the repo's `nuget.config`. Omit `--store-password-in-clear-text` on Windows: the password is DPAPI-encrypted there; the flag is only needed on Linux/macOS.
Under central package management, NU1507 (multiple sources without mapping) is fixed by `packageSourceMapping` in the repo `nuget.config` (private ids → `github-3abdeen`, `*` → nuget.org), not by removing a source. See also `2026-12-12-private-feed-verify-with-local-pack.md`.
**Evidence:** Ahmed's PC setup for the AppShield 1.2.2 / IQueryableHelper 2.0.0 pins (BodyComposition, IssueTracker PRs #3, #4).
**Apply to:** README install steps of IQueryableHelper and AppShield; the `new-project` skill's feed setup; any instructions given for Ahmed's PowerShell 5.1 console (one command per block, no `&&`).
