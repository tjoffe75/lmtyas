---
phase: 02-full-teleprompter
plan: 07
subsystem: send-path
tags: [lua, wow-addon, echo, rollback]
requires: ["02-06"]
provides:
  - "Player pending FIFO with ConfirmEcho / EchoTimeout / PendingCount, SEND_PENDING and SEND_UNCONFIRMED events"
  - "Echo.lua: ECHO_TIMEOUT = 1.5 timer per pending send and own-echo listener (GUID + issecretvalue guard)"
  - "Red (no_echo rollback) and orange (unconfirmed) rows, warning status colour, late-echo copy"
affects: [Player.lua, Echo.lua, UI.lua, Entry.lua, lmtyas.toc, tools/check_static.py, tests/wowstub.lua, tests/echo_spec.lua, tests/sender_player_spec.lua]
key-files:
  created: [Echo.lua, tests/echo_spec.lua]
  modified: [Player.lua, UI.lua, Entry.lua, lmtyas.toc, tools/check_static.py, tests/wowstub.lua, tests/sender_player_spec.lua]
requirements-completed: [PLAY-07]
completed: 2026-11-20
---

# Phase 2 Plan 07: Echo-timeout backstop Summary

A say/emote line the client silently drops is now caught: with no own chat echo within 1.5 s the prompter steps back to that line, marks it red and says so; if the teller already moved on, the line is marked orange as unconfirmed. Nothing is ever re-sent automatically.

## Commits
- 5624d3c: pending bookkeeping in Player (confirm, rollback, unconfirmed, late rules), stub additions, echo_spec part 1
- Task 2 commit: Echo.lua, UI/Entry copy and colours, TOC, check_static allowlist, echo_spec end-to-end part

## Decisions
- ECHO_TIMEOUT = 1.5 s (probe max echo 0.56 s).
- Matching is exact then whitespace/case-normalised, waiting entries first, oldest first; no FIFO fallback, so a hand-typed /say never masks a dropped line (D-17).
- Rollback only when the cursor is exactly one step past the line and navGen is unchanged; otherwise unconfirmed. An edit override is restored on rollback.
- A late echo that cannot advance fires CURSOR_CHANGED with cause "lateclear" (refresh only, no status copy) so the row colour updates.
- Pending list capped at 20, cleared on Load/Restart. Pending record is built after the Sender reports ok (observably identical to build-before).
- check_static: C_Timer allowed only in Echo.lua; Echo.lua (like Minimap.lua) may not use SendChatMessage/PerformEmote.

## Deviations from Plan
- [Rule 3] Worktree started at b1f7cb8; reset to 08d31a8 per the startup check.
- Echo spec written in two parts across the two task commits (Player-level then end-to-end); no separate RED commits.
- `.luacheckrc` needed no changes.
- Verified via `python tests/test_build.py` (unittest style) as instructed.

## Verification
luatest default and --release: 12 specs, 0 failures; check_static OK; luacheck 0 warnings; test_build OK. Player.lua has no C_Timer; Echo.lua has no SendChatMessage/PerformEmote.

## Known Stubs
None.

## In-game check (02-09)
Confirm real echo timing never triggers false rollbacks on a normal connection, and behaviour of a hand-typed /say while a line is pending.

## Self-Check: PASSED
