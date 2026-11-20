# Phase 2: Full Teleprompter - Pattern Map

**Mapped:** 2026-11-20
**Files analyzed:** 19 new or modified
**Analogs found:** 19 / 19 (4 are only partial, since the ScrollBox list, resize grip and minimap button have no in-repo analog)

Line numbers refer to the files as they are on `main` today. The Phase 1 codebase is small (Core 68, DB 20, Story 103, Sender 55, Player 65, UI 181, Entry 69 lines), so most files are modified in place and the analog is the file itself.

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|-------------------|------|-----------|----------------|---------------|
| `Story.lua` (mod: Split, BuildPlaylist, Fingerprint, background validation, sendable check) | model/utility | transform | `Story.lua` itself (Sanitize, Validate, DisplayText) | exact |
| `Stories/Starter.lua` (mod: `background` sections) | data | static | `Stories/Starter.lua` | exact |
| `DB.lua` (mod: `LMTYAS_CharDB`, ui/minimap defaults) | config/persistence | CRUD | `DB.lua:Init` | exact |
| `Core.lua` (mod: pcall-wrapped listeners, WR-04) | utility | event-driven | `Core.lua:15-41` | exact |
| `Sender.lua` (mod: guarded pre-check, blocked flag, text override) | service | request-response | `Sender.lua:Send` | exact |
| `Player.lua` (mod: Prev/Skip/JumpTo/edit/pending/rollback/resume) | service/state | event-driven | `Player.lua` | exact (extend) |
| `UI.lua` (rewrite body to ScrollBox list, grip, edit, confirm) | component | event-driven | `UI.lua` (frame, COLORS, status, event subscribers) | role-match |
| `UI_Sheet.lua` (new, optional split; background panel) | component | event-driven | `UI.lua` frame and `Toggle/Show/Hide` | role-match |
| `Minimap.lua` (new) | component | event-driven | `UI.lua` (DB_READY, Toggle) plus `Entry.lua` compartment funcs | partial |
| `Entry.lua` (mod: `LMTYAS_Prev/Skip/Restart`, copy, BINDING_NAME_*) | controller (global handlers) | request-response | `Entry.lua:LMTYAS_SendNext` | exact |
| `Bindings.xml` (mod: new binds, `category`) | config | request-response | `Bindings.xml` | exact |
| `lmtyas.toc` (mod: SavedVariablesPerCharacter, new files) | config | n/a | `lmtyas.toc` | exact |
| `.luacheckrc` (mod: new globals) | config | n/a | `.luacheckrc` | exact |
| `tools/check_static.py` (mod: SV check, C_Timer allowlist) | test/tooling | batch | itself | exact |
| `tests/wowstub.lua` (mod: geterrorhandler, issecretvalue, CHAT_MSG fire, timers) | test | transform | itself | exact |
| `tests/story_spec.lua` (mod: Split/Playlist/Fingerprint/background) | test | transform | itself | exact |
| `tests/sender_player_spec.lua` (mod/new: cursor, pending, rollback) | test | event-driven | itself | exact |
| `tests/ui_spec.lua` (mod: new UI and entry behaviour) | test | event-driven | itself | exact |
| `tools/build.py` | tooling | batch | n/a, derives from TOC | no change needed |

## Pattern Assignments

### `Story.lua` (model, transform)

**Analog:** `Story.lua`

**Namespace and module pattern** (lines 1-4):
```lua
local _, ns = ...
local Story = {}
ns.Story = Story
```

**Pure helper pattern to copy for Split and Fingerprint** (lines 117-120):
```lua
-- Removes "|" (FontString escape introducer) and control bytes.
function Story.Sanitize(text)
  return (tostring(text):gsub("[|%z\1-\31\127]", ""))
end
```

