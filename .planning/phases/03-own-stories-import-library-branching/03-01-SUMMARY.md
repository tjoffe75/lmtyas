---
phase: 03-own-stories-import-library-branching
plan: 01
subsystem: story-engine
tags: [lua, branching, player, keybinds, resume]
requires: []
provides:
  - "Story graph model: Validate (all nodes), Walk, GraphFingerprint, Stats, SortedNodeNames, size-cap constants"
  - "Player.Choose, pending-choice handling, branch-aware Prev/Skip/JumpTo/Restart, resume with picks"
  - "LMTYAS_Choose(n) and nine Choose option bindings"
  - "Dev story d:branch"
affects: [03-02, 03-03, 03-04, 03-05, 03-06]
tech-stack:
  added: []
  patterns: ["rows rebuilt from story + picks via Story.Walk", "choice row is a stop row until picked", "picks are pure navigation, only Player.Next sends"]
key-files:
  created: [tests/walk_spec.lua, tests/branch_spec.lua]
  modified: [Story.lua, Player.lua, Entry.lua, Bindings.xml, .luacheckrc, Dev/TestStories.lua]
key-decisions:
  - "Linear single-node stories keep the Phase 2 fingerprint, so no spurious 'Story was updated' notice"
  - "Goto-only cycles rejected for every pure next chain; choice loops stay legal"
  - "Hidden-window Choose prints 'Picked N: label' plus the position line; no-op Choose is silent"
requirements-completed: [BRANCH-01, BRANCH-02, BRANCH-03]
duration: ~35min
completed: 2026-11-20
---

# Phase 3 Plan 01: Branching playback engine Summary

Branching story graphs (choices and gotos) validate, walk, fingerprint and play: Next stops at an unpicked choice, nine numpad-bindable Choose keys pick without sending, Prev reopens a choice, and resume keeps the branch.

## Tasks

| Task | Commit | Result |
|------|--------|--------|
| 1. Graph story model | 5649e17 | Validate over all nodes (choices, gotos, cycles, reachability, caps), Story.Walk, GraphFingerprint, Stats, walk_spec |
| 2. Branch-aware Player | 6a92f9f | picks, Choose, choice_pending, unpick on Prev/JumpTo, resume with validated picks, branch_spec |
| 3. Keybinds and dev story | a427f3e | LMTYAS_Choose, 9 bindings without keys, hidden-window choice output, d:branch |

## Verification

- luatest default and --release: 15 specs, 0 failures
- check_static and luacheck clean
- Only Player.Next calls Sender (single call site)

## Deviations from Plan

None - plan executed as written. Minor note: `Story.Walk` sanitizes the choice prompt for the row text as a defensive measure.

## Known Stubs

None.

## Threat Flags

None. T-03-01..06 mitigations implemented (walk caps, picks validation, label/prompt checks, Choose never sends, navGen bump on pick/unpick).

## Self-Check: PASSED

Files and commits 5649e17, 6a92f9f, a427f3e exist.
