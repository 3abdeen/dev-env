---
date: 2026-12-11
type: correction
scope: global
source: basemicroservices, web
status: new
---
**Lesson:** Even when the session runs on Opus, delegate every mechanical step (clone, pull, commit + push, opening or merging PRs, builds, test runs) to Haiku agents (`build-test-runner` for build/test, a haiku `general-purpose` agent for git/PR); keep Opus for design and code only. When the Opus-worthy part is done, remind Ahmed to switch the session back to Sonnet: he asked to be reminded.
**Evidence:** mid-task on #150 Opus ran builds, test bite-checks and git itself; Ahmed: "i said clone/pull/push/create PR/Merge/build/tests with haiku" and "if i forget just remember me".
**Apply to:** CLAUDE.md cost rules ("Delegate builds and test runs to build-test-runner") — widen to git/PR/merge; every multi-step task in an Opus session.
