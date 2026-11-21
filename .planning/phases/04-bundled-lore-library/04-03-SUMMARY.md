---
phase: 04-bundled-lore-library
plan: 03
subsystem: library-ui
tags: [lua, catalog, search, filters, detail-panel, wow-addon]

requires:
  - phase: 04-bundled-lore-library
    provides: Voice.Context/SetTellAs/FormatSuits, Story metadata, PathRange (plan 04-01)
provides:
  - Pure Catalog module (entries, search, filters, suits, grouping, pick, length text)
  - Library filter bar, Group by, For-you group, Pick for me, Tell as dropdown
  - Short rows and a story detail panel with action buttons
affects: [04-bundled-lore-library plans 04-04, 04-05, bundled stories]

tech-stack:
  added: []
  patterns:
    - "Catalog is pure: UI_Library only renders Catalog.Filter/Group output"
    - "Filter state lives in L.state (module table, never persisted)"

key-files:
  created: [Catalog.lua, tests/catalog_spec.lua]
  modified: [UI_Library.lua, Entry.lua, lmtyas.toc, tests/library_spec.lua]

key-decisions:
  - "Suits rule: explicit non-empty suits must contain the teller's race or faction; no suits suits everyone"
  - "Empty groups are hidden while a filter is active; the Phase 3 source layout is unchanged otherwise"
  - "Detail Sources count has its own FontString (detailSources) rather than sharing the suits line"
  - "SearchBox uses HookScript so the template keeps its clear button and hint handling"

requirements-completed: [LIB-02, LIB-03, CONT-02]

duration: 40min
completed: 2026-11-21
---

# Phase 4 Plan 03: Find a Story Fast Summary

**The Library now searches by title and tag, filters by zone, tone and faction, groups four ways with a "For you (<Race>)" group, picks a random story, sets Tell as, and shows each story's metadata in a detail panel.**

## Accomplishments
- Catalog.lua (new, pure): Entry/Entries, plain-find search capped at 60 bytes, Filter (zone/tone/faction/mine, UNSPECIFIED value), Suits/ExplicitMatch, Group (source/zone/tone/faction plus For-you, every entry exactly once), Pick (no immediate repeat, skips broken), Zones, Minutes (13 s per line), LengthText.
- UI_Library.lua: search box, Zone/Tone/Faction/Group by/Tell as dropdowns (WowStyle1DropdownTemplate), Clear, "Only stories for my race/faction" checkbox, Pick for me with ScrollToElementDataIndex, L:SetTellAs with the deferred message, window 560x560 (min 480x420).
- Rows are short (title, length, first zone, branch/progress); the detail panel shows zones, faction, tone/tags, length with ~minutes, author, Suits, Sources count and summary. Bundled stories never get Edit text or Delete.
- Specs: catalog_spec (88 assertions) and extended library_spec; luatest default and --release 24 specs, 0 failures; check_static and luacheck clean.

## Task Commits
1. Task 1: Pure Catalog - 0a214c1
2. Task 2: Filter bar, Group by, For you, Pick for me, Tell as - 920bfeb
3. Task 3: Short rows and detail panel - 7110ae0

## Deviations from Plan

**1. [Rule 3 - Blocking] Updated four geometry assertions in library_spec**
- The plan grows the window to 560x560 (min 480x420), so the existing min-size/default-size assertions (360/300/440, and a restore test using w=380 below the new minimum) were updated to the new values. All other Phase 3 assertions are unchanged.
- **Commit:** 920bfeb

**2. [Rule 3 - Blocking] Test uses rawset(math, "random", ...)** to stub the RNG without luacheck's read-only-field warning.

**3. Extra FontString** `L.detailSources` added for the Sources line (plan allowed either placement).

## Issues Encountered
- Worktree lacks `.venv` and `tools/bin`; verification used the main checkout's interpreter and luacheck binary.
- A range whose two ends round to the same minute reads "3-5 lines (~1-1 min)"; this follows the plan's fixed `lengthRangeFmt`. Cosmetic; real bundled stories are 15-40 lines so ends differ.

## Known Stubs
None. The Library window layout (anchors) is only exercised against the stub; in-game visual verification is for the owner (plain Blizzard look, Phase 4.1 restyles).

## Self-Check: PASSED
