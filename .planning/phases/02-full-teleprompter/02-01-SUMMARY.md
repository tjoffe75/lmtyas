---
phase: 02-full-teleprompter
plan: 01
subsystem: teleprompter-core
tags: [lua, scrollbox, playlist, wow-forever]
requires: []
provides:
  - Story.Split / BuildPlaylist / ByteFlag / IsSendable / BYTE_WARN
  - Player playlist cursor (State, RowPhase, NextSendable, PrevSendable)
  - UI ScrollBox list prompter (Refresh, Relayout, layout constants)
  - tests/wowstub ScrollBox/DataProvider stubs (InitRows, Extent)
affects: [02-02, 02-03, 02-04, 02-05, 02-06, 02-07, 02-08, 02-09]
tech-stack:
  added: []
  patterns: [playlist rows over linear lines, ScrollBox + DataProvider, phase-based row styling]
key-files:
  created: []
  modified: [Story.lua, Sender.lua, Player.lua, Entry.lua, UI.lua, .luacheckrc, tests/wowstub.lua, tests/story_spec.lua, tests/sender_player_spec.lua, tests/ui_spec.lua]
key-decisions:
  - "Notes are playlist rows that the cursor passes over; one press sends the next sendable row"
  - "Row frames carry a lowercase init flag (row.lmtyasInit) so the test stub's unknown-key behaviour matches WoW (nil)"
requirements-completed: [PROMPT-01, PROMPT-02, PROMPT-03, PLAY-06]
duration: ~35 min
completed: 2026-11-20
---

# Phase 2 Plan 01: Playlist and scrolling list prompter Summary

The prompter is now a scrolling ScrollBox list over a playlist model: notes never cost a press, over-255-byte lines become split rows with one press each, and the current row auto-scrolls to one third from the top.

## Tasks

| Task | Commits |
|------|---------|
| 1 Playlist + note-passing cursor | RED 9b05d12, GREEN 3b3ec60 |
| 2 List prompter UI | RED 6097022, GREEN cdbadfd |

## Deviations from locked decisions

- **D-07 notes are grey without italics.** The stock client fonts ship no italic face (RESEARCH A9), so note rows use GRAY_FONT_COLOR plus the NOTE badge in the plain row font. No custom font or fake slant was added. Owner acceptance is requested in 02-09 UAT step 4. A comment in UI.lua marks the branch.

## Deviations from Plan (auto-fixed)

**1. [Rule 3 - Blocking] Test stub unknown-key behaviour.** The frame stub's `__index` returned a no-op function for every unknown key, so `row.Badge` / `_w` / `_reinit` looked truthy. Fixed by returning nil for lowercase/underscore keys, `rawget` in the new stub methods, and a `row.lmtyasInit` flag in UI.lua. Part of commit cdbadfd.

**2. [Rule 1 - Bug] Spec shadowing.** Renamed a local `f` in ui_spec (luacheck shadow warning).

**3. Worktree base.** The merge-base differed from the expected base, so the sanctioned `git reset --hard 858e3c3` ran at startup.

## Known Stubs

None. `ScrollToElementDataIndex` is called with the plan's argument list (index, 0.33, 0, NoScrollInterpolation); its real-client signature is verified in 02-09 UAT.

## Verification

luatest default and --release: 0 failures; check_static exit 0; luacheck 0 warnings / 0 errors. In-game rendering is verified in 02-09.

## Self-Check: PASSED

Commits 9b05d12, 3b3ec60, 6097022, cdbadfd exist; STATE.md and ROADMAP.md untouched.
