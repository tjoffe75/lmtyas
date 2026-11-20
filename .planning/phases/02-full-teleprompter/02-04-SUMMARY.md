---
phase: 02-full-teleprompter
plan: 04
subsystem: player-ui
tags: [lua, wow-addon, edit, overrides, editbox]
requires: [02-02]
provides:
  - "Player:SetOverride/ClearOverride/GetOverride and State().overrides"
  - "Inline Edit button, shared UI.editBox and live byte counter"
affects: [Player.lua, UI.lua, Entry.lua, tests/edit_spec.lua]
tech-stack:
  added: []
  patterns: ["in-memory session override map, never persisted"]
key-files:
  created: [tests/edit_spec.lua]
  modified: [Player.lua, UI.lua, Entry.lua]
key-decisions:
  - "Overrides live in a Player-local map; cleared on send, Restart, Load; never written to ns.Library or SavedVariables"
  - "A newline inserted by the multi-line EditBox on Enter is stripped and treated as commit (guards the unverified Enter behaviour of multi-line boxes)"
requirements-completed: [PLAY-04]
duration: ~20 min
completed: 2026-11-20
---

# Phase 2 Plan 04: Inline line edit Summary

The teller can click Edit on the current say/emote row, reword it inline with a live byte counter, press Enter to keep it, and the next Send says the new words; the saved story is untouched.

## Tasks

1. Session overrides (commit 1ba944c): `Player:SetOverride` (reasons no_story / not_editable / empty / too_long, equal-to-original clears), `ClearOverride`, `GetOverride`, `State().overrides`; `Next` sends `overrides[index] or row.text` and clears it on success; `Load`/`Restart` clear all; copy keys added to Entry.lua. Spec covers send, survival across Prev/Skip/Jump, emote kind, refusals, EDIT_CHANGED counts, library unchanged.
2. Inline edit UI (second commit, see git log): `row.EditButton`, shared `UI.editBox`/`UI.editCounter`, `UI:BeginEdit/EndEdit`, `UI.EDIT_EXTENT = 96`, "(edited)" tag, counter colours (white / orange from 200 / red above 255), too-long status keeps the edit open, Esc and empty cancel, any CURSOR_CHANGED ends an open edit first.

## Deviations from Plan

- [Rule 2 - Robustness] Added newline-as-commit handling in `OnTextChanged` because a multi-line EditBox may insert a newline instead of firing OnEnterPressed; Sanitize would strip it anyway. Needs in-game confirmation (02-09).
- Test-only: no stub changes were needed. `SetShown` is not in the stub, so UI uses explicit Show/Hide.
- Worktree was behind the expected base; reset to 23e52a3 per the startup check.

## Verification

luatest (dev and --release) 0 failures, check_static OK, luacheck 0 warnings, tests/test_build.py OK. No SendNext calls from edit paths (`LMTYAS_SendNext` count in UI.lua unchanged at 1); spec asserts zero chat calls across the edit flow.

## Known Stubs

None.

## In-game checks (02-09)

Esc in a focused EditBox cancels without closing the prompter; SetMaxBytes with multi-byte text; Enter behaviour of the multi-line box.

## Self-Check: PASSED
