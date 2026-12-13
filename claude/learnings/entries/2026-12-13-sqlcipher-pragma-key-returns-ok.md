---
date: 2026-12-13
type: failure
scope: global
source: AppShield, web
status: new
---
**Lesson:** Never put `PRAGMA key = …; SELECT …` in one SQLCipher command with `ExecuteScalar`: SQLCipher 4 answers `PRAGMA key` with an `ok` row, so `ExecuteScalar` returns "ok" and the key is never proved. Run `PRAGMA key` with `ExecuteNonQuery`, then the check query (e.g. `SELECT count(*) FROM sqlite_master`) as a second command.
**Evidence:** AppShield 1.4-f export check "opens with the passphrase" passed for any passphrase; the test `Convert.ToInt64(ExecuteScalar())` failed on "ok".
**Apply to:** any Microsoft.Data.Sqlite + SQLCipher code or test that keys a connection and verifies it.
