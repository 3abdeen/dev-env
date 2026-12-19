---
date: 2026-12-19
type: correction
scope: global
source: baraem, web
status: promoted (claude/CLAUDE.md)
---
**Lesson:** Never start a subagent or a new session without Ahmed's explicit yes in that chat, even when a task brief or a skill says to run one (for example "run the `security-reviewer` agent"). Do the work inline, or ask first with the cost in one line.
**Evidence:** Baraem PR #19: the brief said to run `security-reviewer` before the PR, so the session ran it (~84k tokens). Ahmed: "i said no sub-agents ! ... i said 100 times i want to save limit".
**Apply to:** CLAUDE.md cost rules; every brief written for a child session (don't put "run agent X" in it); skills that tell Claude to delegate.