**Validator pattern** (lines 122-162): `fail(msg)` helper, an `errors` list, a `warnings` list, a `where = "line "..i..": "` prefix. Extend this way:
- Add a check that at least one line in the start node is sendable (WR-02). Use `fail("story has no sendable line")` after the loop, or append to `errors`.
- Add an optional `background` shape check next to the existing field checks (lines 126-134). Each entry must be a table with a string `heading` and a non-empty string `text`. Cap the total size (RESEARCH Pitfall 7, about 20 KB). Stay on schema 1.
- The over-limit branch at lines 155-156 already emits a warning. It stays a warning, and BuildPlaylist turns it into split rows (WR-01).
```lua
elseif #text > Story.MAX_BYTES then
  warnings[#warnings + 1] = where .. "text is " .. #text .. " bytes (over " .. Story.MAX_BYTES .. ")"
```

**DisplayText to extend** (lines 183-191) so it takes an override text and a `(i/n)` split suffix:
```lua
function Story.DisplayText(line, playerName)
  if line.kind == "emote" then
    return (playerName or "") .. " " .. line.text
  elseif line.kind == "anim" then
    return Story.ANIM_NAMES[line.token]
  end
  return line.text
end
```

**New functions** (no in-repo analog; use RESEARCH Patterns 2 and 8 verbatim): `Story.Split(text, max)`, `Story.BuildPlaylist(story)` (rows `{kind, text|token, src, part, parts, split}`), `Story.Fingerprint(lines)` (the `% 4294967296` polynomial hash). `Story.LinearLines` (lines 175-177) stays, since the fingerprint runs over the original lines.

---

### `Sender.lua` (service, request-response)

**Analog:** `Sender.lua` (55 lines)

**Result-table contract to keep** (lines 203-246). Every path returns `{ ok, sent, kind, reason, detail }`:
```lua
return { ok = false, sent = false, kind = kind, reason = "lockdown" }
...
return { ok = true, sent = true, kind = kind }
```

**WR-03 fix: the unguarded call to replace** (line 213):
```lua
if C_ChatInfo.InChatMessagingLockdown() then
```
Replace it with the guarded `chatBlockedReason()` from RESEARCH Pattern 3. The `pcall(C_ChatInfo.InChatMessagingLockdown)` call has an existence check. Return `reason = "lockdown"` or `"restricted"`.

**pcall pattern to copy** (lines 241-245):
```lua
local pok, err = pcall(C_ChatInfo.SendChatMessage, text, chatType)
if not pok then
  return { ok = false, sent = false, kind = kind, reason = "error", detail = tostring(err) }
end
```
Wrap it in the `inSend` / `blockedDuringSend` bracket (RESEARCH Pattern 3). On `blockedDuringSend`, return `reason = "blocked"`. Register the listener through `ns.RegisterEvent("ADDON_ACTION_BLOCKED", ...)` as in `Core.lua:7-13`.

**Note path to remove** (lines 206-208): `Sender.Send` returning ok for a note. Player must never call Sender for notes (RESEARCH anti-pattern).

**Text override:** the text at line 236 comes from `line.text`. Player passes `{kind=, text=override}`, which needs no signature change. Keep the `Sanitize` call.

**Static-check constraint:** Sender stays timer-free. `tools/check_static.py` forbids `C_Timer` in all root `.lua` files, so the echo timeout belongs in a new module or in Player, and the check needs an allowlist (see the `check_static.py` section).

---

### `Player.lua` (service, event-driven)

**Analog:** `Player.lua` (65 lines). Extend it in place.

**Module-local state and State() accessor** (lines 8-23):
```lua
local story, lines, index
function Player.State()
  if not story then
    return { index = 1, total = 0, finished = false }
  end
  return { storyId = story.id, title = story.title, index = index, total = #lines,
           line = lines[index], nextLine = nextLineOf(), finished = index > #lines }
end
```
The state shape becomes the playlist: `lines` becomes `rows` from `Story.BuildPlaylist`, `index` is a playlist index (`#rows+1` means finished), and add `firstSendable`, `overrides`, `rowStatus` (failed or unconfirmed) and `navGen`.

