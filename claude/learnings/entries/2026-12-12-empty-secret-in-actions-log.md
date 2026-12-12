---
date: 2026-12-12
type: environment
scope: global
source: AppShield, web
status: new
---
**Lesson:** In a GitHub Actions log, an existing secret passed through `env:` prints as `***`; a blank value (`NAME: ` with nothing after it) means the secret is missing or not a repository secret (e.g. stored under an Environment). Check this in the job log when the secrets API is blocked, and give release workflows an explicit "check release secrets" step that fails with a clear message.
**Evidence:** AppShield `v1.2.0` publish log showed `APPSHIELD_PEPPER_HEX: ` blank. The session could not read the Actions secrets endpoint, so the log was the only evidence.
**Apply to:** diagnosing failed publish runs; release workflows that need secrets.
