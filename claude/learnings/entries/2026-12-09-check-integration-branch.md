---
date: 2026-12-09
type: failure
scope: global
source: basemicroservices + lawyersecretary, web
status: new
---
**Lesson:** Before stating how another repo behaves, read its integration branch (`Development`), not the shallow clone's default branch (`master`), which can be weeks behind.
**Evidence:** a claim that a library setting was missing in LawyerSecretary came from `master`; `Development` already had it. Corrected in both repos.
**Apply to:** cross-repo comparisons, syncs (Lawyer → BaseMicroservices), audits.
