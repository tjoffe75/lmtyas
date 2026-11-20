---
phase: 01-probe-first-campfire-line
depth: standard
files_reviewed: 12
findings: {critical: 0, warning: 5, info: 4, total: 9}
status: issues_found
---

# Phase 01 Code Review

The reviewer did not run the test suite. It also did not read the tests, `tools/check_static.py`, `tools/luatest.py`, `Stories/Starter.lua` or the full probe report. The probe report was only searched with grep.

## Key concerns

| Concern | Result |
|---|---|
| Synchronous sends | ✓ `Sender.Send` calls `SendChatMessage` or `PerformEmote` directly in the button or keybind stack. It uses no timers and has no retry or queue. |
| One chat action per press | ✓ `Player.Next` calls `Sender.Send` exactly once. |
| No SavedVariables at file scope | ✓ `LMTYAS_DB` is only read in `DB:Init`, which runs from `ADDON_LOADED`. |
| PerformEmote return value ignored | ✓ This follows the probe report. |
| No accidental globals | ✓ The globals in `.luacheckrc` match the ones the code defines. |
| No probe code in the release build | ✓ `build.py` strips the `Dev\Probe.lua` TOC block and the `LMTYAS_PROBE_*` bindings. The release zip is built from an allowlist taken from the TOC. |

## Warnings

### WR-01: Lines over 255 bytes are sent without a check, and the story can get stuck
- **Where:** `Sender.lua:45-54`, `Story.lua:67-69`
- **Problem:** `Story.Validate` only warns about lines over 255 bytes, and `Register` ignores the warning. `Sender.Send` then sends the text unchanged.
- **Effect:** The client either truncates the line silently while the status says "Sent", or rejects it. If it rejects the line, the cursor never advances, so every press resends the same line.
- **Fix:** In the sender, either refuse the line with `reason="too_long"` or split it at a UTF-8 boundary. Make `Validate` treat an over-length line as an error, or handle it explicitly in the sender.

### WR-02: An empty story crashes the UI
- **Where:** `UI.lua:112-113`, `Story.lua:44`
- **Problem:** `Validate` accepts `lines = {}`. The story is then finished with a total of 0, `line` is nil, and `line.kind` throws in `UI:Render` on `CURSOR_CHANGED` during load.
- **Fix:** Require at least one line in `Validate`, and guard against a nil `line` in `UI:Render`.

### WR-03: `C_ChatInfo.InChatMessagingLockdown` is called without a guard
- **Where:** `Sender.lua:22`
- **Problem:** The probe code guards this call, which suggests the function may be missing on some clients. If it is missing, the press handler throws before anything is sent.
- **Fix:** Check that the function exists before calling it, or wrap the call in `pcall`.

### WR-04: One failing listener stops all the others
- **Where:** `Core.lua:35-41`, `Core.lua:18-20`
- **Problem:** `Events:Fire` and the event dispatcher call listeners without `pcall`. If one listener throws, the listeners after it never run.
- **Fix:** Call each listener through `pcall`, and report the error with `geterrorhandler()`.

### WR-05: Blocked sends still advance the story (known limitation)
- **Where:** `Sender.lua:50-54`
- **Problem:** `SendChatMessage` does not throw when the client blocks it, so the cursor advances and the status says "Sent" anyway.
- **Status:** The probe report accepts this for Phase 1. Move it to the Phase 2 backlog.

## Info

- **IN-01:** `Copy.errors.emote_rejected` in `Entry.lua:23` is never used.
- **IN-02:** `ANIM_TARGET_WARNING` is always false (`Sender.lua:10`). That makes `targetWarningApplies` in `UI.lua:96-99`, the warning copy and the re-render on `PLAYER_TARGET_CHANGED` dead code. Consider removing them.
- **IN-03:** When `LMTYAS_SendNext` (`Entry.lua:40-43`) gets the reason `no_story`, it falls through to "The game refused that line", which is misleading. Give it its own message.
- **IN-04:** The UI sizes 368, 400 and 272 are hard-coded numbers in `UI.lua`. Name them as constants.
