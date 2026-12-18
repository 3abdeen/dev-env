---
date: 2026-12-18
type: environment
scope: global
source: Baraem, web
status: new
---
**Lesson:** In a cloud container where `docker info` fails, start `containerd` first (`nohup containerd &`, wait ~5 s), then `nohup dockerd &`; dockerd alone can time out waiting for containerd.
**Evidence:** dockerd repeatedly failed to start in Baraem cloud sessions until containerd was started by hand first.
**Apply to:** Cloud sessions running SQL Server test containers (`scripts/test_with_sqlserver.sh`).
