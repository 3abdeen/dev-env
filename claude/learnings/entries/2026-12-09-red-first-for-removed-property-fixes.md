---
date: 2026-12-09
type: idea
scope: global
source: chat, web
status: new
---
**Lesson:** When a security fix works by deleting a client-settable property, write the red test against the attacker's wire body (deserialize the hostile JSON into the request, run the handler, assert the privileged outcome never happens), not against the property, so the test compiles and fails before the fix and still passes after. Pair it with a reflection architecture gate that forbids the property names on any anonymously reachable request.
**Evidence:** a test that set the property directly would not compile after the fix; the JSON-body test failed on the numeric and string forms before the fix, and string enums need the same converter the API uses or the test fails for the wrong reason.
**Apply to:** the `csharp-style` / `cqrs-feature` testing guidance for security fixes.
