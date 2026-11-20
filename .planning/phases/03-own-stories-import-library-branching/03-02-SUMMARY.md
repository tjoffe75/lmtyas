---
phase: 03-own-stories-import-library-branching
plan: 02
subsystem: import
tags: [lua, parser, savedvariables, import-ui]
requires: ["03-01"]
provides:
  - "ns.Parse.Run / ToStory / FormatErrors: full markup grammar to validated story graph"
  - "ns.Own store (Save, Delete, Get, List, FindByTitle, UniqueTitle, RegisterAll, broken) in LMTYAS_DB.stories"
  - "ns.Import window and /lmtyas import"
affects: [03-04, 03-05, 03-06]
tech-stack:
  added: []
  patterns: ["source-only persistence, re-parse and validate at login", "Own registers on DB_READY before Player resume (TOC order)"]
key-files:
  created: [Parse.lua, Own.lua, UI_Import.lua, tests/parse_spec.lua, tests/own_spec.lua, tests/import_ui_spec.lua]
  modified: [DB.lua, lmtyas.toc, tools/check_static.py, tests/wowstub.lua]
key-decisions:
  - "Parse.FormatErrors added so Own.Save and ToStory return plain 'line N: msg' strings"
  - "Validate's per-line 'over 255 bytes' warning is dropped from parse results because Parse already warns about split messages"
  - "Import summary carries the Save-disabled reason (title needed, fix errors); the bottom status line is for Save feedback such as title clash"
requirements-completed: [IMP-01, IMP-02, IMP-04]
duration: ~40min
completed: 2026-11-20
---

# Phase 3 Plan 02: Paste to told story Summary

`/lmtyas import` opens a window where marked-up text is parsed live into a summary, saved under a title into `LMTYAS_DB.stories`, and loaded straight into the prompter; saved stories are re-parsed and validated at every login before resume.

## Tasks

| Task | Commit | Result |
|------|--------|--------|
| 1. Markup parser | 7eb4ced | Full grammar (say/emote/note/anim, sections, choices, gotos, @background), errors vs warnings, caps, 81 assertions |
| 2. Own-story store | a232a3e | stories + storySeq in DB, Own API, resume-to-own-story after reload, broken records kept and flagged, 67 assertions |
| 3. Import window | 59281e6 | Paste box, title, summary, Save/Cancel/Open(id), slash handler, wowstub ScrollingEditBox support, 38 assertions |

## Verification

- luatest default and --release: 18 specs, 0 failures
- check_static, tests/test_build.py, luacheck: clean
- Parse.lua, Own.lua, UI_Import.lua contain no send calls (added to NO_SEND_FILES; UI_Import may use C_Timer for the 03-05 debounce)

## Deviations from Plan

- The reason Save is disabled is shown in the summary text (as the plan's behaviour list requires); the separate status line is used for Save feedback (title clash, failures). Cosmetic only.
- Wowstub `SetMaxBytes` is now recorded on frames and `ScrollUtil.RegisterScrollBoxWithScrollBar` was stubbed (needed for the new specs).

## Known Stubs

None. Live debounce, preview list, Replace/Save-as-new dialog and resizable geometry are planned for 03-05.

## Threat Flags

None. T-03-07..13 mitigations implemented: Sanitize on all text and quoted tokens, size/line/section caps plus edit box byte cap, validShape on every saved record, MAX_STORIES, own id pattern, NO_SEND_FILES, Own before Player in TOC (reload test asserts resume to u:1).

## Self-Check: PASSED

Files exist and commits 7eb4ced, a232a3e and 59281e6 are in the log.
