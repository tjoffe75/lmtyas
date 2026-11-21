---
phase: 04-bundled-lore-library
verified: 2026-11-21T00:00:00Z
status: passed
score: 5/5 roadmap success criteria verified (automated + owner UAT); 1 in-game re-check outstanding
overrides_applied: 0
gaps: []
human_verification:
  - test: "Re-check Library detail-panel buttons at minimum window width with dev zip dist/lmtyas-de48ae8-dirty-dev.zip"
    expected: "Background, Duplicate, Edit text and Delete do not overlap, and 'Background' is not truncated at 80 px; the top filter row (search plus three dropdowns) does not clip the frame border at 480 px"
    why_human: "Layout/overlap is visual. Fix de48ae8 (90 to 80 px) is not yet confirmed in-game, and WR-02/WR-03 flag the 480 px width and the text fit as borderline."
  - test: "Confirm Karazhan tower is visible in Deadwind Pass and the legend framing fits (assumption A3); report race tokens (A1)"
    expected: "Owner states explicitly yes/no for tower visibility; Skyborne race token reported or A1 explicitly waived"
    why_human: "Lore-accuracy assumption; the UAT recorded only a blanket 'works'."
---

# Phase 4: Bundled Lore Library Verification Report

**Phase Goal:** A new user opens lmtyas and finds a rich, searchable library of original Warcraft lore retellings, ready to tell around the fire in the storyteller's own voice.
**Status:** human_needed (no code gaps; two owner in-game confirmations left)
**Re-verification:** No, initial verification

## Automated gates (run by verifier)

| Gate | Command | Result |
|------|---------|--------|
| Unit specs | `.venv/Scripts/python tools/luatest.py` | 26 specs, 0 failures |
| Release specs | `.venv/Scripts/python tools/luatest.py --release` | 26 specs, 0 failures |
| Static check | `.venv/Scripts/python tools/check_static.py` | exit 0, no findings |
| Verbatim check | `.venv/Scripts/python tools/check_verbatim.py` | 0 FAIL; longest shared run is 5 words (threshold 6); only WARNs on proper nouns |

## Observable Truths (ROADMAP success criteria)

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | At least 8 original retellings, 15-40 lines, first person at a fire, at least one branches | VERIFIED | 8 lore files under `Stories/` (Stalvan, Hogger, Defias, Karazhan, Naralex, Hakkar, MushaAnshe, GromCenarius) plus `Starter.lua`, all in `lmtyas.toc`. `tests/bundled_spec.lua` enforces MIN_LINES/MAX_LINES 15/40 and the voice rules per story (all pass). `choice =` nodes exist in Hogger, Stalvan and GromCenarius. UAT step 10 confirmed branching in-game. |
| 2 | Each story shows title, zones, faction, tone, length, author and wiki sources, with a background sheet openable while telling | VERIFIED | The release spec checks metadata and Sources per story. `UI_Sheet.lua` is in the toc. UAT steps 3 and 11 passed (detail panel fields, Background opens beside the Library while the prompter is unchanged). |
| 3 | Filter/search by title, zone, tone/tag, faction; "pick for me" within the filter | VERIFIED (code and owner UAT) | `Catalog.Pick` is used by `UI_Library.lua:239 PickForMe` over `filteredEntries`, with the previous pick excluded. UAT steps 3, 4, 5 and 7 passed. |
| 4 | Bundled stories cannot change; teller can duplicate one into own stories | VERIFIED | `Own.Duplicate` reads the bundled story only and rejects non-bundled ids (`Own.lua:178-182`). UAT step 12: copy created, edit/delete only on the copy, bundled original unchanged with no Edit/Delete. |
| 5 | Content review confirms no verbatim Blizzard or wiki text | VERIFIED | `04-CONTENT-REVIEW.md`: online comparison exit 0, 0 FAIL for all 8, owner approved batches A/B/C. The verifier re-ran `check_verbatim.py` with the same result. The release zip excludes `tools/.cache`. |

**Score:** 5/5

## Requirements Coverage

All IDs from PLAN frontmatter (VOICE-02, CONT-01, CONT-02, CONT-03, CONT-04, LIB-02, LIB-03, LIB-04) are present in REQUIREMENTS.md and covered by the evidence above. No orphaned Phase 4 requirements.

| Requirement | Status | Evidence |
|-------------|--------|----------|
| VOICE-02 | SATISFIED | Voice rules enforced in the bundled spec; UAT step 8 |
| CONT-01 | SATISFIED | 8 stories, 15-40 lines |
| CONT-02 | SATISFIED | Metadata, Sources and background sheet (UAT 3, 11) |
| CONT-03 | SATISFIED | Content review and verbatim check |
| CONT-04 | SATISFIED | Three branching stories (UAT 10) |
| LIB-02 | SATISFIED | UAT 3-5 |
| LIB-03 | SATISFIED | UAT 7 |
| LIB-04 | SATISFIED | UAT 12, 13 |

Housekeeping: `.planning/REQUIREMENTS.md` still shows LIB-02, LIB-03 and LIB-04 as `[ ]` and "Pending" (lines 47-49 and 130-132). Tick them when closing the phase.

## Code review findings: effect on goal

- **CR-01 (variant row-count and resume index): not a blocker.** The must_have in 04-01 ("every resolution has the same row count ... resume index valid under any voice") is enforced for all shipped stories by `tests/bundled_spec.lua` (cross-voice row-signature check, plus a negative fixture "row count differs between contexts"), and that spec passes in both gate runs. User-authored and imported stories carry no variants: `Parse.lua` freezes text to the current voice, and `Own.Duplicate` does the same. So the mismatch cannot be reached through user content today. The runtime-validation gap is a latent hardening item (a future bundled story is caught only by the release gate). Recommended follow-up: enforce it in `Story.Validate` and mix voice into the resume fingerprint.
- **WR-01 (silent `Story.Register` rejection): warning.** Shipped stories all register, since the library lists all 8 plus the starter (UAT 3, silent-drop check) and the spec passes. Hardening only.
- **WR-02 / WR-03 (480 px filter row, 80 px button text):** the sole open item. Routed to human verification above.
- **WR-04 (Entry.lua line endings):** cosmetic, no goal impact.

## Anti-Patterns

Debt-marker scan was not re-run beyond `check_static.py` (exit 0); no BLOCKER found.

## Gaps Summary

No code gaps. The phase goal is achieved in the codebase and confirmed by the owner's in-game UAT (steps 1, 3-13 and 15 passed). Status is `human_needed` only because the layout fix de48ae8 has not been re-checked in-game, and the Karazhan tower visibility and race-token assumptions were not explicitly confirmed. CR-01, WR-01 and WR-02 are recommended for a follow-up hardening plan, for example during Phase 4.1.

---

_Verified: 2026-11-21_
_Verifier: Claude (gsd-verifier)_

## Human re-check resolved (2026-11-21)

Owner confirmed the layout re-check in-game ("det ser bra ut") on build 711bbd9, which also contains the code-review fixes (04-REVIEW-FIX.md: CR-01, WR-01, WR-02, WR-03 fixed; WR-04 no change). Status upgraded to passed. A1/A3 remain accepted assumptions.
