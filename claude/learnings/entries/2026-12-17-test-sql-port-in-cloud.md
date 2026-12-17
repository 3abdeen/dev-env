---
date: 2026-12-17
type: environment
scope: basemvs-family
source: BaseMVS, web
status: superseded-by 2026-12-17-test-script-free-port-dockerd-stops.md
---
**Lesson:** In a cloud workspace where dev-env's services are up, `devenv-sql` already holds port 1433. Run `TEST_SQL_PORT=14333 scripts/test_with_sqlserver.sh` (and `SKIP_BUILD=1` after building Release with the local IQueryableHelper feed).
**Evidence:** `docker run ... -p 1433:1433` failed with "Bind for 0.0.0.0:1433 failed: port is already allocated" and left a container in `Created` state that blocked the next run until it was removed.
**Apply to:** `scripts/test_with_sqlserver.sh` in BaseMVS-family repos; the dev-env README section on test databases.
