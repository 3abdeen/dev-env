---
date: 2026-12-24
type: failure
scope: global
source: Baraem, web
status: new
---
**Lesson:** Test an offline queue also with a request that reaches the server and whose answer is lost, not only with the network off. Where one write can arrive by two routes (directly, then in a sync batch), the second route looks for the record itself, not for its own log of events.
**Evidence:** The attendance app sends a check-in directly and keeps it when no answer comes. `sync` knew only events that came by `sync`, so the saved check-in came back as a conflict for a person to decide. Found with Playwright `page.route(url, async r => { await r.fetch(); await r.abort('connectionreset') })`; `setOffline` alone did not show it.
**Apply to:** offline outboxes, retries and idempotency in any app; runs of a web app on the real API.
