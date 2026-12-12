---
date: 2026-12-12
type: failure
scope: global
source: AppShield 1.3.0 security review (3abdeen/AppShield#4)
status: new
---
**Lesson:** When one signing key starts to sign a second kind of token, every verifier of the first kind must refuse the second. This applies most of all to hand-written parsers that pick fields by substring. Each kind needs its own prefix, header version and `type` claim, and every verifier must check all three. Add a regression test that feeds each kind's tokens to every other verifier.
**Evidence:** AppShield added ES256 credit vouchers signed with the licence key. The native `Fn3` (licence validation) found the fields by substring, skipped the machine check when `machineId` was empty, and had no prefix or version check. As a result it returned `is_valid=1` for a voucher. The .NET path was safe because it compares canonical JSON byte for byte. Fixed in c8ee6e4 with `test_credit_voucher_never_passes_as_licence`. The security-reviewer agent found the bug before release, and the test confirmed it.
**Apply to:** Any repo where one key signs licences, vouchers, update manifests or results. This is a candidate rule for the AppShield AGENTS.md.
