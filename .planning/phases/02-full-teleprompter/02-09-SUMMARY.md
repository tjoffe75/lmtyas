---
phase: 02-full-teleprompter
plan: 09
subsystem: uat
tags: [uat, dev-build, test-stories, campfire]
requires: [02-08]
provides:
  - Dev-only test stories d:long and d:nobg with /lmtyas load <id>
  - 02-HUMAN-UAT.md with all in-game results (complete)
affects: []
key-files:
  created: [Dev/TestStories.lua, .planning/phases/02-full-teleprompter/02-HUMAN-UAT.md]
  modified: [lmtyas.toc, tests/test_build.py, tests/edit_spec.lua, UI.lua]
decisions:
  - D-07 deviation (grey notes without italics, no italic face in stock fonts) accepted by the owner
  - D-13 (Esc closes prompter and background sheet together) accepted by the owner
  - Starter background text approved as drafted, Stories/Starter.lua unchanged
requirements-completed: [PLAY-03, PLAY-04, PLAY-05, PLAY-06, PLAY-07, PROMPT-01, PROMPT-02, PROMPT-03, PROMPT-04, PROMPT-05]
duration: n/a (includes owner session)
completed: 2026-11-20
---

# Phase 2 Plan 09: Campfire UAT Summary

The owner told the starter story in the real WoW: Forever client with the full Phase 2 prompter using a dev build with dev-only test stories, and all 11 UAT steps passed after one bug found in-session (inline Edit) was fixed.

## Tasks
1. Dev test stories `d:long` / `d:nobg`, `/lmtyas load`, TOC dev-block entry, build test asserting absence from release zip, UAT checklist - 9c3b93c
2. Campfire session (checkpoint:human-verify): owner response "approved"; results recorded in 02-HUMAN-UAT.md

## Results
- All 11 steps passed; RESEARCH assumptions A1, A3, A4, A7, A8, A9, A12 confirmed in-game.
- Owner decisions: D-07 Accept, D-13 Accept, starter background text approved without corrections.
- Session used dev zip lmtyas-818d6b0-dirty-dev.zip with a full client restart.

## Issues found during UAT
- **Step 7, inline Edit did nothing.** ScrollBox `FullUpdate()` recalculates extents but does not re-run the element initializer on already-shown frames (see the comment in Blizzard ScrollBox.lua), so `BeginEdit` never placed or showed the EditBox and `SetFocus` hit a hidden box. Fixed in 818d6b0 (`fix(02-04)`): `UI:BeginEdit`/`EndEdit` call `self.list:ReinitializeFrames()` after `FullUpdate`; `tests/edit_spec.lua` asserts both and was verified failing against the old code. Owner retested, step 7 passes.
- **Lesson:** the offline stub's `FullUpdate`/`ReinitializeFrames` do not model real ScrollBox reinitialization semantics and the stub does not render rows, so tests missed this. In-game UAT remains the only check for row-frame lifecycle behaviour; consider making the stub's `FullUpdate` not re-run initializers to match the client.

## Deviations from Plan
- Step 7 bug fix (Rule 1) applied to 02-04 code during the checkpoint, commit 818d6b0. No other deviations.

## Known Stubs
None.

## Self-Check: PASSED
