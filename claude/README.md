# Claude Code defaults (shared: PC + web)

Everything here is installed into `~/.claude` (`%USERPROFILE%\.claude` on Windows) by `install.js` — called by `setup.ps1` on the PC and by `setup.sh` at the start of every web session. Edit here, push, re-run. Never edit the installed copies: they are replaced on the next run.

| Path | Installed as | Purpose |
|---|---|---|
| `CLAUDE.md` | a managed block at the top of `~/.claude/CLAUDE.md` | Global working style, cost rules, .NET defaults, safety. Your own text outside the block is kept. |
| `settings.json` | merged into `~/.claude/settings.json` | Default model Sonnet; `ask` rules for destructive git/db/publish commands; `deny` reads of prod secrets; hooks. Your own keys win. |
| `hooks/devenv-guard-bash.js` | PreToolUse (Bash) | Asks before force push, branch delete, reset --hard, db drop/update, destructive SQL, publish, prod deploy; blocks `rm -rf /` and `~`. |
| `hooks/devenv-session-check.js` | SessionStart | Warns if `ANTHROPIC_API_KEY` or API-billing variables are set (keeps you on Claude Pro). |
| `agents/` | `~/.claude/agents/` | Model routing (below). |
| `skills/` | `~/.claude/skills/` | Playbooks from BaseMVS / BaseCMS / LawyerSecretary / BaseMicroservices. Loaded only when relevant, or with `/name`. |
| `tests/validate.js` | — | Self-test; writes `~/.claude/dev-env-report.md`. |

## Model routing (Claude Pro: every call, subagents included, uses the same limit)

| Work | Model | How |
|---|---|---|
| Normal engineering (C#, ASP.NET Core, EF, debugging, tests, refactoring) | **Sonnet** | main session default (`"model": "sonnet"`) |
| Searching an unfamiliar area | **Haiku** | `Explore` override (the built-in Explore runs on Opus with a subscription) |
| Build + test runs, failure summary | **Haiku** | `build-test-runner` — returns only errors, never logs |
| Code review before commit | **Sonnet** | `code-reviewer` |
| Hard architecture, cross-service design, stuck root cause | **Opus** | `architect` — plans only, on clear criteria |
| Auth / tenancy / payments / uploads security | **Opus** | `security-reviewer` |

Switch the main session yourself any time: `/model haiku|sonnet|opus`. Check your remaining allowance with `/usage` (or `/status`).

## Skills

`csharp-style`, `iqueryable-helper`, `cqrs-feature`, `paged-query`, `ef-entity`, `new-microservice`, `integration-event`, `hierarchy-guard`, `vertical-slice-task`, `agents-memory`, `new-project`, `learn`. Each defers to the repo's own `AGENTS.md` / `.agents/` when they differ.

## Learning loop

Claude records lessons (your corrections, failures and root causes, decisions, ideas) in `learnings/entries/` with the `learn` skill and promotes firm ones into the skills / `CLAUDE.md` by PR. See [learnings/README.md](learnings/README.md). `/learn review` lists what is waiting for promotion.

## Projects

Each repo has a small `CLAUDE.md` that imports its `AGENTS.md` (`@AGENTS.md`), so Claude Code and Antigravity read the same `.agents/` memory. New project: the `new-project` skill sets this up.

## Commands

```bash
node claude/install.js            # install / update
node claude/install.js --dry-run  # show changes
node claude/install.js --check    # self-test only
node claude/install.js --force    # also replace same-named files you wrote (backed up)
```
Backups: `~/.claude/backups/dev-env-<timestamp>/`.
