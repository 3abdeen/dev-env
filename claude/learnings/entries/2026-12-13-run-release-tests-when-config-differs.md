---
date: 2026-12-13
type: failure
scope: global
source: BodyComposition, web
status: new
---
**Lesson:** When behaviour differs between Debug and Release (`#if DEBUG` gates such as "encryption always on in Release"), run the test suite in both configurations before pushing; CI may build Release while local runs are Debug.
**Evidence:** BodyComposition 13.5a passed 114/114 in Debug but every plaintext-database test failed in Release (encryption forced on); found only in 13.5c.
**Apply to:** .NET repos with configuration-dependent code paths, especially security gates.
