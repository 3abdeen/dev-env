---
date: 2026-12-08
type: decision
scope: basemvs-family
source: chat, web
status: promoted (claude/CLAUDE.md cost rules; agents-memory skill)
---
**Lesson:** `.agents/STATE.md` is append-only and large (BaseCMS 30 KB, LawyerSecretary 43 KB). Read only down to `## Session History`; LawyerSecretary's history is oldest-first, so the latest session is at the end.
**Evidence:** measured 2026-12-08; loading it whole costs ~8–11k tokens per session.
**Apply to:** session start in any repo with `.agents/`.
