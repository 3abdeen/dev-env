---
date: 2026-12-09
type: failure
scope: global
source: basecms, web
status: new
---
**Lesson:** `install.js`'s self-test should validate only the skills dev-env installs (the manifest), not every folder in `~/.claude/skills`. Claude Code web brings its own `session-start-hook` skill whose `name:` (`startup-hook-skill`) differs from its folder, so the self-test reports a failure that is not ours.
**Evidence:** `node claude/install.js` in a web container, 2026-12-09: `FAIL [skills] session-start-hook: name "startup-hook-skill" ≠ folder "session-start-hook"`, `37 pass, 0 warn, 1 fail`.
**Apply to:** `claude/install.js` self-test (skills check).
