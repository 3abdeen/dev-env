---
date: 2026-12-09
type: environment
scope: global
source: basecms, web
status: new
---
**Lesson:** A web session can run without the dev-env setup and nothing says so. Three causes stacked: (1) a resumed container keeps what its first setup installed and never re-runs the setup script, so a container built before `claude/` existed has no agents, skills, hooks or `model: sonnet`; (2) the Default environment's setup script clones `https://github.com/3abdeen/dev-env` without credentials, which fails now that the repo is private; (3) the script ends in `exit 0`, so the failure is silent. When dev-env must be private, a session needs dev-env attached and the script must use that checkout (or the repo must be public).
**Evidence:** BaseCMS cloud session, 2026-12-09: `~/.claude` had no `agents/` and no `.dev-env-manifest.json`; `/tmp/dev-env` was cloned 2026-12-07 at 886f948 (no `claude/` folder); `gh api repos/3abdeen/dev-env` → private; the session ran on Opus for routine build/test work.
**Apply to:** the Default environment's setup script; `setup.sh` (fail loudly when the clone or install fails); `hooks/devenv-session-check.js` (warn when the manifest is missing).
