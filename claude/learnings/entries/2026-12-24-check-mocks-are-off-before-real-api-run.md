---
date: 2026-12-24
type: failure
scope: global
source: baraem, web
status: new
---
**Lesson:** Before reporting anything from a web app "run against the real API", set the mock switch off explicitly (`VITE_USE_MOCKS=false`, not just unset) and check one answer really came from the API.
**Evidence:** With no variables set, a Vite app still served MSW mocks; registration looked successful. Only `traceId: "00-mock-..."` and an empty SMTP sink showed it.
**Apply to:** any frontend run or comparison against a real backend.
