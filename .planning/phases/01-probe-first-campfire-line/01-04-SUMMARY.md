---
phase: 01-probe-first-campfire-line
plan: 04
subsystem: story-engine
tags: [lua, wow-addon, story-schema, sender, player]

requires:
  - phase: 01-02
    provides: ns.Events hub, DB_READY, offline test toolchain
provides:
  - Story schema 1 with validator, sanitizer and display helpers (Story.lua)
  - Owner-approved bundled starter story b:starter "Embers and Roads" (Stories/Starter.lua)
  - Sender.Send (one C_ChatInfo call per line) and Player cursor (Next/Restart/Load/State)
affects: [01-05]

tech-stack:
  added: []
  patterns: ["synchronous send inside caller's hardware-event stack, no timers/queues", "cursor advances only on result.ok"]

key-files:
  created: [Story.lua, Stories/Starter.lua, Sender.lua, Player.lua, tests/story_spec.lua, tests/sender_player_spec.lua]
  modified: [lmtyas.toc]

key-decisions:
  - "Starter story approved by owner as-is, rev stays 1"
  - "Player methods are dot-defined (Load takes (_, storyId)) so colon calls still work and luacheck stays clean"

requirements-completed: [VOICE-01, PLAY-02, PLAY-08, PLAY-01]

duration: 40min
completed: 2026-11-20
---

# Phase 1 Plan 04: Story engine and starter story Summary

**Schema-1 story model with validator, an owner-approved 12-line original starter story, and a Sender/Player pair that sends at most one chat action per press and never advances on failure.**

## Task Commits
1. Task 1 RED: a5906db; GREEN: cbb9151
2. Task 2 RED: eec9ec0; GREEN: f8dd1d7
3. Task 3: owner approved "Embers and Roads" as-is (no edits, rev 1), so no content commit was needed.

## Verification
luatest default and `--release`: 5 specs, 0 failures. check_static OK, luacheck 0 warnings. Comment-stripped grep for C_Timer/OnUpdate/coroutine/NewTicker/DoEmote in Sender/Player/Story returns 0. The spec walks the full story with the timer-forbidden stub.

## Known issue for Plan 05 (do not fix here)
The 01-03 probe report found that `C_ChatInfo.PerformEmote` returns false even on success. `Sender.lua`'s `ret ~= true` check therefore wrongly yields `emote_rejected` for working anim lines. Plan 05 Task 1 owns the fix, together with `ANIM_TARGET_ARG`. The current spec asserts the old behavior (`emoteReturn = false` gives `emote_rejected`) and must be updated with it.

## Deviations from Plan
**1. [Rule 3 - Blocking] Dot-defined Player methods.** Avoids luacheck unused-`self` warnings; colon calls still work. Commit f8dd1d7.
**2. [Rule 3 - Blocking] luacheck ignore 122 block** around the deliberate `C_ChatInfo.SendChatMessage` stub override in the sender spec. Commit f8dd1d7.

`.planning/config.json` left uncommitted as instructed. STATE.md and ROADMAP.md untouched (orchestrator-owned).

## Known Stubs
None.

## Self-Check: PASSED
