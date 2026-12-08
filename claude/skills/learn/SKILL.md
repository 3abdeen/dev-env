---
name: learn
description: Record what was learned — a user correction or preference, a failure and its root cause, a fix that took more than one attempt, a decision or idea — into the shared dev-env repo, and promote recurring lessons into skills or CLAUDE.md. Use at the end of any task where one of these happened, or when the user says "learn this", "remember this rule", "/learn".
---
<!-- dev-env -->
# Learning loop (shared across PC and web)

Two stores, never mixed:
| Lesson is about… | Goes to |
|---|---|
| One project (its code, domain, a bug in it, a decision for it) | that repo's `.agents/` (skill `agents-memory`: `09-known-issues.md`, `11-decision-log.md`, …) |
| How Ahmed works, his conventions across projects, Claude Code behaviour, tooling, cost, a mistake Claude should never repeat | **dev-env** `claude/learnings/entries/` |

## When to record (don't ask, just do it at the end of the task)
- Ahmed corrected the output or the approach ("no, we do X").
- A build/test/runtime failure had a non-obvious root cause, or a fix took 2+ attempts.
- A design decision, rule or idea was agreed.
- Something about Claude Code / Windows / the environment behaved unexpectedly.
Skip trivia and anything already in a skill, `CLAUDE.md`, or an earlier entry (grep first).

## 1. Find dev-env
```bash
DEVENV="$(node -p "require(require('os').homedir()+'/.claude/.dev-env-manifest.json').source" 2>/dev/null)"
# PC default: D:/Sources/dev-env   ·   web: /tmp/dev-env (or the session's dev-env checkout)
git -C "$DEVENV" pull --ff-only -q
```

## 2. Write one entry = one new file (no merge conflicts between PC and web)
`claude/learnings/entries/YYYY-MM-DD-<short-slug>.md`:
```markdown
---
date: YYYY-MM-DD
type: correction | failure | decision | idea | environment
scope: global | basemvs-family | basecms | lawyersecretary | basemicroservices | <repo>
source: <repo or "chat">, <PC|web>
status: new            # new → promoted (to skill/CLAUDE.md) | superseded-by <file>
---
**Lesson:** one or two sentences, stated as a rule ("Always…", "Never…", "When X, do Y").
**Evidence:** what happened (command, error, Ahmed's words) — short.
**Apply to:** the skill / file / situation where this matters.
```
Append-only: never edit an old entry's lesson. To correct it, add a new entry and set the old one's `status: superseded-by <new file>` (the only allowed edit).
No secrets, connection strings, customer data or large code blocks.

## 3. Share it
```bash
git -C "$DEVENV" add claude/learnings/entries/<file>
git -C "$DEVENV" commit -m "learn: <lesson in a few words>"
git -C "$DEVENV" push            # entries go straight to the default branch (text only, no behaviour change)
```
If the push fails (no access in this session), tell Ahmed in one line and leave the commit local; on the web a local commit is lost when the session ends, so also print the entry so it can be re-added.

## 4. Promote (this is how Claude actually changes behaviour)
Entries are not loaded into every session — skills and `CLAUDE.md` are. Promote when a lesson is a firm rule or has appeared twice:
1. `grep -l` the entries for the same lesson/scope.
2. Edit the right place in `claude/` — the relevant skill, an agent prompt, `CLAUDE.md` (keep it short), or `hooks/devenv-guard-bash.js` for a safety rule.
3. Set the entries' `status: promoted (<file>)`.
4. Commit on a branch `learn/<slug>`, push, open a PR — behaviour changes are reviewed by Ahmed, not pushed to the default branch.
5. Run `node claude/install.js --check` before the PR.

## `/learn review`
List `status: new` entries grouped by scope, propose which to promote and how (one line each), and do the promotions Ahmed approves.
