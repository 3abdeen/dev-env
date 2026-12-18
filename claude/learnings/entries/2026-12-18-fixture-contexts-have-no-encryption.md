---
date: 2026-12-18
type: failure
scope: basemvs-family
source: Baraem (M8), web
status: new
---
**Lesson:** Test `[Encrypted]` columns with a context built with a real `AesEncryptionService`: the SQL test fixture's contexts have no encryption service and store plaintext. Never check a raw column with an unordered `TOP 1` (it can pass by luck).
**Evidence:** The M8 test 'body stored encrypted' passed with `SELECT TOP 1` (it happened to return a message without the probed word); checking every row showed plaintext. M3's child test already used its own AES context.
**Apply to:** Integration tests of `[Encrypted]` properties.
