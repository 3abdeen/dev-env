---
date: 2026-12-12
type: environment
scope: global
source: basemicroservices, web
status: new
---
**Lesson:** In cloud sessions `dotnet-install.sh --channel 10.0` hangs retrying, because resolving a channel needs `ci.dot.net` and `aka.ms`, which the proxy refuses (`connect_rejected 403`). Download the SDK tarball directly from `builds.dotnet.microsoft.com` (allowed) and extract it: `https://builds.dotnet.microsoft.com/dotnet/Sdk/<version>/dotnet-sdk-<version>-linux-x64.tar.gz` into `~/.dotnet`, then `dotnet tool install -g Aspire.Cli --version 13.6.5` works (NuGet is allowed).
**Evidence:** BaseMicroservices setup turn 2026-12-12: the installer was still retrying after a minute ([agent-proxy] listed ci.dot.net ×3 and aka.ms); `curl` of the 10.0.404 tarball returned 200 (243 MB) and `dotnet --list-sdks` showed 10.0.404.
**Apply to:** `setup.sh` step a) (try the pinned tarball before the apt fallback); BaseMicroservices `CLAUDE.md` "Claude Code" section, which says to use `dotnet-install.sh --channel 10.0`.
