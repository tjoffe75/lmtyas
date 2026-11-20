---
phase: 03-own-stories-import-library-branching
plan: 04
subsystem: library
tags: [lua, library, positions, savedvariables, ui]
requires: ["03-02", "03-03"]
provides:
  - "Per-story, per-character reading positions (LMTYAS_CharDB.positions) with resume on Tell"
  - "Player.Reload / PositionOf and LIBRARY_CHANGED handling (starter fallback on delete, remap on replace)"
  - "ns.Window.Setup helper for movable, resizable extra windows"
  - "ns.LibraryUI window (/lmtyas library, header Library button): grouped list, Tell, Edit text, Delete"
affects: [03-05, 03-06]
key-files:
  created: [UI_Library.lua, tests/positions_spec.lua, tests/library_spec.lua]
  modified: [Player.lua, DB.lua, UI_Window.lua, UI.lua, Entry.lua, lmtyas.toc, tests/wowstub.lua]
key-decisions:
  - "PositionOf.pos is lines told (stored cursor ordinal minus 1; total once finished) so a story at line 1 shows no progress tag; records carry a done flag"
  - "id-less LIBRARY_CHANGED (login registration) is ignored by Player; DB_READY Resume owns that path so a stale loaded story cannot overwrite the saved resume record"
  - "Popups use text '%s' with the finished sentence as text_arg1 and { id } as data (no format injection from titles)"
requirements-completed: [LIB-01, IMP-04]
completed: 2026-11-20
---

# Phase 3 Plan 04: Story Library Summary

The teller clicks Library (or types /lmtyas library), sees "Your stories" (newest first) and "Bundled" (by title) with line count, branch tag and progress, and presses Tell; switching away and back resumes each story's line and branch picks.

## Tasks

| Task | Commit | Result |
|------|--------|--------|
| 1. Per-story positions | 901c866 | positions map (cap 200, oldest evicted, pruned at DB_READY), Load resume option, Reload, PositionOf, delete/replace handling; positions_spec (59 assertions) |
| 2. Library window | 814742f | Window.Setup, UI_Library.lua, header Library button, TOC entry, Copy strings; library_spec |
| 3. Switch confirm, Edit, Delete | 93b16af | LMTYAS_SWITCH / LMTYAS_DELETE popups, Edit text into the import window, wowstub popupArgs; library_spec now 99 assertions |

## Verification

- luatest default and --release: 21 specs, 0 failures; luacheck 0 warnings; check_static clean; tests/test_build.py OK
- UI_Library.lua contains no send calls, C_Timer or OnUpdate

## Deviations from Plan

**1. [Rule 1 - Bug] Plan contradiction on PositionOf.pos**
- The plan stores `pos` as the cursor ordinal but also expects pos 3 after three sends (the cursor ordinal would be 4). PositionOf returns lines told (ordinal minus 1, or the total when finished), using a new `done` field on the record. The switch confirm still uses Player:State().pos ("line N" where the cursor is).

**2. [Rule 1 - Bug] Event handler signature**
- ns.Events listeners receive their arguments directly (no leading self), so the LIBRARY_CHANGED listener is `function(id)`, not `function(_, id)`.

**3. [Rule 3 - Blocking] Id-less LIBRARY_CHANGED ignored in Player**
- Acting on the login event could load the starter and overwrite the saved resume before DB_READY Resume read it (when a story was still loaded, as in specs re-running DB:Init). Only id-carrying events (Save/Delete) trigger fallback or Reload.

**4. Copy strings added in Task 2** (needed to render the window) rather than Task 3; Entry.lua change committed in 814742f.

## Known Stubs

None.

## Threat Flags

None. T-03-17..23 mitigated: positionRecord validates record shape and storyId == key, MAX_POSITIONS eviction plus DB_READY pruning, Window.Setup reuses the geometry validation, Sanitize on every title/message and pre-formatted popup text, own-id checks in Edit/Delete handlers, UI_Library.lua in NO_SEND_FILES with specs asserting no chat calls.

## Self-Check: PASSED

UI_Library.lua, tests/positions_spec.lua, tests/library_spec.lua exist; commits 901c866, 814742f, 93b16af in the log.
