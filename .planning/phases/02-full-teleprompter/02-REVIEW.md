---
phase: 02-full-teleprompter
reviewed: 2026-11-20T00:00:00Z
depth: standard
files_reviewed: 16
files_reviewed_list:
  - .luacheckrc
  - Bindings.xml
  - Core.lua
  - DB.lua
  - Dev/TestStories.lua
  - Echo.lua
  - Entry.lua
  - Minimap.lua
  - Player.lua
  - Sender.lua
  - Stories/Starter.lua
  - Story.lua
  - UI.lua
  - UI_Sheet.lua
  - UI_Window.lua
  - lmtyas.toc
  - tools/check_static.py
findings:
  critical: 0
  warning: 5
  info: 5
  total: 10
status: issues_found
---

# Phase 02: Code Review Report

**Reviewed:** 2026-11-20
**Depth:** standard
**Files Reviewed:** 17 (tests/*_spec.lua, tests/wowstub.lua, tools/luatest.py only skimmed; not itemised above)
**Status:** issues_found

## Summary

The hardware-event discipline is sound. The only chat sends are `C_ChatInfo.SendChatMessage` and `PerformEmote` in `Sender.lua`. They are reached only through `Player.Next`, which is reached only from `LMTYAS_SendNext`, called from the Send button OnClick or the keybind. `Echo.lua`'s `C_Timer.After` only drives the bookkeeping rollback in `Player:EchoTimeout`, which never sends. No global leaks beyond the intended ones. `Story.Split` and the UTF-8 cut logic were traced and are correct: they terminate, never exceed `max`, and never cut inside a code point. Findings are mainly real-client-vs-stub mismatches in the ScrollBox usage and a few edge-case robustness gaps.

No critical issues found.

## Warnings

### WR-01: `ReinitializeFrames()` does not recompute row extents, but extents depend on mutable state

**File:** `UI.lua:219-233` (extent calculator), `UI.lua:292` (Refresh "sent"/nav path), `UI.lua:464-466` (EDIT_CHANGED)
**Issue:** This is the same class of bug as the one fixed in 818d6b0. The extent calculator depends on state that changes without the element count changing:
- `isEditable(index, row)` depends on the cursor, which sets the Edit-button width reduction and the `EDIT_H + 6` minimum height.
- The override text length and the `(edited)` tag change the wrapped height.
- `ByteFlag(r, override)` adds `FLAG_H`.

After a send, prev, skip or jump (and after `SetOverride`), `Refresh` and the EDIT_CHANGED hook call only `ReinitializeFrames()`. That re-runs the initializer, which re-anchors the text with the `-(EDIT_W+6)` right inset for the new current row. It does not re-run the extent calculator (the stub cannot distinguish the two). The result is that the new current row keeps its old, wider-measured height, so its text, now wrapped narrower, can overflow or clip into the next row. The previously current row keeps extra space. An override that changes line count has the same problem. The UAT passed on short story lines, where wrapping rarely changes.
**Fix:** Do a full update before reinitializing wherever state that feeds extents changes:
```lua
local function relayoutRows()
  UI.list:FullUpdate(ScrollBoxConstants.UpdateImmediately)
  UI.list:ReinitializeFrames()
end
```
Use it in the `else` branch of `Refresh` and in the EDIT_CHANGED handler. Keep `SetDataProvider` for load/restart/resume.

### WR-02: `Player.Resume` throws when the default story is not in the library

**File:** `Player.lua:172-174`
**Issue:** The `else` branch calls `loadStory(ns.Library[ns.DEFAULT_STORY_ID])` unguarded. If `Stories/Starter.lua` failed validation, `Story.Register` prints and skips it. If a user disables the story file, `loadStory(nil)` errors in `BuildPlaylist` → `LinearLines(nil)`. It errors after `story = s` has already been assigned `nil`, so state stays consistent (`no_story`). But `Resume` aborts through SafeCall, and `CURSOR_CHANGED` / `saveResume` never fire, so `UI:Refresh(nil)`'s "No story loaded" error path is never reached with an explanatory status. The UI also fires a Lua error on every login.
**Fix:**
```lua
local def = ns.Library[ns.DEFAULT_STORY_ID]
if def then loadStory(def) else
  story, rows = nil, {}
  ns.Events:Fire("CURSOR_CHANGED", Player.State(), nil, "resume")
  return false
end
```

### WR-03: 1.5 s echo timeout can roll back a line that was actually delivered, inviting a duplicate

**File:** `Echo.lua:13`, `Player.lua:351-372`
**Issue:** The timeout was set from a probe's maximum of 0.56 s, but real latency and server spikes (world lag, high ping) can exceed 1.5 s. The line was then delivered, but the cursor snaps back, the row turns red, and the status says "Not sent ... press again to retry". The teller presses again and the whole campfire hears the line twice. The late-echo path (`ConfirmEcho`, "late") corrects the cursor, but only if the teller has not pressed in between. A cursor-only rollback also leaves a misleading "failed" state for a line that was heard.
**Fix:** Raise the timeout (3-4 s). More importantly, soften the copy for `no_echo` to "may not have been sent" rather than asserting failure, and consider not auto-reverting the cursor, only flagging the row as unconfirmed.

### WR-04: Uncommitted inline edit is silently discarded on any cursor change, and the editor can be orphaned on row recycle

**File:** `UI.lua:350-353`, `UI.lua:181-184`
**Issue:** Two related problems.
1. Every `CURSOR_CHANGED` calls `UI:EndEdit()` first. That includes the Send button, a keybind press, or a row click (JumpTo), so text typed but not yet committed with Enter is dropped without notice. The teller is typing a live improvisation, which is the core use case.
2. In the initializer, when a row is reused for a different element (scrolling while editing), `if UI.editBox:GetParent() == row then UI.editBox:Hide()` hides the EditBox while `UI.editingIndex` is still set. The editor vanishes and `editingIndex` stays stale, and the extent calculator keeps reserving `EDIT_EXTENT` for that element.
**Fix:** For (1), commit a valid edit (`commitEdit()`) before ending, or at least show "edit discarded" in the status. For (2), only hide when `element.index ~= UI.editingIndex` and also keep a single source of truth (e.g. call `EndEdit` on scroll, or re-attach the box when the editing element becomes visible again).

### WR-05: `/lmtyas` lowercases the whole message before dispatch

**File:** `Core.lua:64`
**Issue:** `msg = strtrim(string.lower(msg or ""))` lowercases the arguments as well as the subcommand. Today the handlers (`load d:long`, `minimap`) are case-insensitive by luck. Any future subcommand that takes case-sensitive data (story IDs such as an imported `u:MyStory`, import strings) will receive mangled input. Dev's `load` already lookups `ns.Library[rest]` with a lowercased ID, so a story id with capitals can never be loaded via slash.
**Fix:** Lowercase only the subcommand:
```lua
msg = strtrim(msg or "")
local first, rest = msg:match("^(%S+)%s*(.*)$")
local handler = first and ns.SlashHandlers[first:lower()]
```
(and keep the empty / "toggle" check on `msg:lower()`).

## Info

### IN-01: `Story.Sanitize` removes newlines/tabs without substituting a space

**File:** `Story.lua:142`
**Issue:** Control bytes, including `\n` and `\t`, are stripped, so "one\ntwo" becomes "onetwo". Validation rejects control bytes in authored text, so it only affects future import/edit paths (and the 255-byte `Split` of imported text). Merged words would be a silent data change.
**Fix:** Replace `[%z\1-\31\127]` with a space (then collapse), and strip `|` separately.

### IN-02: Dead `|`-escaping branch in `Sheet.Format`

**File:** `UI_Sheet.lua:503-505`
**Issue:** `validateBackground` rejects any `|` in headings and text, so `gsub("|", "||")` can never fire for validated stories. It also documents an escape rule that may not match EditBox display behaviour, since the in-game rendering of `||` was never verified.
**Fix:** Remove it, or keep it only if unvalidated stories can reach Sheet.

### IN-03: `DB:Init` leaves the event registered if it throws

**File:** `Core.lua:57-59`
**Issue:** `frame:UnregisterEvent("ADDON_LOADED")` runs after `ns.DB:Init()`. If any DB_READY listener errors, SafeCall isolates it, but an error in `Init` itself before `Fire` leaves `ns.DB.charDb` nil and the event registered (harmless but untidy). Unregister before init, or guard.
**Fix:** Move the `UnregisterEvent` call above `ns.DB:Init()`.

### IN-04: `check_static.py` comment stripper is naive

**File:** `tools/check_static.py:16-18`
**Issue:** `--[^\n]*` also matches `--` inside string literals (e.g. a Copy string containing " -- "), truncating the rest of that line and hiding any forbidden token that follows. It also does not scan for `C_ChatInfo.SendChatMessage` (the bare-call regex excludes `.`-qualified calls) in files outside the `NO_SEND_FILES` set (UI.lua, Entry.lua, UI_Sheet.lua, UI_Window.lua, Player.lua), so the "sends only from Sender" invariant is not enforced for them.
**Fix:** Add a repo-wide check that `SendChatMessage|PerformEmote` appear only in `Sender.lua` (and Dev/), and use a small Lua tokenizer or a string-aware regex for comment stripping.

### IN-05: RESUME_NOTICE prints during ADDON_LOADED

**File:** `Entry.lua:428-434`, `Player.lua:178-180`
**Issue:** `DB_READY` (and so `Resume` and its `print`) runs inside `ADDON_LOADED`, before `PLAYER_LOGIN`. On login, chat frames may not yet display or retain addon output, so the "Story was updated / changed" notice can be lost when the window is hidden. The in-window status still shows it.
**Fix:** Defer the print to `PLAYER_LOGIN` (when not in `/reload`), or store a pending notice and print it on first show. Do not use `C_Timer` in the send path; this one is display only.

---

_Reviewed: 2026-11-20_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: standard_