**Event-fire contract to keep** (lines 15, 52-54, 74):
```lua
ns.Events:Fire("CURSOR_CHANGED", Player.State(), result, cause)   -- cause: load|sent|restart|...
ns.Events:Fire("SEND_FAILED", Player.State(), result)
```
New causes and events: `"prev"`, `"skip"`, `"jump"`, `"rollback"`, `SEND_CONFIRMED`, `EDIT_CHANGED`, `RESUME_NOTICE`. UI is a pure subscriber.

**Next() skeleton to modify** (lines 284-301): guard `not story` returns `reason="no_story"`, and `index > #lines` returns `reason="finished"`. Both stay. Add:
- A pending record before the Sender call (say or emote only).
- On `result.ok`, `index = nextSendable(index)` and clear `overrides[acted]`.
- On not ok, do not advance, drop the pending record and fire `SEND_FAILED`.

**DB_READY load hook** (lines 309-311) becomes load plus resume:
```lua
ns.Events:On("DB_READY", function()
  Player:Load(ns.DEFAULT_STORY_ID)
end)
```
Resume reads `LMTYAS_CharDB.resume` after DB_READY, validates the shape, and runs the fingerprint remap (RESEARCH Pattern 8). Write the resume record on each cursor change.

**Note:** the existing mix of `Player.Next()` and `Player:Load(...)` call styles. `Load(_, storyId)` takes a colon-style self. Keep it, because the tests call `P:Next()` and `P:Restart()`.

**Echo handling:** `ns.RegisterEvent("CHAT_MSG_SAY"/"CHAT_MSG_EMOTE", ...)` with the `issecretvalue` guard. Add `issecretvalue` stub and `UnitGUID` use as in `tests/wowstub.lua:357`. The `ECHO_TIMEOUT = 1.5` constant lives with the timer (see Shared Patterns, Timers).

---

### `Core.lua` (utility, event-driven; WR-04)

**Analog:** `Core.lua`

**Current dispatch loops with no isolation** (lines 15-21 and 35-41):
```lua
for i = 1, #list do
  list[i](event, ...)
end
...
for i = 1, #list do
  list[i](...)
end
```
Wrap each call as `xpcall(list[i], geterrorhandler(), event, ...)`. Use a pcall-safe variant, because Lua 5.1 `xpcall` has no extra arguments. Use a closure: `local fn = list[i]; xpcall(function() fn(event, ...) end, geterrorhandler())`. Apply it to both `ns.RegisterEvent` dispatch and `ns.Events:Fire`. Add a `geterrorhandler` stub in `tests/wowstub.lua` that records into `WowStub.errors`.

**ADDON_LOADED pattern** (lines 46-52): `ns.Events:Fire("ADDON_LOADED_PRE")`, then `ns.DB:Init()`. Keep the order. Per CLAUDE.md, never touch SavedVariables at file scope.

---

### `DB.lua` (persistence, CRUD)

**Analog:** `DB.lua:Init` (lines 75-88)

**Defensive init pattern to copy for `LMTYAS_CharDB`, `ui` and `minimap`:**
```lua
-- SavedVariables are user-editable: never trust their shape.
if type(LMTYAS_DB) ~= "table" then
  LMTYAS_DB = {}
end
if type(LMTYAS_DB.schema) ~= "number" then
  LMTYAS_DB.schema = SCHEMA
end
self.db = LMTYAS_DB
ns.Events:Fire("DB_READY")
```
Add the same for `LMTYAS_CharDB` (type check, then `self.charDb`), plus `type(LMTYAS_DB.ui) ~= "table"` and `type(LMTYAS_DB.minimap) ~= "table"` defaults. Validate every field's type and range on read. Do not bump `SCHEMA`. Add `LMTYAS_CharDB` to `.luacheckrc` globals and to `tests/*` globals.

---

### `UI.lua` (component, event-driven)

**Analog:** `UI.lua` (181 lines). Keep the skeleton, replace the body.

