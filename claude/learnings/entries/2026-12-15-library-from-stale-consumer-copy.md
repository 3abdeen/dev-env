---
date: 2026-12-15
type: failure
scope: global
source: LawyerSecretary + IQueryableHelper, web
status: promoted (iqueryable-helper skill, CLAUDE.md)
---
**Lesson:** IQueryableHelper 2.0.0 was released from an older LawyerSecretary copy and lacked the encrypted-column guard, the page-size cap, NotSearchable, the Arabic folds and PDF options; switching LawyerSecretary to it would have reopened an encryption bug. Before a consumer moves to a shared package, diff its copy against the package source and run the library's tests on the consumer's code. Here the consumer copy passed all library tests (after `UseSearchLike()`), so it became 3.0.0.
**Evidence:** Session 312: `diff -rq` showed 4 consumer-only files and 6 differing ones; library tests 16/16 on the consumer code; Ahmed: "the Lawyer is the last version".
**Apply to:** any extraction of a shared library from a consumer (IQueryableHelper, AppShield); SQL Server `LIKE` classes (`[هة]`) do not exist on SQLite / PostgreSQL.
