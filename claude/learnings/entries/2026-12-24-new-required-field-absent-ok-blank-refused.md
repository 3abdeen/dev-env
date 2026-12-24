---
date: 2026-12-24
type: idea
scope: global
source: Baraem, web
status: new
---
**Lesson:** When a new rule needs a field that today's client does not send, accept the request where the field is absent (null) and refuse the one where it is blank. Show the missing value as "not given", and tell the client from a preview when it is needed. Make it required once the client sends it.
**Evidence:** Baraem B8: another choice than the program's rule needs a reason, and the web app has no reason field yet. Old screens keep working, a new screen cannot save an empty reason.
**Apply to:** API rules that arrive before their screens; write the follow-up (make it required) in the known issues.
