---
date: 2026-12-17
type: decision
scope: basemvs-family
source: Baraem, web
status: promoted (claude/skills/new-project/SKILL.md)
---
**Lesson:** To copy a merged template PR into an app made from it, take the template commit's diff, rename with `sed 's/BaseMVS/<App>/g; s/basemvs/<app>/g; s/BASEMVS/<APP>/g'`, then `git apply --check` and `git apply`. The template's `.agents/new-app/STATE.md` and `.agents/new-app/15-template-upstream.md` correspond to the app's `.agents/STATE.md` and `.agents/memory/15-template-upstream.md`. Edit those two by hand, and the template's own `.agents/` and README "create an app" section too. Regenerate generated files such as `Docs/developer-guide/index.html` instead of patching them.
**Evidence:** BaseMVS #23 (1b5f7d6) went into Baraem PR #1 this way. Scripts and chapters applied cleanly. The regenerated guide also picked up drift the app had inherited.
**Apply to:** the `new-project` skill (keeping an app in step with its template) and `15-template-upstream.md` (the reverse direction of a base fix).