**Keep as is:**
- Namespace and frame creation (lines 3-19): `BasicFrameTemplateWithInset`, `SetMovable`, `RegisterForDrag`, `SetClampedToScreen`, `TitleText` guard, and `tinsert(UISpecialFrames, ...)`.
- COLORS and status helpers (lines 76-94), including the `lastStatus` / `setBaseStatus` logic. Extend with a `warning` or `orange` colour key.
- Event subscription block (lines 156-172):
```lua
ns.Events:On("CURSOR_CHANGED", function(state, result, cause)
  UI:Render(state, result, cause)
end)
ns.Events:On("SEND_FAILED", function(state, result)
  UI:Render(state, result, "failed")
  setBaseStatus(ns.Copy.errors[result.reason] or ns.Copy.errors.error, "error")
end)
UI.sendButton:SetScript("OnClick", function() LMTYAS_SendNext() end)
```
- Show/Hide/Toggle API (lines 174-179) and the `frame:Hide()` at load.

**Replace:** the single-line `badgeText`/`lineText`/`nextText` block (lines 24-49) with ScrollBox + scrollbar + `CreateScrollBoxListLinearView` + `SetElementInitializer("Button", fn)` + extent calculator (RESEARCH Pattern 4; there is no in-repo analog). Row visuals read `Player.State()` and are refreshed through `ReinitializeFrames()` on `CURSOR_CHANGED` and `SEND_FAILED`.

**WR-02 fix at line 112-113:** `local line = state.line or ns.Story.LinearLines(...)[state.total]` followed by `line.kind` crashes on an empty story. Render must tolerate a nil row.

**Badge colours** (line 101) to reuse for rows: `BADGE_COLORS = { SAY = NORMAL_FONT_COLOR, ..., NOTE = GRAY_FONT_COLOR }`. Display text for rows goes through `ns.Story.DisplayText(row, UnitName("player"))`.

**Geometry:** replace the fixed `SetSize(400, 272)` and `SetPoint("CENTER", 0, 120)` (lines 8-9) with defaults. Restore from `LMTYAS_DB.ui` on `DB_READY` (RESEARCH Pattern 5). `OnDragStop` (line 14) becomes a function that calls `StopMovingOrSizing` and then saves. Resize grip: RESEARCH Pattern 5.

**Restart confirm:** the existing `UI.restartButton:SetScript("OnClick", function() ns.Player:Restart() end)` (line 171) becomes `LMTYAS_Restart()` (see Entry). Define `StaticPopupDialogs["LMTYAS_RESTART"]` per RESEARCH "Restart confirm".

**Visual-only rule:** keep all frame and style code in UI files, driven only by `ns.Events`, so Phase 4.1 can restyle without touching Story, Player or Sender.

---

### `UI_Sheet.lua` (component, event-driven; optional split)

**Analog:** `UI.lua` lines 6-19 (frame creation) and 174-179 (Show/Hide/Toggle). No in-repo analog for the read-only EditBox, so use RESEARCH Pattern 7.

Child of `UI.frame`, anchored `TOPLEFT` to `frame` `TOPRIGHT`. Escape `|` as `||` on display. If a file is added, list it in `lmtyas.toc` after `UI.lua`, and add its globals to `.luacheckrc`.

---

### `Minimap.lua` (component, event-driven)

**Analog (partial):** the `ns.Events:On("DB_READY", ...)` pattern from `Player.lua:309` for restoring position, `ns.UI:Toggle()` as used in `Entry.lua:238`, and `ns.SlashHandlers` for a `/lmtyas minimap` subcommand:
```lua
ns.SlashHandlers = {}   -- Core.lua:44; Core.lua:61-65 dispatches msg to ns.SlashHandlers[first](rest)
```
Create the button as a direct child of `Minimap` with a stable global name `LMTYASMinimapButton` (add it to `.luacheckrc`). Drag math and the textures are in RESEARCH Pattern 10. The AddOn Compartment functions in `Entry.lua:234-250` stay unchanged.

