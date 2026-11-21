---
phase: 04-bundled-lore-library
plan: 08
subsystem: content
tags: [lua, lore, stories, branching, verbatim-check]

requires:
  - phase: 04-07
    provides: batch B stories and the Phase 4 writing and review workflow
provides:
  - b:hakkar, b:musha_anshe and b:grom_cenarius bundled lore retellings
  - Library at 8 bundled lore stories, 3 branching
affects: [04-09, 04.1-gui-design]

tech-stack:
  added: []
  patterns:
    - "Batch review record with verbatim results and dev zip path, owner approval recorded before closing the plan"

key-files:
  created:
    - Stories/Hakkar.lua
    - Stories/MushaAnshe.lua
    - Stories/GromCenarius.lua
    - .planning/phases/04-bundled-lore-library/04-REVIEW-batchC.md
    - .planning/phases/04-bundled-lore-library/drafts/b_hakkar.md
    - .planning/phases/04-bundled-lore-library/drafts/b_musha_anshe.md
    - .planning/phases/04-bundled-lore-library/drafts/b_grom_cenarius.md
  modified:
    - lmtyas.toc
    - tests/bundled_spec.lua
    - tools/verbatim_sources.json

key-decisions:
  - "Grom and Cenarius ('Blood in Ashenvale') branches on orc or night elf account first, rejoining at the fountain, location unnamed"
  - "Corrupted Blood appears only as a whispered folk legend; Elune link for Mu'sha and An'she told only as a guess"
  - "Owner approved all three stories as drafted (blanket approval, 2026-11-21)"

patterns-established:
  - "EXPECTED_LORE raised to 8 in tests/bundled_spec.lua as the roster count gate"

requirements-completed: [CONT-01, CONT-02, CONT-03, CONT-04, VOICE-02]

duration: n/a
completed: 2026-11-21
---

# Phase 4 Plan 08: Batch C Lore Stories Summary

**Hakkar, Mu'sha and An'she, and the branching Grom and Cenarius retellings complete the 8-story bundled lore roster, all owner-approved with a clean verbatim check.**

## Accomplishments
- b:hakkar (28 lines, eerie), b:musha_anshe (24 lines, mythic), b:grom_cenarius (branching, 2 options, 28 lines per path, tragic), each with race/faction variants and five-section backgrounds citing warcraft.wiki.gg.
- Verbatim check: 0 FAIL on all three (longest shared run 5 words); no allowlist additions.
- luatest default and --release: 26 specs, 0 failures with EXPECTED_LORE = 8.
- Dev zip: E:\Egna_appar\lmtyas\dist\lmtyas-44afc95-dirty-dev.zip.

## Task Commits
1. Task 1 (Hakkar, Mu'sha and An'she): 5fd3158
2. Task 2 (Grom and Cenarius, Hakkar fix, EXPECTED_LORE 8, gates, drafts, zip): 44afc95
3. Review record: 6f47914
4. Task 3 (owner approval recorded): d0ca0cb

## Deviations from Plan

**1. [Rule 1 - Bug] SHRUG animation token silently rejected**
- **Found during:** Task 2
- **Issue:** A line used the SHRUG anim token, which Story.Register rejects as invalid, so the story vanished from the Library. The test only asserted a `>=` count, which masked it.
- **Fix:** Changed to TALK in Stories/Hakkar.lua.
- **Commit:** 44afc95

**2. [Rule 1 - Quality] Verbatim rewordings**
- Several lines were reworded after the verbatim check flagged shared runs, in Hakkar and Mu'sha and An'she.
- **Commit:** 44afc95

**3. [Rule 3 - Blocking] CRLF restoration of tests/bundled_spec.lua**
- The file is CRLF; the edit to EXPECTED_LORE changed line endings, which were restored so the diff is one line.
- **Commit:** 44afc95

## Issues and Concerns
- Story.Register rejects invalid bundled stories silently: a bad bundled story disappears from the Library with no error. Consider a dev-mode warning or a per-story registration assertion.

## Known Stubs
None.

## Self-Check: PASSED
Files and commits 5fd3158, 44afc95, 6f47914, d0ca0cb verified in git log.
