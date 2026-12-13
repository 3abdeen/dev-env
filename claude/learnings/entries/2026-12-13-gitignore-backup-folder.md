---
date: 2026-12-13
type: failure
scope: global
source: AppShield, web
status: new
---
**Lesson:** The Visual Studio `.gitignore` template rule `Backup*/` (meant for VS conversion backups) silently ignores any source folder whose name starts with `Backup`. After creating a new source folder (especially `Backup*`), run `git status --short` or `git add -n` and confirm the new files appear; if they don't, `git check-ignore -v <path>` names the rule, and add a narrow negation (`!src/<Project>/Backup/`).
**Evidence:** AppShield 1.4-e put `IBackupBundleService` etc. in `src/AppShield.Storage.SqlCipher/Backup/`; the files built locally but were not staged until the negation `!src/AppShield.Storage.SqlCipher/Backup/` was added.
**Apply to:** any .NET repo using the VS `.gitignore` template; new folders named Backup/Backups in `src/`.
