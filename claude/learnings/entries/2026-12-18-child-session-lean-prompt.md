---
date: 2026-12-18
type: correction
scope: global
source: BaseMVS, web
status: new
---
**Lesson:** A session started with create_session inherits no context, so its prompt must carry the state (what merged, the next step, the decisions), and it must not tell the child to re-read STATE.md, plans or memory. Only the clones and the local package feed have to be redone. Prefer continuing in the same session unless its context is already large.
**Evidence:** Ahmed, 2026-12-18: "you should not setup and load context from beginning each time, its child chat of parent… this will save limit".
**Apply to:** continuation prompts for create_session; the clone and feed steps could move into the environment's setup script.
