---
phase: 03-own-stories-import-library-branching
plan: 03
subsystem: ui
tags: [lua, prompter, branching, choice-ui]
requires: ["03-01"]
provides:
  - "Choice row and numbered clickable option rows in the prompter list"
  - "Pending-choice send state: 'Pick an option', counter '+', status, scroll to options"
affects: [03-06]
key-files:
  created: [tests/choice_ui_spec.lua]
  modified: [UI.lua, Entry.lua]
key-decisions:
  - "Option rows are tail DataProvider elements ({index, option, label}); list rebuilt on pick/unpick"
  - "Picked status is derived from the newest picked choice row because the CURSOR_CHANGED event fires before Player:Choose fills result.option"
requirements-completed: [BRANCH-02, BRANCH-03]
completed: 2026-11-20
---

# Phase 3 Plan 03: Choice UI Summary

At a choice the prompter shows the prompt as a gray CHOICE row with numbered option rows below it; clicking an option picks it (navigation only, nothing sent), clicking the resolved choice row reopens it, and Send reads "Pick an option" while the counter shows "+".

## Tasks

| Task | Commit | Result |
|------|--------|--------|
| 1 + 2. Choice/option rows, pending send state, status, scroll | 0eadee6 | UI.lua rendering, rebuild on pick/unpick, tests/choice_ui_spec.lua (35 assertions) |

Both tasks were implemented and committed together because they share one spec file and the same Refresh code.

## Verification

- luatest default and --release: 16 specs, 0 failures; luacheck 0 warnings; check_static clean
- No C_Timer/OnUpdate/SendChatMessage in UI.lua

## Deviations from Plan

**1. [Rule 3 - Blocking] Entry.lua edited (not in plan file list)**
- Issue: with the window shown, `LMTYAS_SendNext` did not surface the `choice_pending` refusal (only the hidden path printed it), so a keybind press gave no feedback.
- Fix: three-line change in Entry.lua routing the refusal to `UI:ShowNavRefusal`. 03-02 does not touch Entry.lua.
- Commit: 0eadee6

**2. [Rule 1 - Bug] Picked status source**
- The event fires before `result.option`/`label` are set by `Player:Choose`, so the status is built from the newest picked choice row instead.

No wowstub changes were needed.

## Known Stubs

None.

## Threat Flags

None. T-03-14..16 mitigated: labels/prompts pass Story.Sanitize before SetText, option click calls LMTYAS_Choose only (spec asserts WowStub.calls unchanged), list rebuilt on pick/unpick.

## Self-Check: PASSED

Commit 0eadee6, UI.lua, Entry.lua and tests/choice_ui_spec.lua exist.