---

### `Entry.lua` (global handlers, request-response)

**Analog:** `Entry.lua` lines 1-6 and 208-228.

**Binding names and header** (lines 1-4):
```lua
BINDING_HEADER_LMTYAS = "Let Me Tell You A Story"
BINDING_NAME_LMTYAS_TOGGLE = "Show / hide window"
BINDING_NAME_LMTYAS_SEND_NEXT = "Send next line"
```
Add `BINDING_NAME_LMTYAS_PREV`, `_SKIP` and `_RESTART`.

**Global handler pattern to copy for Prev/Skip/Restart** (lines 209-228): a synchronous call to Player, followed by a `print` of the result only when `not ns.UI:IsShown()`:
```lua
function LMTYAS_SendNext()
  local before = ns.Player:State()
  local result = ns.Player:Next()
  if not ns.UI:IsShown() then
    if result.ok then print(ns.Copy.hiddenSent:format(result.index, before.total)) ...
    else print("lmtyas: " .. (ns.Copy.errors[result.reason] or ns.Copy.errors.error)) end
  end
  return result
end
```
`LMTYAS_Restart()` is the confirm-or-restart entry (see RESEARCH "Restart confirm").

**Copy table to extend** (lines 189-206). Remove `note` and `noteLabel` ("Continue", D-07). Add status strings for `blocked`, `no_echo`, `late`, `unconfirmed`, resume notices (`Story was updated — resumed at line %d`, `Story changed — starting from the beginning`) and the Restart prompt. Add `errors.blocked` and `errors.restricted` to the `errors` map (line 200). Keep the em-dash escape style `\226\128\148`, since the file avoids raw non-ASCII.

