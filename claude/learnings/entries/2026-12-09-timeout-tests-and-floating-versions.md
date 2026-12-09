---
date: 2026-12-09
type: failure
scope: global
source: basemicroservices, web
status: new
---
**Lesson:** (1) A timeout test must make the work unable to finish on its own (`Task.Delay(Timeout.InfiniteTimeSpan, ct)`); never race a short budget against a slightly longer delay. (2) With floating package versions (EF `10.0.*`), CS1705 "higher version than referenced assembly" right after a new patch ships is a stale restore: run `dotnet restore --force-evaluate`.
**Evidence:** a 50 ms budget vs 200 ms delay test failed 1 run in 4 under parallel load; an EF 10.0.15/10.0.16 CS1705 disappeared after a forced restore.
**Apply to:** `csharp-style` (tests), `build-test-runner`.
