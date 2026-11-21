---
phase: 03
slug: own-stories-import-library-branching
status: verified
threats_open: 0
asvs_level: 1
created: 2026-11-21
---

# Phase 03 - Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

---

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| Clipboard paste -> Parse | Arbitrary pasted text, possibly copied from other players | Text with possible escape codes, any size (untrusted) |
| SavedVariables -> Own / Player | `LMTYAS_DB.stories`, `LMTYAS_CharDB.resume` (with picks) and `positions` are user-editable | Strings, numbers, tables (untrusted) |
| Story data -> Validate / Walk | Own stories and hand-edited data may contain cycles, huge graphs, escape codes | Story graph |
| Story text -> FontStrings / popups / chat prints | Titles, labels, prompts and preview rows rendered where `\|` starts escape sequences | Display text |
| Keybind / click -> navigation / chat | One press = one send; picks, option clicks and library actions must never send | Input events |
| Debounce timer -> addon state | C_Timer callback must stay outside the hardware-event send path | Timer callback |
| ns.DB.ui.library -> window geometry | Untrusted numbers and anchors | Geometry |
| dev build -> release build | Dev-only `d:branch` and `/lmtyas load` must not ship | Packaging |

---

## Threat Register

| Threat ID | Category | Component | Disposition | Mitigation | Status |
|-----------|----------|-----------|-------------|------------|--------|
| T-03-01 | Denial of Service | Story.Walk | mitigate | `MAX_WALK_STEPS` / `MAX_ROWS` caps; goto-only cycles rejected (Story.lua, walk_spec) | closed |
| T-03-02 | Tampering | Player validRecord (picks) | mitigate | `MAX_PICKS`, pure-array integer 1..9 check (Player.lua, branch_spec) | closed |
| T-03-03 | Tampering | choice prompt / labels | mitigate | `PROMPT_MAX` / `LABEL_MAX`, `\|` and control bytes rejected (Story.lua) | closed |
| T-03-04 | Elevation of Privilege | Player.Choose / unpick | mitigate | Choose has no Sender reference; only Sender.lua calls SendChatMessage/PerformEmote | closed |
| T-03-05 | Denial of Service | Validate on huge graphs | mitigate | `MAX_NODES` error (Story.lua) | closed |
| T-03-06 | Repudiation | stale echo after unpick | mitigate | `navGen` bump on pick/unpick (Player.lua, Echo.lua) | closed |
| T-03-07 | Tampering | Parse (pasted `\|c`, `\|H`, `\|T`) | mitigate | `Story.Sanitize` on all text, labels, prompts, headings, titles (32 call sites; parse_spec) | closed |
| T-03-08 | Denial of Service | Paste box / Parse | mitigate | `MAX_SOURCE_BYTES` (32768) edit-box cap and Parse caps on bytes, lines, sections | closed |
| T-03-09 | Tampering | Own.RegisterAll (SavedVariables) | mitigate | `validShape` on every record, re-parse + Validate before registering (Own.lua) | closed |
| T-03-10 | Denial of Service | LMTYAS_DB growth | mitigate | `MAX_STORIES` = 100, source-only storage (Own.lua) | closed |
| T-03-11 | Spoofing | own vs bundled id clash | mitigate | `u:<n>` ids, `IsOwnId` checks; Delete/replace refuse non-own ids | closed |
| T-03-12 | Elevation of Privilege | Import / Own sending chat | mitigate | Parse.lua, Own.lua, UI_Import.lua in `NO_SEND_FILES` (tools/check_static.py) | closed |
| T-03-13 | Information Disclosure | resume overwritten by load order | mitigate | TOC: Own.lua (line 19) before Player.lua (line 21); own_spec reload case | closed |
| T-03-14 | Tampering | option / choice row text | mitigate | Validated without `\|` and re-sanitized before SetText (UI.lua) | closed |
| T-03-15 | Elevation of Privilege | option row OnClick | mitigate | Calls LMTYAS_Choose -> Player.Choose only; no Sender in UI.lua; choice_ui_spec asserts no calls | closed |
| T-03-16 | Denial of Service | stale / oversized list after picks | mitigate | List rebuild on pick/unpick, `MAX_ROWS` cap | closed |
| T-03-17 | Tampering | positions records | mitigate | `positionRecord` validation incl. storyId == key (Player.lua, positions_spec) | closed |
| T-03-18 | Denial of Service | positions growth | mitigate | `MAX_POSITIONS` = 200 with eviction, pruning at DB_READY | closed |
| T-03-19 | Tampering | library window geometry | mitigate | Reuses `POS_LIMIT` / `VALID_POINTS` / clamp validation (UI_Window.lua) | closed |
| T-03-20 | Tampering | titles in rows and popup text | mitigate | Sanitize before SetText; popups use `text = "%s"` (UI_Library.lua:201, 212) | closed |
| T-03-21 | Elevation of Privilege | Delete / Edit on bundled stories | mitigate | `IsOwnId` checks in handlers; Own.Delete refuses non-own ids | closed |
| T-03-22 | Elevation of Privilege | Tell / popups sending chat | mitigate | UI_Library.lua in `NO_SEND_FILES`; specs assert no chat calls | closed |
| T-03-23 | Information Disclosure | resume lost on switch | mitigate | positions written on every saveResume; UAT test 9 confirmed resume after switch | closed |
| T-03-24 | Tampering | preview rows / messages | mitigate | BuildPreview sanitizes every string (UI_Import.lua, import_ui_spec) | closed |
| T-03-25 | Elevation of Privilege | C_Timer debounce | mitigate | C_Timer only in Echo.lua and UI_Import.lua; spec runs send with `timersForbidden` | closed |
| T-03-26 | Tampering | popup format string | mitigate | `text = "%s"` with pre-formatted sanitized arg (UI_Import.lua:304); ids in `data` | closed |
| T-03-27 | Denial of Service | re-parse on every keystroke | mitigate | 0.3 s generation-counter debounce, parse only while shown (UI_Import.lua) | closed |
| T-03-28 | Tampering | accidental overwrite of own story | mitigate | Explicit Replace on title clash, `UniqueTitle` for Save as new; UAT test 8 confirmed | closed |
| T-03-29 | Information Disclosure / Tampering | Dev/TestStories.lua in release | mitigate | Inside TOC `#@do-not-package@` block; test_build.py asserts absence; release zip lmtyas-5ff2464-dirty.zip checked: no Dev files | closed |
| T-03-30 | Elevation of Privilege | hardware-event rule in game | mitigate | UAT tests 3-5 passed in game: picks send nothing, one press = at most one line | closed |
| T-03-31 | Tampering | pasted escape codes in game | accept | See Accepted Risks Log | closed |

*Status: open · closed*
*Disposition: mitigate (implementation required) · accept (documented risk) · transfer (third-party)*

---

## Accepted Risks Log

| Risk ID | Threat Ref | Rationale | Accepted By | Date |
|---------|------------|-----------|-------------|------|
| AR-03-01 | T-03-31 | Escape-code sanitising is covered offline by parse_spec and import_ui_spec; in-game UAT only pasted plain text. Low risk. | Owner (approved 03-06-PLAN) | 2026-11-21 |

*Accepted risks do not resurface in future audit runs.*

---

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-11-21 | 31 | 31 | 0 | Claude (inline verification: grep evidence, check_static, release zip check, UAT results) |

---

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter
