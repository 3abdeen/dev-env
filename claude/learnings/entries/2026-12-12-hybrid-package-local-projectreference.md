---
date: 2026-12-12
type: idea
scope: global
source: chat, web
status: new
---
**Lesson:** Ahmed asked whether shared libraries (IQueryableHelper, AppShield) can be used "from the same repo" instead of a package every time. Recommended: keep the versioned package as the default (CI, releases), plus an opt-in local switch (e.g. `-p:UseLocalIQueryableHelper=true` in a shared `.targets` in dev-env) that swaps the PackageReference for a ProjectReference to a sibling clone while developing the library. Git submodules were the rejected alternative: SHA versions, recursive clones, private-submodule auth in CI, and edits made in the consumer by mistake.
**Evidence:** Ahmed's question during the BodyComposition package switch, 2026-12-12. Not built yet; waiting for his go-ahead.
**Apply to:** shared-library consumption across BaseMVS-family apps; a future dev-env `.targets` file.
