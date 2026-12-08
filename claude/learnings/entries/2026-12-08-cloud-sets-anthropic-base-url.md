---
date: 2026-12-08
type: environment
scope: global
source: dev-env, web
status: promoted (hooks/devenv-session-check.js)
---
**Lesson:** Claude Code web sessions set `ANTHROPIC_BASE_URL` themselves; it is not a billing problem. Only `ANTHROPIC_API_KEY`, `ANTHROPIC_AUTH_TOKEN` and the Bedrock/Vertex/Foundry switches indicate API billing.
**Evidence:** `env` in a cloud session, 2026-12-08.
**Apply to:** the billing check hook and validator.
