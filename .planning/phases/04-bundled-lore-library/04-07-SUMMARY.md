---
phase: 04-bundled-lore-library
plan: 07
subsystem: content
tags: [lore, defias, karazhan, naralex, verbatim-check, owner-review]
requires:
  - phase: 04-06
    provides: batch A approved voice and framing limits
provides:
  - b:defias linear lore retelling (Westfall, tragic)
  - b:karazhan linear lore retelling (Deadwind Pass, legend framing, tragic)
  - b:naralex linear lore retelling (The Barrens, eerie)
  - owner-approved batch B review record
affects: [04-08, 04-09]
tech-stack:
  added: []
  patterns: [wanderer-at-the-fire voice, hearsay framing, background sheet with warcraft.wiki.gg sources]
key-files:
  created:
    - Stories/Defias.lua
    - Stories/Karazhan.lua
    - Stories/Naralex.lua
    - .planning/phases/04-bundled-lore-library/drafts/b_defias.md
    - .planning/phases/04-bundled-lore-library/drafts/b_karazhan.md
    - .planning/phases/04-bundled-lore-library/drafts/b_naralex.md
    - .planning/phases/04-bundled-lore-library/04-REVIEW-batchB.md
  modified:
    - lmtyas.toc
    - tests/bundled_spec.lua
    - tools/verbatim_sources.json
key-decisions:
  - "EXPECTED_LORE raised to 5 (stalvan, hogger, defias, karazhan, naralex)"
  - "Karazhan tower visibility in Deadwind Pass on Forever not confirmed by owner; deferred to 04-09 UAT"
  - "Allowlist extras only for proper nouns: Westfall, Sentinel_Hill, Khadgar, Anduin_Lothar, The_Barrens"
requirements-completed: [CONT-01, CONT-02, CONT-03, CONT-04, VOICE-02]
duration: n/a (spans owner review)
completed: 2026-11-21
---

# Phase 4 Plan 07: Batch B Lore Retellings Summary

Three original, hearsay-voiced lore retellings (Defias, Karazhan, Naralex) with variants and backgrounds, verbatim-checked clean and owner-approved without revisions.

## Accomplishments
- b:defias "The Stonemasons' Unpaid Debt": 29 lines, 3 variant lines
- b:karazhan "The Tower in Deadwind Pass": 28 lines, 3 variant lines, who struck Medivh told as two rumours
- b:naralex "The Dreamer of the Wailing Caverns": 25 lines, 3 variant lines
- Verbatim check: 0 FAIL for all three (longest shared run 5 words)
- luatest default and --release: 26 specs, 0 failures
- Owner approved batch B on 2026-11-21 (blanket approval, no revisions)

## Task Commits
1. Task 1 b:defias and b:karazhan: 201d9ef
2. Task 2 b:naralex, EXPECTED_LORE 5, review gates: 9b1a688
3. Background rewording to clear verbatim FAILs: 58b27f4
4. Dev zip path recorded: 4e603fd
5. Task 3 owner approval recorded: 7db024c

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Verbatim FAILs in defias/karazhan backgrounds**
- **Issue:** Background text shared long runs with source pages.
- **Fix:** Reworded the backgrounds. Commit 58b27f4.

**2. [Rule 3 - Blocking] CRLF/LF mismatch in tools/verbatim_sources.json**
- **Issue:** The file uses CRLF line endings while edits introduced LF, risking a noisy whole-file diff.
- **Fix:** Kept the file's line-ending convention consistent when adding the extras entries, so the diff stays limited to the 11 added lines.

## Deferred to UAT
- **Karazhan A3:** The owner did not confirm that the tower is visible in Deadwind Pass on Forever. Legend framing was approved. Plan 04-09 must check tower visibility in game and adjust the Karazhan framing if needed.

## Known Stubs
None.

## Self-Check: PASSED
Commits 201d9ef, 9b1a688, 58b27f4, 4e603fd, 7db024c exist; story files and review record present.