**WR-05 hidden-print caveat:** line 213-225 prints `sent line %d/%d` when hidden. With rollback, the hidden print should not claim delivery. Rephrase it as "sent" only after the echo, or keep it as "pressed" (planner's decision).

---

### `Bindings.xml` (config)

**Analog:** `Bindings.xml` (19 lines). Current form (lines 2-8):
```xml
<Binding name="LMTYAS_TOGGLE" header="LMTYAS">
  LMTYAS_Toggle()
</Binding>
<Binding name="LMTYAS_SEND_NEXT">
  LMTYAS_SendNext()
</Binding>
```
Add `category="BINDING_HEADER_LMTYAS"` to every binding, add `LMTYAS_PREV`, `LMTYAS_SKIP` and `LMTYAS_RESTART` (RESEARCH Pattern 9). Keep the `<!--@do-not-package@-->` probe block (lines 9-19) and give its entries the same category. `tools/check_static.py` parses this file as XML, so keep it well-formed.

---

### `lmtyas.toc` (config)

**Analog:** `lmtyas.toc`. Current relevant lines:
```
## SavedVariables: LMTYAS_DB

Core.lua
DB.lua
Story.lua
Stories\Starter.lua
Sender.lua
Player.lua
UI.lua
Entry.lua
```
Add `## SavedVariablesPerCharacter: LMTYAS_CharDB` right after the SavedVariables line. Add new files (`UI_Sheet.lua`, `Minimap.lua`) after `UI.lua` and before `Entry.lua`, using backslash paths. `tools/build.py` and `tools/luatest.py:toc_lua_files` derive the file list from the TOC, so load order in tests follows this order. Keep the `#@do-not-package@` block for `Dev\Probe.lua`.

---

### `tools/check_static.py` (tooling)

**Constraint found:** line 8 forbids `C_Timer` in every root `*.lua` (scan covers `ROOT.glob("*.lua")` plus `Stories/`, lines 46-50, and `SKIP_DIRS` only skips `Dev, tests, tools, ...`):
```python
FORBIDDEN = ["C_Timer", "NewTicker", "NewTimer", "OnUpdate", "coroutine", "DoEmote", "loadstring"]
```
The echo timeout uses `C_Timer.After`, so add an allowlist, for example `TIMER_ALLOWED = {"Echo.lua"}` (a new small module, or Player.lua), and exempt only `C_Timer` for those files. Keep Sender.lua strictly timer-free. Also line 30 requires the SavedVariables line to be exactly `LMTYAS_DB`. This still holds if `SavedVariablesPerCharacter` is a separate directive, since the check matches the prefix `## SavedVariables:`. Add a check for the per-character line. `OnUpdate` is also forbidden, so ScrollBox and the minimap drag must not use an `OnUpdate` script (use `OnDragStart` plus `GetCursorPosition` on `OnMouseUp` or the Blizzard minimap-drag approach with care).

---

### `tests/wowstub.lua` (test harness)

**Analog:** itself.

**Frame stub** (lines 258-296): a `frameMT.__index` that returns a no-op function for any unknown method, plus recorded `SetScript`, `Show`/`Hide`, `SetText` and `SetEnabled`. New frame methods used by the list (`SetResizable`, `SetResizeBounds`, `StartSizing`) are covered by the no-op fallback. Things that return values need explicit stubs: `GetWidth`/`GetHeight`/`GetPoint`/`GetStringHeight` (return numbers), `CreateDataProvider`, `CreateScrollBoxListLinearView`, `ScrollUtil`, `ScrollBoxConstants`, `StaticPopup_Show`, `StaticPopupDialogs = {}`, `YES`, `NO`, `Minimap`.

**Timer pattern** (lines 327-347): `WowStub.timersForbidden = true` by default and `WowStub.RunTimers()`. Rollback specs set `WowStub.timersForbidden = false`, then run `WowStub.RunTimers()`. Keep one spec asserting that `Sender.Send` never schedules a timer.

**Additions needed:** `geterrorhandler` recording into `WowStub.errors`, `issecretvalue` (returns false), a helper to fire `CHAT_MSG_SAY` with the payload `(text, ..., guid at position 12)`. `WowStub.Fire` (lines 302-308) already dispatches to frames that registered the event, so `ns.RegisterEvent` handlers receive it. `UnitGUID` returns `"Player-0000-00000000"` (line 357). Add the `ADDON_ACTION_BLOCKED` helper, which sets a flag inside the `C_ChatInfo.SendChatMessage` stub to simulate the synchronous event.

---

### Test specs (test, event-driven or transform)

**Analogs:** `tests/story_spec.lua`, `tests/sender_player_spec.lua`, `tests/ui_spec.lua`. All run under lupa via `tools/luatest.py`, and each spec starts with `local _, ns = ...`.

**Setup idiom** (sender_player_spec.lua lines 9-11, ui_spec.lua lines 3-4):
```lua
LMTYAS_DB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")
```
Also set `LMTYAS_CharDB = nil` for the new per-character table.

**Assertion idiom:** `T.eq(actual, expected, "label")` and `T.ok(cond, "label")`.

**Story helper** (story_spec.lua lines 7-9):
```lua
local function mk(lines)
  return { id = "t:x", schema = 1, rev = 1, title = "T", start = "main", nodes = { main = { lines = lines } } }
end
```
Reuse it for Split, Playlist, all-notes, empty-story and background validation specs. Add tests for 2-byte and 4-byte characters straddling byte 255 (RESEARCH Pattern 2).

**Walk idiom to rewrite** (sender_player_spec.lua lines 19-49): the walk iterates `lines` and asserts `n` chat calls per press. Update it so that notes consume no press (D-07). Notes now pass automatically, so a walk iterates over sendable rows. The old assertions at lines 27-30 (`note zero calls`, `r.index == i`) must change, as must the `ui_spec.lua` hidden-press loop (lines 8-17, `if line.kind == "note"`) and the `Copy.noteLabel` references.

**Existing specs that will break and need rewriting:** the sender_player_spec note walk, ui_spec hidden-print loop and `LMTYAS_SendNext` copy checks, and the starter line-count check at story_spec.lua lines 17-24 (`#lines >= 8 and <= 12`) if the starter changes.

## Shared Patterns

### Namespace and module header
**Source:** every addon file (`Story.lua:1`, `Player.lua:1`, `UI.lua:1`)
**Apply to:** all new `.lua` files
```lua
local _, ns = ...
```
Modules attach to `ns` (`ns.Story`, `ns.Player`, `ns.UI`). They never create globals, except the binding and compartment handlers in `Entry.lua`.

### Event bus (ns.Events) and WoW event registration
**Source:** `Core.lua:7-13` and `24-41`
**Apply to:** Player, UI, Minimap, UI_Sheet
```lua
ns.RegisterEvent("PLAYER_TARGET_CHANGED", function() ... end)   -- WoW events
ns.Events:On("CURSOR_CHANGED", function(state, result, cause) ... end)  -- in-addon events
ns.Events:Fire("CURSOR_CHANGED", Player.State(), result, cause)
```
Layering rule: Story, Player and Sender never touch frames. UI subscribes.

### Result-table error contract
**Source:** `Sender.lua:203-246`
**Apply to:** Sender, Player, Entry copy lookups
`{ ok, sent, kind, reason, detail }`, with `ns.Copy.errors[result.reason] or ns.Copy.errors.error` as the lookup in UI.lua line 163 and Entry.lua line 224. New reasons (`blocked`, `restricted`, `no_echo`) need an entry in `ns.Copy.errors`.

### Untrusted SavedVariables
**Source:** `DB.lua:75-88`
**Apply to:** DB, Player resume, UI geometry restore, Minimap position
Check type and range of every field on read and fall back to defaults. Never read or write at file scope. Initialize in `ADDON_LOADED` through `DB_READY`.

### Sanitization
**Source:** `Story.lua:117-120` (`Story.Sanitize`)
**Apply to:** Split input, edit-box commit, any text sent to chat. Escape `|` as `||` for anything displayed in an EditBox or FontString.

### Hardware-event send path (no timers)
**Source:** `Entry.lua:208-228` and `Sender.lua:196-198`
**Apply to:** Sender, Player.Next, Entry globals, UI buttons
One synchronous Player-to-Sender call per press inside the handler. `C_Timer` is allowed only for the echo-timeout bookkeeping, and never sends or retries (see `check_static.py` section for the allowlist).

### Test harness idiom
**Source:** `tests/wowstub.lua`, `tools/luatest.py`
**Apply to:** all specs. The test load order follows the TOC (`luatest.py:toc_lua_files`), so new files must be listed in the TOC to be loaded.

## No Analog Found

Planner should use RESEARCH.md patterns for these.

| File / Feature | Role | Data Flow | Reason |
|----------------|------|-----------|--------|
| ScrollBox list in `UI.lua` | component | event-driven | Phase 1 UI is a fixed FontString layout. Use RESEARCH Pattern 4. |
| Resize grip and geometry persistence | component | CRUD | No resizing exists. RESEARCH Pattern 5. |
| Inline row EditBox | component | event-driven | No EditBox exists. RESEARCH Pattern 6. |
| Read-only selectable sheet | component | transform | RESEARCH Pattern 7. |
| `StaticPopupDialogs` confirm | component | request-response | None in repo. RESEARCH "Restart confirm". |
| Minimap button | component | event-driven | Only the Compartment entry exists. RESEARCH Pattern 10. |
| `Story.Split`, `Story.Fingerprint` | utility | transform | New pure algorithms. RESEARCH Patterns 2 and 8. |
| Echo matching, pending FIFO, rollback | service | event-driven | Nothing similar. RESEARCH Pattern 3. |

## Metadata

**Analog search scope:** repository root `*.lua`, `Stories/`, `tests/`, `tools/`, `Bindings.xml`, `lmtyas.toc`, `.luacheckrc`. `Dev/Probe.lua` (584 lines) was not read, because it is dev-only and excluded from release builds.
**Files scanned:** 20
**Pattern extraction date:** 2026-11-20
