---
phase: 04-bundled-lore-library
plan: 04
subsystem: own-stories
tags: [lua, serializer, metadata, duplicate, wow-addon]

requires:
  - phase: 04-bundled-lore-library
    provides: Voice.Resolve, Story.CleanMeta, SortedNodeNames (plan 04-01)
provides:
  - Parse.Serialize(story, ctx) and Parse.MetaFields(meta)
  - Own-record metadata (Own.Save meta arg, cleaned at load)
  - Own.Duplicate(id, ctx) with Own.COPY_SUFFIX
affects: [04-05 duplicate button and import metadata fields]

key-files:
  created: [tests/serialize_spec.lua]
  modified: [Parse.lua, Own.lua, tests/own_spec.lua]

key-decisions:
  - "Serializer prefixes 'say: ' for any say starting with / * # @ ? - or 'say:' (case-insensitive), matching Parse.Run check order"
  - "Own.Save with nil meta clears metadata on replace"

requirements-completed: [LIB-04, CONT-02]

duration: 20min
completed: 2026-11-21
---

# Phase 4 Plan 04: Serializer, Own Metadata and Duplicate Summary

**Any bundled story can be copied into the teller's own stories as editable markup frozen to their voice, with metadata stored (and cleaned) on own records.**

## Accomplishments
- Parse.Serialize round-trips every registered non-own story under base, both factions and every race (rows and background equal); adversarial prefixes, goto chains, loops and empty-main choice covered.
- buildStory attaches cleaned zones/tone/faction/tags/suits to own stories; RegisterAll cleans tampered record.meta in place; validShape unchanged.
- Own.Duplicate creates "Title (copy)" (Phase 3 suffix rules on clash), rejects own/unknown/non-string ids, never mutates bundled tables, honours the 100-story cap.
- luatest default and --release: 24 specs, 0 failures; luacheck and check_static clean.

## Task Commits
1. Task 1: Parse.Serialize + round-trip suite - 6903a56
2. Task 2: Own metadata and Own.Duplicate - 23aa53d

## Deviations from Plan
- Tests were written together with the implementation rather than as a separate failing RED commit; the specs were verified passing against the finished code.
- Renamed a shadowed local in own_spec to satisfy luacheck (my own addition).

## Known Stubs
None.

## Self-Check: PASSED
