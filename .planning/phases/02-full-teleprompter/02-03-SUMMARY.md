---
phase: 02-full-teleprompter
plan: 03
subsystem: ui
tags: [lua, wow-addon, background-sheet, editbox]
requires:
  - phase: 02-01
    provides: ns.UI frame/header anchors, CURSOR_CHANGED, Story.Validate
provides:
  - Validated optional story.background sections (Story.BG_MAX_SECTIONS/BG_MAX_BYTES)
  - ns.Sheet docked read-only background panel with a Background header button
  - Starter story background sheet (draft)
affects: [02-09 UAT, 02-08 resume]
tech-stack:
  added: []
  patterns: [read-only EditBox via OnTextChanged revert, docked child panel with side flip]
key-files:
  created: [UI_Sheet.lua, tests/sheet_spec.lua]
  modified: [Story.lua, Stories/Starter.lua, lmtyas.toc]
key-decisions:
  - "Esc closes prompter and sheet together (sheet is a child of the prompter); no keyboard handler added"
requirements-completed: [PROMPT-04]
duration: 25min
completed: 2026-11-20
---

# Phase 2 Plan 03: Background Sheet Summary

**Docked, read-only, selectable background sheet toggled by a Background button in the prompter header, backed by validated `story.background` sections and an original starter sheet.**

## Tasks
1. Background validation and starter sheet - e563a3c
2. UI_Sheet.lua panel, button, TOC entry - 9452d49

## Accomplishments
- `Story.Validate` rejects malformed background (non-table, empty, >20 sections, bad heading/text, `|`, control bytes except newline, >20000 bytes); schema stays 1.
- Starter "Embers and Roads" has Names, Places, Facts, If asked..., Sources (ASCII, under 2000 bytes). **Awaiting owner approval in 02-09.**
- `ns.Sheet`: Format (escapes `|`), Render on CURSOR_CHANGED story switch, Toggle, Dock with right-edge flip, read-only EditBox that reverts user edits.
- Full suite green: luatest default and --release (7 specs, 0 failures), check_static, luacheck (0 warnings), test_build.

## Decisions
- D-13 Esc: sheet is a child of ns.UI.frame, so the existing UISpecialFrames Esc hides prompter and sheet together; no key handler (SetPropagateKeyboardInput is combat-restricted). Add to the 02-09 UAT list: verify Esc, docking/flip, scrolling and Ctrl+C selection in-game.

## Deviations from Plan
- **[Rule 3 - Tooling]** Worktree was based on b1f7cb8; reset to the specified base 2cb166c per the branch check before starting.
- **[Rule 1 - Lint]** Dock/IsShown/Toggle are defined with dot syntax (callers may still use colon) to satisfy luacheck's unused-self warning.
- No edits to UI.lua, wowstub.lua or .luacheckrc were needed; the title right anchor is re-pointed from UI_Sheet.lua via `ns.UI.titleText:SetPoint("RIGHT", button, ...)` (replaces the counter anchor).

## Known Stubs
None.

## Threat Flags
None. T-02-09..T-02-11 mitigated (validator, caps, read-only revert); UI_Sheet.lua contains no chat/timer references.

## Self-Check: PASSED
