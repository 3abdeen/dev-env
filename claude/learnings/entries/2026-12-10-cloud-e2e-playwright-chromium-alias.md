---
date: 2026-12-10
type: environment
scope: global
source: basecms, web
status: new
---
**Lesson:** In a cloud session, a .NET Playwright E2E project that pins an older Playwright cannot find the container's Chromium; do not install a browser and do not change the test code. Build an alias folder: `chromium-<pinned rev>/chrome-linux` → `/opt/pw-browsers/chromium-<rev>/chrome-linux64`, and `chromium_headless_shell-<pinned rev>/chrome-linux/` with each file linked from `chrome-headless-shell-linux64` plus a `headless_shell` link to `chrome-headless-shell`, `INSTALLATION_COMPLETE` and `DEPENDENCIES_VALIDATED` in both. Then `PLAYWRIGHT_BROWSERS_PATH=<folder>` and the channel `chromium`. Also, `dotnet` is at `/root/.dotnet` and is not on PATH: `export PATH=/root/.dotnet:$PATH DOTNET_ROOT=/root/.dotnet`.
**Evidence:** BaseCMS V8, 2026-12-10: Microsoft.Playwright 1.52 wants revision 1169 in `chrome-linux`; the container had 1243 in `chrome-linux64`. With the alias, both E2E tests passed (1 m 6 s, all nine templates).
**Apply to:** any repo with a .NET Playwright E2E project run in a cloud session; `setup.sh` could create the alias.
