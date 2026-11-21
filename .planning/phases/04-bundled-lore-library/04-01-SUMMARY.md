---
phase: 04-bundled-lore-library
plan: 01
subsystem: content-engine
tags: [lua, voice, metadata, variants, wow-addon]

requires:
  - phase: 03-own-stories-import-library-branching
    provides: Story.Walk graph, Player resume, Library
provides:
  - Voice module (race/faction variant resolution, per-character Tell as)
  - Variant validation on say/emote lines
  - Story metadata model (ValidateMeta, CleanMeta, TONES, FACTIONS, META_LIMITS)
  - Story.PathRange (computed shortest/longest telling)
affects: [04-bundled-lore-library plans 02-05, library filters, bundled stories]

tech-stack:
  added: []
  patterns:
    - "Voice fixed at load (voiceCtx in Player), fingerprint stays on base text"
    - "Row-count invariant: variants never change row count or kinds"

key-files:
  created: [Voice.lua, tests/voice_spec.lua, tests/meta_spec.lua]
  modified: [Story.lua, Player.lua, DB.lua, lmtyas.toc, tools/check_static.py, tests/wowstub.lua, .luacheckrc]

key-decisions:
  - "Tell as changes mid-story are deferred (stored, applied at next load) so resume is never corrupted"
  - "Skyborne race token is an assumption (A1); unknown client tokens only lose the race variant"

requirements-completed: [VOICE-02, CONT-02]

duration: 25min
completed: 2026-11-21
---

# Phase 4 Plan 01: Voice and Metadata Summary

**Bundled say/emote lines resolve race, then faction, then base text at story load, with a per-character Tell as setting, validated story metadata and computed path length.**

## Accomplishments
- Voice.lua: RACES, RACE_FACTION, RACE_NAMES, Resolve, Context, Get/SetTellAs (reloaded/deferred/saved/invalid), TellAsOptions, ParseSuits, FormatSuits.
- Story.lua: variants validation (say/emote only, key whitelist, 1-255 bytes), ctx-aware Walk/BuildPlaylist, ValidateMeta/CleanMeta, PathRange (cycle skip, 5000-state cap with Stats fallback).
- Player captures voiceCtx at load and passes it to every Walk; DB defaults tellAs to "auto".
- Specs: voice_spec (71 assertions), meta_spec (48 assertions); luatest default and --release: 23 specs, 0 failures; check_static and luacheck clean. Sender.lua and Parse.lua untouched.

## Task Commits
1. Task 1: Voice module, variants, voice-aware walking - 979a1d1
2. Task 2: Metadata model, cleaning, PathRange - b21f234

## Deviations from Plan

**1. [Rule 3 - Blocking] Added UnitRace and UnitFactionGroup to luacheck read_globals**
- **Issue:** luacheck flagged the new WoW API globals used by Voice.lua.
- **Fix:** Added both to `.luacheckrc` read_globals (file not in the plan's files list).
- **Commit:** 979a1d1

**2. [Rule 1 - Bug] Variants check applies to anim/note lines**
- The first draft placed the variants check inside the say/emote branch, so anim variants slipped through; moved it after the kind branch. Caught by the spec before commit.

## Issues Encountered
- The worktree lacks `.venv` and `tools/bin`; verification used the main checkout's Python and luacheck binaries.

## Known Stubs
None.

## Self-Check: PASSED
