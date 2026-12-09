---
date: 2026-12-09
type: environment
scope: global
source: chat, web
status: new
---
**Lesson:** In a cloud session `dotnet` may be installed but not on PATH: use `export PATH=$PATH:/root/.dotnet DOTNET_ROOT=/root/.dotnet` (re-running `dotnet-install.sh` reports "already installed"). Docker is not running, so Testcontainers integration tests cannot execute; build them, say they were not run, and rely on unit and architecture tests for the red/green proof.
**Evidence:** `dotnet: command not found` while `/root/.dotnet/dotnet --version` printed an SDK; `docker ps` could not reach the daemon.
**Apply to:** any .NET task on the web; the "verified" line of every report must name what could not run.
