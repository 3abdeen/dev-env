---
date: 2026-12-17
type: environment
scope: basemvs-family
source: Baraem, web
status: new
---
**Lesson:** Since BaseMVS #23, `bash scripts/test_with_sqlserver.sh` chooses a free port itself (the first free of 1433, 14330–14399), so `TEST_SQL_PORT` is no longer needed in cloud sessions. A reused container keeps its own port. Before every run, check `docker info`: in cloud sessions `dockerd` can stop between turns even with no worker-restart notice (containers show `Exited (255)`), so start it with `nohup dockerd &`. The script's own build does not read a scratch `nuget.config`, so build Release with `-p:RestoreConfigFile=...` first, then run the script with `SKIP_BUILD=1`.
**Evidence:** Baraem 2026-12-17: the first run passed, but a later turn got "Cannot connect to the Docker daemon"; after `dockerd` was started, the stopped `baraem-test-mssql` was restarted on its 14334 port. A new container chose 14330 while devenv-sql held 1433. This is the second time `dockerd` was found stopped (see 2026-12-10-worker-restart-stops-dockerd-and-apps).
**Apply to:** the `build-test-runner` agent prompt or a cloud note in `CLAUDE.md` ("start dockerd if `docker info` fails"); this is a candidate for promotion.
