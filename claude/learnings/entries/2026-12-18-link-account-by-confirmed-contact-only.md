---
date: 2026-12-18
type: failure
scope: basemvs-family
source: Baraem (M4 security review), web
status: promoted (claude/agents/security-reviewer.md)
---
**Lesson:** Link an existing account by e-mail or phone only through a confirmed contact; matching an unconfirmed contact lets anyone who types someone else's phone take over or block that person's invitation.
**Evidence:** M4 security review found account takeover by contact. The template's `UserContactMatch` / `InviteTenantMemberCommandHandler.IsOpenMemberHereAsync` have the same weakness (Baraem known issue 48a); still to be fixed in BaseMVS.
**Apply to:** Invitation and account-linking code in BaseMVS-family apps; `security-reviewer`.
