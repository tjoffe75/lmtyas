---
phase: 03-own-stories-import-library-branching
plan: 05
subsystem: ui
tags: [import, preview, debounce, scrollbox, popup, lua]
requires:
  - phase: 03-02
    provides: ns.Parse.Run, ns.Own.Save/FindByTitle/UniqueTitle, thin import window
  - phase: 03-04
    provides: ns.Window.Setup, Player Reload on LIBRARY_CHANGED
provides:
  - Live side-by-side import preview (badges, byte flags, per-line errors and warnings)
  - 0.3 s debounced re-parse
  - Resizable import window with persisted geometry (ui.import)
  - Replace / Save as new popup on title clash; edit-replace keeps the teller's place
affects: [03-06]
tech-stack:
  added: []
  patterns: [generation-counter debounce, pure BuildPreview, lazy StaticPopup with "%s" text]
key-files:
  created: []
  modified: [UI_Import.lua, Entry.lua, tests/import_ui_spec.lua]
key-decisions:
  - "Error items from Parse are shown as the row text (red) rather than duplicated as an attached message"
  - "Debounce only calls Import:Refresh; Save and Open refresh immediately"
requirements-completed: [IMP-03, IMP-01, IMP-04]
duration: 40min
completed: 2026-11-20
---

# Phase 3 Plan 05: Import preview, clash popup, edit-replace Summary

**Import window with a live per-line preview (kind badges, byte flags, red/orange problems), 0.3 s debounce, resizable persisted geometry, and a Replace / Save as new popup for title clashes.**

## Accomplishments
- `Import:BuildPreview(result)` is pure and sanitized; story-level (line 0) messages lead, warnings attach to their line.
- `Import:Schedule()` uses a generation counter around `C_Timer.After(0.3)`; the only timer in UI_Import.lua and it never sends.
- `Import:Save()` forces a parse, then shows `LMTYAS_TITLE_CLASH` (Replace/OnAccept, Save as new/OnAlt, Cancel) for a taken own title; `Import:Commit` stores and loads. Bundled titles never clash.
- Editing a story replaces it in place; Player reloads via LIBRARY_CHANGED and keeps the cursor when its line survives, else restarts with the "changed" notice.
- Copy strings added to Entry.lua. import_ui_spec now has ~88 assertions.

## Task Commits
Both tasks touch the same three files and were committed together: `4d92051`.

## Deviations from Plan
- **[Rule 3] Single commit for both tasks** - the tasks share UI_Import.lua; splitting would have left an intermediate non-working state.
- **timersForbidden test replaced**: Echo.lua already schedules a C_Timer after every send, so forbidding all timers cannot be asserted. The spec instead verifies sending works while a debounce timer is pending and that running it sends nothing; static check still limits C_Timer to Echo.lua and UI_Import.lua.
- Edit-replace spec uses Save's forced refresh instead of RunTimers, since RunTimers also fires pending echo timeouts, which move the cursor back (test artefact, not a bug).
- Resume notice after an edit that keeps the line is "updated" (fingerprint changed), not "none"; spec asserts only that it is not "changed".

## Issues Encountered
None outstanding. In-game checks (debounce feel, resizing, 3-button popup layout A9) are deferred to 03-06.

## Next Phase Readiness
Ready for 03-06 (in-game verification).

## Self-Check: PASSED
UI_Import.lua, Entry.lua, tests/import_ui_spec.lua modified; commit 4d92051 exists; luatest default and --release 0 failures; luacheck and check_static clean.
