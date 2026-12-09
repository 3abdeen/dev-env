---
date: 2026-12-09
type: correction
scope: global
source: basecms, web
status: new
---
**Lesson:** At the start of every session, check that the dev-env setup is loaded (`~/.claude/.dev-env-manifest.json` exists and the `build-test-runner` agent is available) and which model the session runs on. If either is wrong, say so in one line before working and ask Ahmed to switch the model; never just carry on.
**Evidence:** Ahmed, 2026-12-09: "why you did not follow our skills and instruction we did in the private repo, for switching models and saving limit". Claude knew the rules lived in dev-env but never checked they were installed, ran builds and full test suites in the main session on Opus, and re-grepped an old transcript repeatedly to recover commands.
**Apply to:** `claude/CLAUDE.md` cost rules (first step of a session); `hooks/devenv-session-check.js`.
