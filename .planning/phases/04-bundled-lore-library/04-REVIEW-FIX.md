---
phase: 04
fixed_at: 2026-11-21T00:00:00Z
review_path: .planning/phases/04-bundled-lore-library/04-REVIEW.md
iteration: 1
findings_in_scope: 5
fixed: 5
skipped: 0
status: all_fixed
---

# Phase 04: Code Review Fix Report

**Fixed at:** 2026-11-21
**Source review:** .planning/phases/04-bundled-lore-library/04-REVIEW.md
**Iteration:** 1

**Summary:**
- Findings in scope: 5
- Fixed: 5 (WR-04 resolved as "no change needed")
- Skipped: 0

Verification after each fix: `tools/luatest.py` (26 specs, 0 failures), `tools/luatest.py --release`, `tools/check_static.py` all pass. Work was done in the main working tree (not a separate worktree) as directed by the orchestrator prompt.

## Fixed Issues

### CR-01: Voice variants can change row count; resume index is voice-blind

**Files modified:** `Story.lua`, `Player.lua`, `tests/voice_spec.lua`
**Commit:** e3e3c05
**Applied fix:** `Story.Validate` now rejects any say/emote line whose variant splits into a different number of chat rows than the base text. `Player.restore` also requires the saved row kind to match the row at the saved index before reusing it; otherwise it falls back to the content remap. Existing saved records still load (kind is optional). New specs cover accept and reject cases. All 8 lore stories plus the starter still register. Logic change: requires human verification.

### WR-01: Story.Register swallows invalid bundled stories

**Files modified:** `Story.lua`, `Catalog.lua`, `tests/bundled_spec.lua`
**Commit:** 6bcebe2
**Applied fix:** `Story.Register` wraps `Validate` in `pcall`, records failures in `Story.loadFailures` (cleared on later success), and still prints the first error. `Catalog.Entries` lists each failed story as a "needs fixing" row. Specs assert no shipped story fails, 9 `b:` stories register, and a broken story appears as a broken row. Not done: duplicate-id rejection and `b:` prefix enforcement (could break test re-registration; out of minimal scope).

### WR-02: Library top filter row exceeds the 480 minimum width

**Files modified:** `UI_Library.lua`
**Commit:** cf323a2
**Applied fix:** Search box narrowed 150 to 120, three dropdowns 100 to 90 (row now about 422px). Not verified in-game.

### WR-03: 80px action buttons borderline for "Background"

**Files modified:** `UI_Library.lua`
**Commit:** a240c96
**Applied fix:** Duplicate and Background buttons are widened to their text width plus 24px, with an 80px floor. Spare budget at 480 is about 46px. Not verified in-game.

### WR-04: Entry.lua line endings rewritten

**Files modified:** none
**Commit:** none
**Applied fix:** No change needed. Entry.lua is LF in both the index and the working tree, consistent with the rest of the repo; rewriting committed history is out of scope.

---

_Fixed: 2026-11-21_
_Fixer: Claude (gsd-code-fixer)_
_Iteration: 1_
