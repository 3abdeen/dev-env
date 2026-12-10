---
date: 2026-12-10
type: environment
scope: global
source: basecms, web
status: new
---
**Lesson:** A cloud worker restart stops `dockerd`, the SQL Server container and every app the session started; the docker volume survives. After a restart: `nohup dockerd &`, wait for `docker info`, `docker start devenv-sql devenv-smtp`, then start the apps again (re-running the whole `setup.sh` is not needed).
**Evidence:** BaseCMS V8, 2026-12-10: after "This session's worker process was restarted", `docker ps` said the daemon was not running and Admin/Web were gone; the three commands above brought SQL Server back with the database intact in under a minute.
**Apply to:** cloud sessions that run integration or E2E tests; `setup.sh` could offer a `--restart-services` step.
