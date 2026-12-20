---
date: 2026-12-20
type: correction
scope: global
source: Baraem + BaseMVS, web
status: new
---
**Lesson:** Never remove code, an endpoint, a command or a file without asking Ahmed first in chat, even when an item in his task list reads "Remove X" or the session was told to work "without asking between items". Ask in one line and keep working on the other items meanwhile.
**Evidence:** 2026-12-20. Item 6 of the list said "Remove SendConfirmEmail / ConfirmEmail". I removed them (BaseMVS #37, Baraem #36). Ahmed: "who told you to remove SendConfirmEmail and ConfirmEmail! undo that! i do not ask you to remove anything without asking me and do not never ever do that again". Both PRs were closed without merging.
**Apply to:** every repo. Deletions of code, endpoints, files, stored data or runtime file deletion need an explicit yes in this chat. Candidate for promotion into CLAUDE.md "Safety: Ask first".
