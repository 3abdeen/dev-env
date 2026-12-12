---
date: 2026-12-12
type: failure
scope: global
source: AppShield, web
status: new
---
**Lesson:** Never let a release-only CI step (one that runs only on `vX.Y.Z` tags) be its first run. Every toolchain the publish job uses (e.g. Windows MSBuild of a `.vcxproj`) must also run on PRs and main pushes in a secret-free form (Debug build), so a tag can only fail on secrets, not on tooling.
**Evidence:** AppShield `v1.0.0` and `v1.2.0` publish runs both failed at "Build Windows native core": `msbuild` was not on PATH in pwsh on `windows-latest` (missing `microsoft/setup-msbuild@v2`). Tags are append-only, so each failure used up a version number. Fixed in AppShield PR #2 with a `native-windows` job on PR/main.
**Apply to:** any repo whose publish job uses a toolchain other than the PR CI's; the `new-project` skill and release workflows.
