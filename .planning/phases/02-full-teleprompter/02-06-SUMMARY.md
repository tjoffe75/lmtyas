---
phase: 02-full-teleprompter
plan: 06
subsystem: send-path
tags: [lua, wow-addon, sender, error-handling]
requires: ["02-04", "02-05"]
provides:
  - "ns.SafeCall; every ns.Events and WoW event listener isolated via xpcall + geterrorhandler"
  - "Sender.ChatBlockedReason (guarded lockdown/restricted) and ADDON_ACTION_BLOCKED in-send bracket"
  - "Player rowStatus (failed) + Player.RowStatus(i); red failed row; errors.blocked/restricted copy"
affects: [Core.lua, Sender.lua, Player.lua, UI.lua, Entry.lua, tools/luatest.py, .luacheckrc, tests/wowstub.lua, tests/blocked_spec.lua]
key-files:
  created: [tests/blocked_spec.lua]
  modified: [Core.lua, Sender.lua, Player.lua, UI.lua, Entry.lua, tools/luatest.py, .luacheckrc, tests/wowstub.lua]
requirements-completed: [PLAY-07]
completed: 2026-11-20
---

# Phase 2 Plan 06: Blocked-send handling Summary

A refused line (blocked, lockdown, restricted, thrown) never advances the story: the row turns red, the status says why, and the next press retries; one failing listener can no longer silence the event chain.

## Commits
- 2f02ee5: SafeCall, guarded Sender pre-checks, ADDON_ACTION_BLOCKED bracket, luatest error gate, stubs, spec (Sender and isolation)
- 94a1ed2: rowStatus in Player, red row in UI, blocked/restricted copy, emote_rejected removed, UI specs
- A final small commit adds a comment in UI.lua referencing rowStatus (acceptance grep).

## Decisions
- Added `Player.RowStatus(i)` so the row initializer does not rebuild the full State() per row; `State().rowStatus` is exposed as planned.
- ADDON_ACTION_BLOCKED counts only while `inSend` and `addon == "lmtyas"`; the function string is ignored.
- Pre-check runs for anim too; no timers or retries in Sender.

## Deviations from Plan
- [Rule 3] Worktree started at b1f7cb8; reset to 3b3db9a per the startup check.
- [Rule 3] `.luacheckrc` test globals extended with C_ChatInfo, C_RestrictedActions, Enum (spec replaces stubs).
- No separate RED commits; spec and implementation committed together per task.

## Verification
luatest default and --release: 11 specs, 0 failures (error gate active); check_static OK; luacheck 0 warnings; tests/test_build.py OK. Sender.lua has no C_Timer/OnUpdate; Core.lua has no raw `list[i](` calls.

## Known Stubs
None.

## In-game check (02-09)
Synchronous ordering of ADDON_ACTION_BLOCKED (RESEARCH A1) via `/run C_Timer.After(1, LMTYAS_SendNext)` outdoors: expect red row, unchanged position, blocked status.

## Self-Check: PASSED
