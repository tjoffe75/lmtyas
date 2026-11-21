---
phase: 04-bundled-lore-library
plan: 05
subsystem: library-ui
tags: [lua, import, metadata, duplicate, background-sheet, wow-addon]

requires:
  - phase: 04-bundled-lore-library
    provides: Own.Save meta arg, Own.Duplicate, Voice.ParseSuits/FormatSuits (04-04); Library detail panel (04-03)
provides:
  - Import window metadata fields (zone, tone, faction, suits, tags) saved with own stories and refilled on Edit text
  - Sheet.ShowFor / Sheet.HideViewer library background viewer (LMTYASLibrarySheetFrame)
  - Duplicate and Background buttons in the Library detail panel
affects: [04-06, 04.1 restyle]

key-files:
  modified: [UI_Import.lua, UI_Sheet.lua, UI_Library.lua, Entry.lua, tests/import_ui_spec.lua, tests/library_spec.lua]

key-decisions:
  - "The library viewer is a separate frame with its own viewerId; it never reads or writes Sheet.renderedId"
  - "Viewer follows the Library selection (re-render) and hides with the Library or on a broken/empty selection"
  - "Import:Open() without an id clears the metadata fields (per plan); Commit clears them after a successful save"

requirements-completed: [LIB-04, LIB-02, CONT-02]

duration: 30min
completed: 2026-11-21
---

# Phase 4 Plan 05: Make It Mine and Read Up First Summary

**Own stories now carry zone/tone/faction/suits/tags from the import window, and the Library can duplicate a bundled tale into an editable own copy and show any story's background and sources without touching the telling.**

## Accomplishments
- Import window: two new rows under the title (Zone, Tone and Faction dropdowns; Suits and Tags boxes), `CollectMeta`/`FillMeta`, meta carried through Save, Commit and the title-clash popup data. Unknown suit names are ignored and listed (sanitized) in the status line. Window default 760x540, min height 400.
- `Sheet.ShowFor(storyId, anchor)`: lazily created read-only selectable viewer docked right of the Library, toggle on same id, re-render on another id, title sanitized, "|" escaped via `Sheet.Format`.
- Library: Duplicate (bundled and not broken only) calls `Own.Duplicate(id, Voice.Context())`, selects the copy and opens the import window; failure prints a sanitized `duplicateFailed`. Background works for any registered, non-broken story; never calls `Player:Load`.
- luatest default and --release: 26 specs, 0 failures; check_static and luacheck clean.

## Task Commits
1. Task 1: Metadata fields in the import window - dd5c124
2. Task 2: Duplicate and Background buttons - 0c13fd8

## Deviations from Plan
- Tests were written alongside the implementation rather than as a separate failing RED commit.
- The Phase 3 import spec's min-height assertion was updated 320 -> 400 because the two metadata rows raise the minimum window height (Rule 3).
- New sheet viewer assertions live in library_spec (where the buttons are exercised) rather than sheet_spec.
- Copy key `anyFaction` ("Any faction") from 04-03 reused for the import Faction dropdown.

## Known Stubs
None. Layout anchors are only exercised against the stub; in-game visual check is for the owner.

## Self-Check: PASSED
