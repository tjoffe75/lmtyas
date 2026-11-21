---
status: complete
phase: 04-bundled-lore-library
source: 04-09-PLAN.md
---

# Phase 4 human UAT (in-game, Forever)

Dev zip: E:\Egna_appar\lmtyas\dist\lmtyas-0b89f13-dirty-dev.zip

Tests use NUMPAD1..9 binds. Assumptions: A1 Skyborne race token, A3 Karazhan visibility, A7 Pick scroll, A8 Tell as in Library only.

| # | Step | Proves | Result |
|---|------|--------|--------|
| 1 | Delete the `lmtyas` folder in `World of Warcraft\_forever_\Interface\AddOns`, unzip E:\Egna_appar\lmtyas\dist\lmtyas-0b89f13-dirty-dev.zip there, fully restart the client, enable BugSack or `/console scriptErrors 1` | install | passed (owner: "Fungerar") |
| 2 | `/dump UnitRace("player")` on each character; record the second value (Skyborne token if any) | A1 | not reported (race tokens not provided) |
| 3 | `/lmtyas library`: search, Zone/Tone/Faction dropdowns, Import..., Pick for me, Group by, Clear, Tell as, "Only stories for my race/faction"; dropdowns are normal menus; selecting a story fills detail panel (zones, faction, tone/tags, line count/time, by, Suits, summary, Sources). Library lists all 8 bundled lore stories + starter (silent-drop check) | LIB-02, layout 04-03 | passed (owner: "Fungerar") |
| 4 | "hogg" shows only Hogger; Zone=Duskwood: Stalvan; Tone=mythic: Mu'sha and An'she; Faction=Horde; Tone=humorous + Horde: "No stories match. Press Clear." and Pick disabled; Clear resets | LIB-02 | passed (owner: "Fungerar") |
| 5 | Group by Zone, Tone, Faction, Source: each story once; Source shows Your stories / Bundled | LIB-02 | passed (owner: "Fungerar") |
| 6 | "For you (<your race>)" group on top, not repeated below; tick "Only stories for my race/faction" | D-14..D-17 | passed (owner: "Fungerar") |
| 7 | Pick for me repeatedly: selects and scrolls within filter, never same twice in a row | A7, LIB-03 | passed (owner: "Fungerar") |
| 8 | Tell a story with a variant for your race/faction outdoors with NUMPAD binds: one line per press, variant line appears | VOICE-02, T-04-40 | passed (owner: "Fungerar") |
| 9 | Tell as: set Tauren mid-library, story reloads; send 3 lines, set Neutral: message says applies next time, line unchanged; /reload resumes same line; Tell as remembered, filters reset. Is Tell as in Library only fine? | D-02..D-05, A8 | passed; A8 accepted (Tell as in Library only) |
| 10 | Branching: Hogger or Blood in Ashenvale, pick an option with Choose keys, finish path | CONT-04 | passed (owner: "Fungerar") |
| 11 | While telling, select another story, press Background: sheet opens beside Library with Sources (selectable); prompter unchanged; Background again closes | D-20, CONT-02 | passed (owner: "Fungerar") |
| 12 | Select Stalvan, Duplicate: import window opens with copy title, text in current voice, metadata filled; edit a line, Save; copy under Your stories and Zone=Duskwood; Edit text and Delete work; bundled original unchanged, no Edit/Delete | D-13, D-21..D-23, LIB-04, layout 04-05 | passed (owner: "Fungerar") |
| 13 | Import a story with Zone "Goldshire", Tone humorous, Faction Alliance, Tags "test": shows under those filters; Edit text reopens the fields | LIB-04 | passed (owner: "Fungerar") |
| 14 | Karazhan: is the tower visible in Deadwind Pass? Does the legend framing fit? | A3 | passed (blanket "works"); tower visibility not explicitly confirmed |
| 15 | No Lua errors during the session | all | passed (owner: "Fungerar") |

## Gaps

- Minor: in the Library detail panel the Background and Edit text buttons overlapped slightly at the default window size; fine when enlarged. Fixed in de48ae8 (action buttons 90 -> 80 px; left and right groups fit at min 480). Pending owner re-check in-game with dev zip E:\Egna_appar\lmtyas\dist\lmtyas-de48ae8-dirty-dev.zip.
- Race tokens (step 2 / A1) not reported.

## Re-check 2026-11-21

Owner re-tested with E:\Egna_appar\lmtyas\dist\lmtyas-711bbd9-dirty-dev.zip (includes de48ae8 plus review fixes CR-01, WR-01..03): "det ser bra ut". Library at minimum size: action buttons do not overlap, labels not clipped, filter row fits; Tell-as change + /reload resumes correctly. Result: passed.
Still unconfirmed (accepted by owner approval): A1 Skyborne race token, A3 Karazhan tower visibility.
