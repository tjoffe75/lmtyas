---
phase: 01-probe-first-campfire-line
plan: 01
subsystem: infra
tags: [lua, wow-addon, lupa, luacheck, toc, zip-build]

requires: []
provides:
  - Loadable addon shell (lmtyas.toc Interface 16001, Core/DB/UI/Entry, Bindings.xml)
  - ns.Events hub, ns.RegisterEvent, ns.SlashHandlers, ADDON_LOADED_PRE hook
  - Offline toolchain (lupa stub runner, static checks, luacheck)
  - Release and dev zip builder
affects: [01-02, 01-03, 01-04, 01-05]

tech-stack:
  added: [lupa (dev, .venv), luacheck 1.2.0 (dev, tools/bin)]
  patterns: ["local addonName, ns = ... in every file", "SavedVariables read only at ADDON_LOADED", "allowlist zip packaging"]

key-files:
  created: [lmtyas.toc, Core.lua, DB.lua, UI.lua, Entry.lua, Bindings.xml, tools/luatest.py, tools/check_static.py, tools/build.py, tests/wowstub.lua, tests/skeleton_spec.lua, tests/test_build.py, .luacheckrc, .pkgmeta, .gitignore]
  modified: []

key-decisions:
  - "Stub frames return no-op for unknown methods but nil for TitleText (a template property)"
  - "tests/wowstub.lua excluded from luacheck since it deliberately defines WoW globals"

requirements-completed: [FND-01, FND-02]

duration: 25min
completed: 2026-11-19
---

# Phase 1 Plan 01: Walking-skeleton shell Summary

**Plain-TOC (Interface 16001) addon shell with /lmtyas, compartment and toggle binding, plus a lupa/luacheck/static-check toolchain and a release/dev zip builder.**

## Accomplishments
- Skeleton spec passes in the lupa stub runner (DB init, untrusted SavedVariables, PRE hook ordering, slash, compartment, nothing sent).
- luacheck 0 warnings / 0 errors; check_static passes; test_build 3/3 OK.
- `python tools/build.py` and `--dev` produce zips with only `lmtyas/` entries.

## Task Commits
1. Task 1 (RED): 9af0e18
2. Task 2 (GREEN): 10b1650
3. Task 3: 25db474

## Deviations from Plan

**1. [Rule 3 - Blocking] lupa loadfile return shape.** `loadfile` returns a single value on success, breaking tuple unpacking; wrapped in a Lua helper returning a table. Part of 10b1650.

**2. [Rule 3 - Blocking] luacheck on stub.** Added `tests/wowstub.lua` to `exclude_files` (it assigns WoW globals by design). Part of 10b1650.

**3. [Rule 1 - Bug] Test fixture zip handle.** test_build kept the zip open on Windows, blocking temp cleanup; fixed by reading into memory. Part of 25db474.

Out of scope: .planning/config.json left uncommitted as instructed. In-game confirmation is deferred to Plan 03 as the plan states.

## Known Stubs
UI.lua shows the intentional "No story loaded" empty state with disabled buttons; Plan 05 wires the starter story.

## Self-Check: PASSED
