---
phase: 02-full-teleprompter
plan: 05
subsystem: ui
tags: [wow-addon, lua, window, minimap, savedvariables]
requires: ["02-01", "02-02", "02-03"]
provides:
  - ns.Window (resize grip, Save/Restore, shown-state persistence)
  - ns.MinimapButton (native draggable minimap button, /lmtyas minimap)
  - ns.DB.ui and ns.DB.minimap
affects: [UI_Window.lua, Minimap.lua, DB.lua, lmtyas.toc, tools/check_static.py, .luacheckrc, tests/wowstub.lua, tests/window_spec.lua]
key-files:
  created: [UI_Window.lua, Minimap.lua, tests/window_spec.lua]
  modified: [DB.lua, lmtyas.toc, tools/check_static.py, .luacheckrc, tests/wowstub.lua]
requirements-completed: [PROMPT-05]
completed: 2026-11-20
---

# Phase 2 Plan 05: Window geometry and minimap button Summary

The prompter resizes from a bottom-right grip (min 360x240), restores position, size and open state after /reload with validated SavedVariables, and a native minimap button toggles it.

## Commits
- 943828b: resizable window, geometry and shown-state persistence, DB.ui/DB.minimap, stub additions
- 557e8f5: minimap button, check_static allowlist, TOC entries, window_spec

## Decisions
- UI.lua and Entry.lua were not touched; UI_Window.lua replaces the frame's OnDragStop from outside and hooks OnShow/OnHide with HookScript.
- Both new TOC files (UI_Window.lua, Minimap.lua) are added after UI_Sheet.lua and before Entry.lua. A client restart is needed in-game to pick up new TOC files.
- ns.DB.ui / ns.DB.minimap are attached to LMTYAS_DB only when schema <= 1; newer schemas get session-only tables.

## Deviations from Plan

**1. [Rule 3 - Blocking] Worktree base reset.** The worktree started at b1f7cb8; reset to 23e52a3 per the branch check so prior waves were present.

**2. [Rule 3 - Tooling] `.luacheckrc` gained `self = false`.** Method-style definitions (`function Window:Save()`) that do not use `self` triggered unused-argument warnings; the interface requires colon-style methods.

**3. TOC edit made in the Task 2 commit** (both files added together) rather than split across tasks.

## Verification
- luatest default and --release: 9 specs, 0 failures; check_static 0; luacheck 0 warnings; test_build OK.
- Negative check: appending an `OnUpdate` token to Sender.lua made check_static fail ("forbidden token OnUpdate"); reverted.
- git diff confirms UI.lua, Entry.lua, Player.lua unchanged by this plan.

## Known Stubs
None.

## Notes for in-game check (02-09)
Grip feel and reflow, restore after /reload and relog, minimap button with the OneForAll collector; GetMinimapShape is not used (round placement only).

## Self-Check: PASSED
