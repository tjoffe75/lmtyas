---
phase: 04-bundled-lore-library
reviewed: 2026-11-21T00:00:00Z
depth: standard
files_reviewed: 18
files_reviewed_list:
  - Voice.lua
  - Story.lua
  - Catalog.lua
  - Own.lua
  - Parse.lua
  - Player.lua
  - DB.lua
  - Entry.lua
  - UI_Library.lua
  - UI_Import.lua
  - UI_Sheet.lua
  - lmtyas.toc
  - .luacheckrc
  - tools/check_static.py
  - tools/check_verbatim.py
  - tools/export_stories.py
  - tests/bundled_spec.lua
  - tests/wowstub.lua
findings:
  critical: 1
  warning: 4
  info: 3
  total: 8
status: issues_found
---

# Phase 04: Code Review Report

**Reviewed:** 2026-11-21
**Depth:** standard
**Files Reviewed:** 18 (focus on Story, Own, Voice, Catalog, Player, UI_Library; tools and tests skimmed)
**Status:** issues_found

## Summary

Phase 04 is mostly sound. CleanMeta is applied on every load path (concern 3 is fine, see IN-01). The main defects are: the "row count identical across voices" invariant is enforced only by a bundled-data test, not by runtime validation, so it can break resume indices (concern 4); a bad bundled story vanishes with one easy-to-miss `print` (concern 1); and the Library filter row overflows the 480 minimum width. The 80px action buttons are tight (concern 2). Stories/*.lua were not reviewed beyond schema.

## Critical Issues

### CR-01: Voice variants can change row count; resume index and fingerprint are voice-blind

**File:** `Story.lua:150-193, 577-578`; `Player.lua:166-181, 210-238`
**Issue:** `validateLines` accepts a variant of up to 255 bytes while the base text may exceed 255 (only a *warning*, line 170). `appendLineRows` splits the voice-resolved text, so a story whose base text is over 255 bytes but whose variant is not (or the reverse) yields a different number of rows per voice. `Story.GraphFingerprint` hashes only base text, never variants or voice. `Player.restore` takes the `r.fp == storyFp` branch, so a saved row index is reused verbatim. If the teller changed "Tell as" (or race) between sessions, the same index lands on a different line and can be an unconsumed or duplicated line. When the stop check fails, the fallback matches on `row.text`, which is voice-dependent, so it reports "changed" and drops progress. The invariant exists only in `tests/bundled_spec.lua:120-135, 253-259` for shipped stories. `Story.Validate` and `Story.Register` do not enforce it, so any future or imported story violates it silently.
**Fix:** Enforce it at validation time. In `validateLines`, for say/emote lines with variants, count parts of the base text and of every variant, and add an error if they differ:
```lua
local base = #Story.Split(line.text, Story.MAX_BYTES)
for key, v in pairs(line.variants) do
  if type(v) == "string" and #Story.Split(v, Story.MAX_BYTES) ~= base then
    errors[#errors+1] = where .. "variant '" .. key .. "' splits into a different number of rows than the base text"
  end
end
```
Also store the voice mode in the resume record (or mix `ctx.race`/`ctx.faction` into the fingerprint) and fall back to the content remap when it differs.

## Warnings

### WR-01: Story.Register swallows invalid bundled stories (concern 1)

**File:** `Story.lua:433-442`
**Issue:** A bundled story that fails validation produces one `print` of only `errors[1]` at addon load (often scrolled past or before chat is ready) and then disappears from the Library. If `b:starter` is the one that fails, `Player.lua:313/595` quietly has no default. Register also does not guard against a bundled id colliding with an existing id, and does not require a `b:` prefix. A `u:` id from a bundled file would be wiped by `Own.RegisterAll` (Own.lua:47-49).
**Fix:** Record failures and surface them.
```lua
Story.loadFailures = Story.loadFailures or {}
-- in Register on failure:
Story.loadFailures[#Story.loadFailures+1] = { id = id, errors = errors }
-- guard:
if type(story) == "table" and type(story.id) == "string" and ns.Library[story.id] then
  -- reject duplicate id
end
```
Then show a red "needs fixing" row in the Library (reuse `Own.broken`-style entries in `Catalog.Entries`) and print all errors on first open. Add a test asserting `#Story.loadFailures == 0` for every shipped story. Wrap `Story.Validate` in `pcall` so an unexpected shape cannot abort loading the remaining Stories files.

### WR-02: Library top filter row exceeds the 480 minimum width

**File:** `UI_Library.lua:90-108`
**Issue:** Row 1 spans: left 18, search 150 (to 168), gap 6, three 100px dropdowns with 4px gaps (6+100+4+100+4+100) to 482. This is wider than minW 480 before any right padding, so the Faction dropdown overlaps or clips the frame border at minimum size. This is the same class of overlap as the one fixed in de48ae8, on a different row.
**Fix:** Narrow the search box to about 120 and the dropdowns to about 90 (total about 18+120+6+90+4+90+4+90 = 422), or anchor the dropdowns relative to the right edge.

### WR-03: 80px action buttons are borderline for "Background" (concern 2)

**File:** `UI_Library.lua:13, 61-64`
**Issue:** `UIPanelButtonTemplate` reserves horizontal padding for its art. At 80px, "Background" (10 chars in GameFontNormal, about 65-70px) is likely truncated or ellipsised on some UI scales and non-English clients. "Duplicate" (9 chars) is marginal; "Edit text" fits. The layout arithmetic itself is fine: left row ends at x=182, right row starts at x=228, leaving 46px at 480. This could not be verified in-game here.
**Fix:** Size from the text, with a floor, and keep the budget: `btn:SetWidth(math.max(80, btn:GetFontString():GetStringWidth() + 24))`. There is about 46px spare at the minimum width. If that is not enough, move the Background button to the detail panel. Confirm in-game at minW.

### WR-04: Entry.lua line endings rewritten (whole-file diff)

**File:** `Entry.lua:1-234`
**Issue:** The base version had CRLF and HEAD is LF, so the diff shows all 201 lines replaced. This obscures review and blame of the real change (about 33 lines of new Copy keys) and may produce mixed endings in the repo.
**Fix:** Restore CRLF to match the base, or add a `.gitattributes` with `* text=auto` and normalise intentionally in a separate commit.

## Info

### IN-01: CleanMeta coverage verified (concern 3)

**File:** `Own.lua:58, 165`; `Parse.lua:17, 413`; `Catalog.lua:48-66`
**Issue:** No defect. Load path (`RegisterAll`, cleaned in place), save path (`Save`), build path (`buildStory`), duplicate path (`MetaFields`) and display path (`Catalog.Entry` re-sanitises) all clean. Minor gaps: `validShape` does not check the type of `r.meta` (CleanMeta tolerates it), and `Own.Save` counts all keys in `stories`, including non-own garbage keys, toward `MAX_STORIES`. Author and summary are intentionally dropped for own stories, so Duplicate loses `author`.
**Fix:** Optional. Count only `Own.IsOwnId` keys in the limit check.

### IN-02: UniqueTitle does not truncate the base title

**File:** `Own.lua:118-128`
**Issue:** `Own.Duplicate` builds `story.title .. " (copy)"`. A title over 53 bytes gives a base longer than `TITLE_MAX`, and `Save` then fails with "title is too long". The bundled checker caps titles at 52, so it is safe today.
**Fix:** `base = base:sub(1, S.TITLE_MAX)` (on a UTF-8 boundary) before the uniqueness loop.

### IN-03: Validate treats unreachable and oversize text only as warnings

**File:** `Story.lua:170-171`
**Issue:** Over-255-byte text is a warning, which is the root of CR-01's mismatch. Splitting is intended for own stories, but bundled stories should have no warnings.
**Fix:** In the test suite, assert `#warnings == 0` for every bundled story.

---

_Reviewed: 2026-11-21_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: standard_
