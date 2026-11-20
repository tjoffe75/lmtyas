---
phase: 02
fixed_at: 2026-11-20T00:00:00Z
review_path: .planning/phases/02-full-teleprompter/02-REVIEW.md
iteration: 1
findings_in_scope: 5
fixed: 5
skipped: 0
status: all_fixed
---

# Phase 02: Code Review Fix Report

**Fixed at:** 2026-11-20
**Source review:** .planning/phases/02-full-teleprompter/02-REVIEW.md
**Iteration:** 1

**Summary:**
- Findings in scope: 5 (0 critical, 5 warning; Info out of scope)
- Fixed: 5
- Skipped: 0

Work was done on the main tree (as instructed), not a worktree. The full suite (luatest, luatest --release, check_static, luacheck, test_build) was green after every fix.

## Fixed Issues

### WR-01: ReinitializeFrames() does not recompute row extents

**Files modified:** `UI.lua`, `tests/wowstub.lua`, `tests/edit_spec.lua`
**Commit:** 42ef7d7
**Applied fix:** Added `UI:RelayoutRows()` (`FullUpdate(UpdateImmediately)` then `ReinitializeFrames()`), used in the non-load branch of `UI:Refresh` and in the `EDIT_CHANGED` handler. `ScrollToCurrent` still runs afterwards. The stub now counts `FullUpdate` calls; a new spec checks both paths.

### WR-02: Player.Resume throws when the default story is missing

**Files modified:** `Player.lua`, `tests/resume_spec.lua`
**Commit:** 8b66820
**Applied fix:** Guarded the default-story fallback. If absent, state is reset to no story, `CURSOR_CHANGED` ("resume") is fired so the UI shows its "No story loaded" error, and `Resume` returns false. Spec removes the default from the library, checks the no-story state, then restores it.

### WR-03: 1.5 s echo timeout can roll back a delivered line

**Files modified:** `Echo.lua`, `Entry.lua`, `tests/echo_spec.lua`
**Commit:** f1ddd6a
**Applied fix:** Conservative change as requested. `ECHO_TIMEOUT` is now 3.0 s (probe max 0.56 s, so roughly 5x headroom while a genuinely dropped line is still flagged quickly). The `no_echo` copy no longer asserts failure: "No chat echo for that line, so it may not have been sent ... check chat, then press again only if nobody heard it." The auto-revert of the cursor was kept (design D-16); the late-echo path still corrects it. Spec updated for the new delay.

### WR-04: Uncommitted inline edit silently discarded on cursor change

**Files modified:** `UI.lua`, `Entry.lua`, `tests/edit_spec.lua`
**Commit:** 2404c63
**Applied fix:** Chose "never silent" over "commit". Committing on cursor change would be wrong after Send, because the line has already gone out with the old text and an override would falsely mark it "(edited)"; for skip/prev/jump the edited row is no longer current. So the edit is still ended on every cursor change (`editingIndex` is never left stale), but if typed text differs from the seed (new `UI.editSeed`), the status shows the new `Copy.editDiscarded` warning. Additionally, `late`/`lateclear` cursor changes (async echo bookkeeping, not a teller action) no longer end an open edit while the row is still editable, so a late echo cannot wipe what the teller is typing.
Sub-issue 2 (initializer hiding the EditBox on row recycle): not changed. The hide branch is reached only for rows that are not the editing element. `editingIndex` is retained deliberately and the initializer re-parents and shows the box when the editing element becomes visible again, so nothing is orphaned. The extent reservation is also correct while editing.

### WR-05: /lmtyas lowercases the whole message

**Files modified:** `Core.lua`, `tests/skeleton_spec.lua`
**Commit:** 32eb43f
**Applied fix:** Only the subcommand (and the `toggle` check) is lowercased; the arguments keep their case. Spec verifies `slash("EchoArgs u:MyStory")` delivers `u:MyStory`.

## Needs in-game check

- WR-01: with a long, multi-line story line, press Send/Skip/Prev and confirm the new current row (narrower text because of the Edit button) is not clipped or overlapping, and that setting an override that changes the line count re-flows the rows.
- WR-03: confirm the 3 s timeout feels right in practice (a genuinely dropped line now takes 3 s to roll back) and the new status wording reads well.
- WR-04: type in the inline editor, then press Send/Skip; confirm the "Unsaved edit discarded" warning appears. Also confirm a late echo does not close an open editor.

## Skipped Issues

None.

---

_Fixed: 2026-11-20_
_Fixer: Claude (gsd-code-fixer)_
_Iteration: 1_

## In-game confirmation

2026-11-20: owner installed `lmtyas-cf6dafd-dirty-dev.zip` (fresh folder, full client restart) and confirmed WR-01 (long wrapped rows lay out correctly after Send/Prev/Skip/edit), WR-03 (3 s timeout and new wording) and WR-04 (unsaved-edit warning) in the real client: "ok".
