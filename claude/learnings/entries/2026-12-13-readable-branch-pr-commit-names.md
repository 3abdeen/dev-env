---
date: 2026-12-13
type: correction
scope: global
source: appshield, bodycomposition, web
status: firm
---
**Lesson:** Branch names, PR titles and commit subjects must be readable: they say what the work is. A cloud-assigned `claude/<random-words>` branch is never pushed as the working branch; at session start, propose a readable one (`release/<version>`, `phase<N>/<topic>`, `feature/<topic>`, `fix/<topic>`, `learn/<topic>`) and use it once Ahmed agrees. PR titles name the release/phase and content; commit subjects keep the slice prefix (`1.4-g: …`, `13.5: …`, `A10: …`).
**Evidence:** Ahmed, 2026-12-13: "naming convention must be readable" (after work for AppShield 1.4.0 and BodyComposition Phase 13 sat on `claude/elegant-johnson-qhru5b`); earlier, 2026-12-09, he called an opaque `claude/<random>` branch "bad naming". The GitHub branch-rename API is refused by the cloud proxy: push the same commit under the new name instead; deleting the old branch needs his OK.
**Apply to:** CLAUDE.md working style (git section) and the session-start checklist.
