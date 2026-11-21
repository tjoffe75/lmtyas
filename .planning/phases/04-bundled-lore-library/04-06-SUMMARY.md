---
phase: 04-bundled-lore-library
plan: 06
subsystem: content
tags: [lore, branching, stalvan, hogger, verbatim-check, owner-review]
requires:
  - phase: 04-02
    provides: bundled story schema and verbatim check tooling
  - phase: 04-03
    provides: branching story format
provides:
  - b:stalvan branching lore retelling (Duskwood)
  - b:hogger branching lore retelling (Elwynn Forest)
  - owner-approved batch A review record with framing limits for batches B/C
affects: [04-07, 04-08, 04-09]
tech-stack:
  added: []
  patterns: [wanderer-at-the-fire first-person voice, per-telling length check, background sheet with warcraft.wiki.gg sources]
key-files:
  created:
    - Stories/Stalvan.lua
    - Stories/Hogger.lua
    - .planning/phases/04-bundled-lore-library/drafts/b_stalvan.md
    - .planning/phases/04-bundled-lore-library/drafts/b_hogger.md
    - .planning/phases/04-bundled-lore-library/04-REVIEW-batchA.md
  modified:
    - lmtyas.toc
    - tests/bundled_spec.lua
    - tests/library_spec.lua
    - tools/verbatim_sources.json
key-decisions:
  - "Stalvan framing: mystery and grudge, no pupil fixation, killing kept at 'a terrible night, and an axe', Tilloa only via the flower; carried to batches B/C"
  - "Length rule is per telling: 15-40 sendable lines on each path"
  - "Tone list unchanged: eerie, tragic, heroic, humorous, mythic"
  - "Sources cited as warcraft.wiki.gg"
requirements-completed: [CONT-01, CONT-02, CONT-03, CONT-04, VOICE-02]
duration: n/a (spans owner review)
completed: 2026-11-21
---

# Phase 4 Plan 06: Batch A Lore (Stalvan, Hogger) Summary

Two original branching lore retellings, told by a faction-neutral wanderer, with background sheets and owner approval recorded.

## Accomplishments
- b:stalvan "The Ring of Manor Mistmantle": rumour/letters branch rejoining at `manor`, 28 sendable lines per path, 4 variant lines.
- b:hogger "Hogger of the Riverpaw": brave/clever/ran branch rejoining at `dughan`, 27 lines per path, 4 variant lines.
- Verbatim check: 0 FAIL on both (only proper-noun WARNs), no allowlist entries added.
- EXPECTED_LORE raised to 2 in tests/bundled_spec.lua; both files listed in lmtyas.toc.
- Owner approved both as drafted ("approved", 2026-11-21); luatest default and --release: 26 specs, 0 failures.

## Task Commits
1. Task 1 b:stalvan: af8c5f5
2. Task 2 b:hogger, EXPECTED_LORE = 2, review gates: 7d2df51
3. Dev zip path recorded: 90c4610
4. Task 3 owner approval recorded: 546cff1

## Deviations from Plan

**1. [Rule 3 - Blocking] library_spec.lua Phase 4 filter block isolation**
- **Issue:** Shipped lore stories change the counts asserted by the Phase 4 search/filter/grouping block.
- **Fix:** The block now sets shipped lore (b: ids other than b:starter and starter-flagged) aside at its start and restores it at its end.
- **Files modified:** tests/library_spec.lua
- **Commit:** 7d2df51

## Issues Encountered
None. Steps 5/7/8/9 of the owner checklist were answered by blanket approval, not individually; recorded as such.

## Known Stubs
None.

## Next Phase Readiness
Batches B/C (04-07 to 04-09) must keep the Stalvan framing limit and the per-telling length rule.

## Self-Check: PASSED
Stories/Stalvan.lua, Stories/Hogger.lua, 04-REVIEW-batchA.md exist; commits af8c5f5, 7d2df51, 546cff1 present.
