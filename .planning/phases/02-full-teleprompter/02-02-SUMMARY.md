---
phase: 02-full-teleprompter
plan: 02
subsystem: navigation
tags: [lua, keybinds, navigation, wow-forever]
requires: [02-01]
provides:
  - Player.Prev / Skip / JumpTo / IsMidStory and navGen in State()
  - LMTYAS_Prev / LMTYAS_Skip / LMTYAS_Restart globals and LMTYAS_RESTART confirm popup
  - Bindings.xml with category="BINDING_HEADER_LMTYAS" on every binding, plus PREV/SKIP/RESTART bindings
  - UI prev/skip buttons and click-a-row-to-jump
affects: [02-03, 02-09]
tech-stack:
  added: []
  patterns: [navigation never sends, hidden-window chat reporting, StaticPopup restart confirm]
key-files:
  created: [tests/nav_spec.lua]
  modified: [Player.lua, Entry.lua, UI.lua, Bindings.xml, .luacheckrc, tests/wowstub.lua]
key-decisions:
  - "Navigation functions never call Sender; nav_spec asserts WowStub.calls is unchanged on every path"
  - "Restart confirms only mid-story (past first sendable, not finished), from both button and keybind"
requirements-completed: [PLAY-03]
duration: ~20 min
completed: 2026-11-20
---

# Phase 2 Plan 02: Back, skip, jump and restart Summary

The teller can step back, skip, click any row to make it current and restart from buttons or keybinds. All navigation lands only on sendable rows, sends nothing, and bumps a navGen counter. Mid-story restart asks "Restart from line 1?". All bindings sit under their own Key Bindings section.

## Commits
- 0e0a767: Player nav API, Entry globals and popup, Bindings.xml category, stub and luacheck updates, nav_spec
- 616f166: UI prev/skip buttons, row OnClick jump, status copy, ShowNavRefusal

## Deviations from Plan
- Startup worktree check found the branch base differed from the expected commit, so the worktree was reset to 2cb166c as the check prescribes (no work lost).
- The two tasks' tests share one spec file; UI cases were added in Task 2 (RED/GREEN collapsed into one commit per task).

## Known Stubs
None.

## Verification
luatest default and --release 0 failures (7 specs), check_static clean, luacheck 0 warnings, test_build OK. In-game keybind section check is deferred to plan 02-09.

## Self-Check: PASSED
