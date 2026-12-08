---
date: 2026-12-08
type: environment
scope: global
source: chat, web
status: promoted (claude/agents/Explore.md)
---
**Lesson:** With a Claude subscription the built-in `Explore` subagent runs on Opus, not Haiku. Override it with a user agent named `Explore` and `model: haiku`.
**Evidence:** code.claude.com/docs/en/sub-agents (checked 2026-12-08); Claude had wrongly told Ahmed Explore uses Haiku.
**Apply to:** model routing; any cost advice about subagents.
