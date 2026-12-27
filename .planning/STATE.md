---
gsd_state_version: "1.0"
milestone: v1.0
current_phase: 05
current_phase_name: release
status: executing
stopped_at: Phase 4.2 UI-SPEC approved
last_updated: "2026-12-27T21:51:00.116Z"
last_activity: 2026-11-24
last_activity_desc: Phase 05 execution started
state_head: 393b5be635dd717a33408d2bfbd01670c7de7299
progress:
  total_phases: 7
  completed_phases: 6
  total_plans: 47
  completed_plans: 42
  percent: 86
milestone_name: milestone
---

# Project State

## Project Reference

See: .planning/PROJECT.md (updated 2026-11-21)

**Core value:** At the campfire, the storyteller can deliver a story smoothly, line by line, in their own rhythm — full text in front of them and one press to send the next line in character.
**Current focus:** Phase 05 — release

## Current Position

Phase: 05 (release) — EXECUTING
Plan: 1 of 5
Status: Executing Phase 05
Last activity: 2026-12-27 - Completed quick task 261227-vpg: Ignore CRLF/LF differences in check_package parity gate

Progress: [█████████░] 87%

## Performance Metrics

**Velocity:**

- Total plans completed: 42
- Average duration: -
- Total execution time: 0 hours

**By Phase:**

| Phase | Plans | Total | Avg/Plan |
|-------|-------|-------|----------|
| 01 | 5 | - | - |
| 02 | 9 | - | - |
| 04 | 9 | - | - |
| 04.1 | 4 | - | - |
| 04.2 | 9 | - | - |

**Recent Trend:**

- Last 5 plans: -
- Trend: -

*Updated after each plan completion*
| Phase 01 P01 | 25min | 3 tasks | 15 files |
| Phase 01 P02 | 30min | 2 tasks | 7 files |
| Phase 03 P01 | 35min | 3 tasks | 8 files |
| Phase 03 P02 | 40min | 3 tasks | 10 files |
| Phase 03 P03 | - | 2 tasks | 3 files |
| Phase 03 P04 | 40min | 3 tasks | 10 files |
| Phase 04.2 P01 | 35min | 2 tasks | 8 files |
| Phase 04.2 P02 | 25m | 2 tasks | 7 files |
| Phase 04.2 P04 | 20m | 3 tasks | 9 files |
| Phase 04.2 P05 | 30m | 2 tasks | 5 files |

## Accumulated Context

### Roadmap Evolution

- Phase 4.1 inserted after Phase 4: GUI design pass after features work (sketch -> UI-SPEC -> restyle UI only)
- Phase 4.2 inserted after Phase 4.1: UX Polish: fix all 14 usability findings from the pre-release UI review before release (owner decision 2026-11-23) (URGENT)

### Decisions

Decisions are logged in PROJECT.md Key Decisions table.
Recent decisions affecting current work:

- [Roadmap]: The Phase 1 hardware-event probe (FND-03) must settle the send contract before UI work grows
- [Roadmap]: Story model is a node graph from Phase 1, so branching and import are added later without migrations
- [Roadmap]: Plain `lmtyas.toc` (Interface 16001), no embedded libraries, `C_ChatInfo.SendChatMessage` / `PerformEmote("none")`
- [Roadmap]: Bundled content (Phase 4) can be written in parallel once the Phase 1 schema is fixed
- [Phase 01]: Cold-start first read hooks ADDON_LOADED_PRE; counter bumped on DB_READY after the raw read
- [Phase 03]: 03-01: linear stories keep Phase 2 fingerprint; goto-only cycles rejected; picks stored in resume record
- [Phase 03]: 03-04: PositionOf.pos is lines told (cursor ordinal - 1, total when finished); library popups use text %s with pre-formatted arg; id-less LIBRARY_CHANGED ignored by Player
- [Phase ?]: 03-05: import debounce only calls Refresh; Save forces an immediate parse; title clash uses 3-button LMTYAS_TITLE_CLASH popup
- [Phase 04]: [04-06] Stalvan framing limit for batches B/C: mystery and grudge, no pupil fixation, killing kept at 'a terrible night, and an axe', Tilloa only via the flower
- [Phase 04]: [04-06] Per-telling length 15-40 lines; tones eerie/tragic/heroic/humorous/mythic; sources cited as warcraft.wiki.gg
- [Phase 04]: Karazhan tower visibility in Deadwind Pass on Forever deferred to 04-09 UAT (04-07)
- [Phase 04.2]: [04.2-01] Key Bindings section stays collapsed; expand hint always prints; Send tooltip shows live key line in every state
- [Phase 04.2]: 04.2-02: hidden-window chat prints use full status text; tagged rows add FLAG_H
- [Phase 04.2]: 04.2-04: Tell as/minimap proxies use Settings.CannotDefault; reset only via LMTYAS_RESET OnAccept

### Pending Todos

None yet.

### Blockers/Concerns

- [Phase 1]: Undocumented on Forever: PerformEmote hardware-event status, sends per press, send-failure signal, cold-start SavedVariables. Must be probed in-game outdoors.
- [Phase 4]: Lore verification and Forever uiMapIDs need research; there must be no verbatim wiki (CC BY-SA) text
- [Phase 4] Story.Register rejects invalid bundled stories silently; a bad bundled story vanishes from the Library with no error. Consider a dev-mode warning or per-story registration assertion.

### Quick Tasks Completed

| # | Description | Date | Commit | Directory |
|---|-------------|------|--------|-----------|
| 261121-mye | Fix overlapping prompter header buttons (Background vs Library) | 2026-11-21 | 574bb42 | [261121-mye-fix-overlapping-prompter-header-buttons-](./quick/261121-mye-fix-overlapping-prompter-header-buttons-/) |
| 261124-f6a | Minimap right-click opens settings | 2026-11-24 | 8c18a81 | [261124-f6a-minimap-right-click-opens-settings](./quick/261124-f6a-minimap-right-click-opens-settings/) |
| 261227-vpg | Ignore CRLF/LF differences in check_package parity gate | 2026-12-27 | 393b5be | [261227-vpg-ignore-crlf-lf-differences-in-check-pack](./quick/261227-vpg-ignore-crlf-lf-differences-in-check-pack/) |

## Deferred Items

| Category | Item | Status | Deferred At |
|----------|------|--------|-------------|
| *(none)* | | | |

## Session Continuity

Last session: 2026-11-24T17:59:23.765Z
Stopped at: Phase 4.2 UI-SPEC approved
Resume file: None
