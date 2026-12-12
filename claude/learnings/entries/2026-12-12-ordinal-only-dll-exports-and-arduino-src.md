---
date: 2026-12-12
type: environment
scope: global
source: AppShield CI (native-windows), BodyComposition firmware
status: new
---
**Lesson:** Two native-build traps.
1. A Windows DLL whose `.def` file exports with `NONAME` (by ordinal only) cannot be called through ctypes by name: `lib.Fn1` raises `function 'Fn1' not found`. Bind by ordinal (`lib[1]`) when `sys.platform == "win32"`. Linux builds of the same tests pass, so this only surfaces in a Windows test job.
2. The Arduino IDE compiles every `.c` file under a sketch's `src/`. A library that pulls in a configured copy of another `.c` file (`#include "uECC.c"`) is therefore compiled twice, with different settings. Copy the included file under a non-compiled extension (`.inc`) and patch the `#include`.

**Evidence:** The first run of the new AppShield `native-windows` ctest job failed with `AttributeError: function 'Fn1' not found`. It passed after the fix in 1ded4ec. BodyComposition `sync-voucher.ps1` copies micro-ecc's `uECC.c` as `uECC.inc`.
**Apply to:** Native test harnesses for obfuscated DLLs, and any firmware that reuses AppShield's `native/voucher`.
