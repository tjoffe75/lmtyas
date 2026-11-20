---
phase: 02-full-teleprompter
plan: 08
subsystem: player
tags: [resume, savedvariables, fingerprint]
requires: [02-07]
provides:
  - Story.Fingerprint, LMTYAS_CharDB (ns.DB.charDb), Player:Resume, RESUME_NOTICE
affects: [02-09]
key-files:
  created: [tests/resume_spec.lua]
  modified: [Story.lua, DB.lua, Player.lua, Entry.lua, UI.lua, lmtyas.toc, tools/check_static.py, .luacheckrc]
decisions:
  - Resume record stores the playlist index plus kind/text/token of that row; remap compares against rows of the new playlist, fingerprint is over LinearLines
  - Resume writes a normalised record straight away (including notice "none")
requirements-completed: [PLAY-05]
duration: ~20min
completed: 2026-11-20
---

# Phase 2 Plan 08: Per-character resume Summary

The story position is saved per character in LMTYAS_CharDB on every cursor move (including echo rollback) and restored on load, with a content fingerprint to remap or reset when the story text changed.

## Tasks
1. Fingerprint, CharDB init, Player:Resume, saveResume at every `index` change, RESUME_NOTICE chat print, resume_spec - 0c6d8e7
2. TOC `SavedVariablesPerCharacter`, static check, UI resume status copy - b4e5463

## Notes
- The TOC change needs a full client restart, not /reload (Pitfall 11).
- Intermediate commit 0c6d8e7 has resume_spec UI-status asserts that only pass after b4e5463; the final state is green.
- Verification: luatest (dev and --release) 0 failures, check_static, luacheck 0 warnings, tests/test_build.py OK, release zip TOC contains the new directive.

## Deviations from Plan
- The worktree started on an older base; reset to the required base 652b567 per the startup check.
- No other deviations.

## Known Stubs
None.

## Self-Check: PASSED
