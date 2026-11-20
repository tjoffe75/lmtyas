# Phase 3: Own Stories: Import, Library & Branching - Pattern Map

**Mapped:** 2026-11-20
**Files analyzed:** 20 (7 new source, 8 modified source, 5 tests/tooling groups)
**Analogs found:** 20 / 20 (Parse.lua and the walker are new algorithms but have structural analogs)

All analogs are in the repo root (Lua 5.1, `local _, ns = ...`, no libraries). Line numbers refer to the current files.

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|-------------------|------|-----------|----------------|---------------|
| `Parse.lua` (new) | utility (pure logic) | transform | `Story.lua` (Split/Sanitize/Validate) | role-match |
| `Own.lua` (new) | service/store | CRUD + event-driven (DB_READY) | `DB.lua` + `Minimap.lua` DB_READY hook | role-match |
| `UI_Library.lua` (new) | component (window) | request-response, list render | `UI.lua` (ScrollBox list) + `UI_Window.lua` | exact (composite) |
| `UI_Import.lua` (new) | component (window) | event-driven (debounced) | `UI.lua` (editBox, frame) + `UI_Window.lua` | role-match |
| `Story.lua` (modify) | model | transform | itself (`Validate`, `BuildPlaylist`, `Fingerprint`) | exact |
| `Player.lua` (modify) | service (cursor/state) | event-driven | itself (`Prev`, `Resume`, `loadStory`) | exact |
| `DB.lua` (modify) | config/store init | CRUD | itself (per-feature table loop, line 26) | exact |
| `UI.lua` (modify) | component | event-driven render | itself (initializer, `Refresh`) | exact |
| `UI_Window.lua` (modify: generic `Window.Setup`) | utility | request-response | itself (`Save`/`Restore`) | exact |
| `Entry.lua` (modify) | controller (binds, slash, popups) | request-response | itself (`LMTYAS_Prev`, `LMTYAS_RESTART`) | exact |
| `Bindings.xml` (modify) | config | n/a | itself (lines 2-16) | exact |
| `lmtyas.toc` (modify) | config | n/a | itself | exact |
| `tools/check_static.py` (modify) | config/test tool | batch | itself (`ALLOWED`, line 11) | exact |
| `.luacheckrc` (modify, if present) | config | n/a | itself | exact |
| `Dev/TestStories.lua` (add branching story) | fixture | n/a | itself (`d:long`) | exact |
| `tests/parse_spec.lua` (new) | test | transform | `tests/story_spec.lua` | exact |
| `tests/walk_spec.lua`, `tests/branch_spec.lua` (new) | test | event-driven | `tests/nav_spec.lua` | exact |
| `tests/own_spec.lua` (new) | test | CRUD/reload | `tests/resume_spec.lua`, `tests/window_spec.lua` | exact |
| `tests/library_spec.lua`, `tests/import_ui_spec.lua` (new) | test | UI | `tests/ui_spec.lua`, `tests/sheet_spec.lua` | role-match |
| `tests/wowstub.lua` (extend) | test harness | n/a | itself | exact |

## Pattern Assignments

### `Story.lua` (modify: graph validate, Walk, GraphFingerprint, Stats)

**Analog:** itself.

**Module header / registration pattern** (lines 1-7, 175-184):
```lua
local _, ns = ...
local Story = {}
ns.Story = Story
ns.Library = ns.Library or {}
...
function Story.Register(story)
  local ok, errors = Story.Validate(story)
  if not ok then
    local id = type(story) == "table" and tostring(story.id) or "?"
    print("lmtyas: story " .. id .. " was not loaded: " .. errors[1])
    return false
  end
  ns.Library[story.id] = story
  return true
end
```
Own stories are registered with the same call (`Story.Register`) after `Parse.ToStory`.

**Validator shape to factor into `validateLines(lines, errors, prefix)`** (lines 123-173). Keep the early `fail(...)` guards (lines 127-135), then lift the per-line loop (lines 137-160) into a helper and call it per node, with sorted node names (Pitfall 4). Messages for the start node must stay `"line %d: ..."`. Per-line excerpt to move:
```lua
for i, line in ipairs(node.lines) do
  local where = "line " .. i .. ": "
  if type(line) ~= "table" or not Story.KINDS[line.kind] then
    errors[#errors + 1] = where .. "unknown kind " .. tostring(type(line) == "table" and line.kind or line)
  elseif line.kind == "anim" then
    if not isToken(line.token) then ...
```
Replace the "start-node-only sendable" check (lines 164-170) with a reachable-sendable check. Background goes through `validateBackground(story.background, errors)` (line 162, unchanged).

**Row builder to reuse in `Walk`** (`BuildPlaylist`, lines 209-228): extract the per-line body into `appendLineRows(rows, node, name)`, tagging each row with `node = name`. Keep `BuildPlaylist(story)` and `LinearLines(story)` as thin wrappers (5 test references).

**Fingerprint** (lines 192-201): keep the djb2 loop (`h * 33 + byte`, mod 2^32). `GraphFingerprint(story)` returns `Story.Fingerprint(Story.LinearLines(story))` for linear stories (Pitfall 3), otherwise hashes sorted node names, lines, choice prompt/labels/targets, `next`.

**Keep `Story.KINDS` (line 11) unchanged**: `choice` is a row kind only, not an authored kind. `BADGES` (line 20) needs a `choice` entry for row display.

---

### `Parse.lua` (new, utility, transform)

**Analog:** `Story.lua` helpers (pure functions, no WoW API). Copy these conventions:

**Header** (Story.lua line 1): `local _, ns = ...` then `local Parse = {}; ns.Parse = Parse`.

**Sanitize/Split reuse** (Story.lua lines 30-32, 97-121): call `ns.Story.Sanitize` on every content string and every quoted user token in messages (Pitfall 6); call `ns.Story.Split(text, ns.Story.MAX_BYTES)` only to count parts for the over-255 warning (D-01), never to alter authored lines.

**Anim whitelist** (Story.lua lines 14, 22-27): use `Story.ANIM_TOKENS` through a local `isToken`-equivalent (export `Story.IsAnimToken` if needed; do not duplicate the list). Match `^/(%a+)$` uppercased (RESEARCH Pattern 6 step 9).

**Trim idiom** (Story.lua line 86-88):
```lua
local function trim(s)
  return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end
```
**Line split** (RESEARCH Pattern 6): normalise BOM, `\r\n`/`\r`, tabs; iterate `(text .. "\n"):gmatch("(.-)\n")` keeping physical line numbers. Follow RESEARCH Pattern 6 classification order exactly (background mode, `@name`, `say:`/`/s`, emote, `#`, `?`, `->`, `/TOKEN`, default say).

**Output shape:** `{ nodes, background, items[], errors[], warnings[] }` with `{ line, msg }` entries; `Parse.ToStory(record)` returns `{ id, schema = 1, rev = modified, title, start = "main", nodes, background, meta = { own = true } }` that must pass `Story.Validate`.

**Background mapping** target shape is the one `validateBackground` checks (Story.lua lines 42-79): `{ { heading = "...", text = "line1\nline2" }, ... }`.

---

### `Own.lua` (new, store, CRUD)

**Analogs:** `DB.lua` (defensive init), `Minimap.lua` lines 85-90 (DB_READY hook), `Story.lua` `Register`.

**Defensive-init pattern** (DB.lua lines 9-33): never trust SavedVariables; replace non-table with fresh table, attach only when `schema <= SCHEMA`. Copy into `DB.lua` for `stories`, and treat each record defensively in `Own.RegisterAll`:
```lua
local attach = LMTYAS_DB.schema <= SCHEMA
for _, key in ipairs({ "ui", "minimap" }) do   -- add "stories"
  local t = LMTYAS_DB[key]
  if type(t) ~= "table" then
    t = {}
    if attach then LMTYAS_DB[key] = t end
  end
  self[key] = t
end
```
Note `storySeq` is a number, not a table: init it separately (`if type(LMTYAS_DB.storySeq) ~= "number" then ... end`).

**DB_READY listener** (Minimap.lua line 85, Player.lua line 389):
```lua
ns.Events:On("DB_READY", function() ... end)
```
Load order is the contract: `Own.lua` must precede `Player.lua` in the TOC (listeners fire in registration order, Core.lua lines 41-47; Pitfall 2).

**Events:** fire `ns.Events:Fire("LIBRARY_CHANGED")` on Save/Delete (same bus as `CURSOR_CHANGED`, Core.lua line 44).

**Invalid stories:** keep the record, list as flagged (Pitfall 13); do not only `print` as `Story.Register` does.

---

### `Player.lua` (modify: picks, Choose, positions, branch-aware Prev)

**Analog:** itself.

**State block** (lines 8-21): add `picks = {}` next to `overrides`, `rowStatus`, `pending`. All index-keyed state is cleared together on load/restart (lines 119-123, 233-238); add `picks` to those resets and truncate-prune on unpick (Pitfall 7).

**saveResume** (lines 24-32): extend the record; write both `cdb.resume` and `cdb.positions[story.id]`:
```lua
cdb.resume = {
  storyId = story.id, fp = storyFp, index = index,
  kind = row and row.kind or nil, text = row and row.text or nil, token = row and row.token or nil,
}
```
Add `picks = copy(picks)`, `pos`. For a parked choice row `kind = "choice"`, `text = prompt`.

**Stop rows** (lines 35-50): `NextSendable`/`PrevSendable` test `ns.Story.IsSendable(r[j].kind)`. Replace with `isStop(row)`: sendable OR (`kind == "choice"` and not `picked`). `leadStartOf` (lines 52-56) must treat resolved choice rows like `note` (lead run).

**Navigation template for `Choose`/`Prev`** (lines 269-283): all moves go through `moveTo(i, cause)` which bumps `navGen`, calls `saveResume()` and fires `CURSOR_CHANGED`:
```lua
local function moveTo(i, cause)
  index = i
  navGen = navGen + 1
  saveResume()
  ns.Events:Fire("CURSOR_CHANGED", Player.State(), nil, cause)
  return { ok = true, index = index }
end
```
`Choose(n)` returns `{ ok = false, reason = "no_choice" }` as a silent no-op (same `{ ok, reason }` result shape as `Prev`'s `at_start`, line 281). `Next` (line 192) gains a branch: if `rows[index].kind == "choice"` return `{ ok = false, sent = false, reason = "choice_pending" }` before the Sender call (line 203).

**validRecord / Resume** (lines 135-190): extend `validRecord` with picks array/integer checks and allow `kind == "choice"` without touching `Story.KINDS`; reuse the remap loop (lines 158-164) matching `kind/text/token`. The "changed" fallback (line 169) is the D-14 fallback.

**loadStory** (lines 115-124): swap `BuildPlaylist`/`Fingerprint(LinearLines)` for `Story.Walk(s, picks)` and `Story.GraphFingerprint(s)`. `Player.Load(_, storyId)` (line 126) gains an `opts` arg (`resume = true`) reading `charDb.positions[id]`.

**DB_READY** (lines 389-391) stays; relies on Own having registered first.

---

### `Entry.lua` (modify: `LMTYAS_Choose`, popups, slash, Copy)

**Analog:** itself.

**Global handler pattern** (lines 89-99, with `reportNav` lines 76-87):
```lua
function LMTYAS_Prev()
  local result = ns.Player:Prev()
  reportNav(result)
  return result
end
```
`LMTYAS_Choose(n)` copies this; picks send nothing; hidden window prints `Copy.hiddenAt` through `reportNav` (but no-op `no_choice` should stay silent: skip printing for that reason). Add `Copy.errors.choice_pending` (Copy table, lines 34-43) and extend `LMTYAS_SendNext`'s fallback (line 69) which already uses `Copy.errors[result.reason]`.

**Binding names** (lines 3-8): add a loop at file scope:
```lua
for i = 1, 9 do _G["BINDING_NAME_LMTYAS_CHOOSE_" .. i] = "Choose option " .. i end
```
(add `LMTYAS_Choose` and `BINDING_NAME_LMTYAS_CHOOSE_1..9` to `.luacheckrc` globals).

**StaticPopup pattern** (lines 101-109):
```lua
StaticPopupDialogs["LMTYAS_RESTART"] = {
  text = ns.Copy.restartConfirm, button1 = YES, button2 = NO,
  OnAccept = function() ns.Player:Restart() end,
  timeout = 0, whileDead = true, hideOnEscape = true,
}
```
Copy for Delete / Switch story / Title clash (3 buttons with `button3` + `OnAlt`, per RESEARCH Pitfall 12; use `text = "%s"`, pass formatted text as `text_arg1`, data via 4th arg).

**Mid-story confirm gating** (lines 112-118): `if ns.Player:IsMidStory() then StaticPopup_Show(...) else ... end`: reuse for the Tell switch confirm.

**Slash subcommands** (Core.lua lines 52, 65-73; Minimap.lua lines 91-97):
```lua
ns.SlashHandlers.minimap = function() ... end
```
Register `ns.SlashHandlers.library` and `ns.SlashHandlers.import` the same way (`handler(rest)`; argument keeps case).

---

### `Bindings.xml` (modify)

**Analog:** itself, lines 2-16. Add nine entries before the `<!--@do-not-package@-->` block (line 17), no default keys:
```xml
<Binding name="LMTYAS_CHOOSE_1" category="BINDING_HEADER_LMTYAS">
  LMTYAS_Choose(1)
</Binding>
```
Only `LMTYAS_TOGGLE` carries `header="LMTYAS"`; do not repeat it.

---

### `lmtyas.toc` (modify)

Current order: `Core, DB, Story, Stories\Starter, Sender, Player, Echo, UI, UI_Sheet, UI_Window, Minimap, Entry`. Target (RESEARCH): `Core, DB, Story, Parse, Stories\Starter, Own, Sender, Player, Echo, UI, UI_Sheet, UI_Window, UI_Library, UI_Import, Minimap, Entry`. Dev files stay inside `#@do-not-package@`. `tools/check_static.py` fails on any TOC entry that is missing on disk.

---

### `tools/check_static.py` (modify)

**Analog:** itself, lines 8-11:
```python
FORBIDDEN = ["C_Timer", "NewTicker", "NewTimer", "OnUpdate", "coroutine", "DoEmote", "loadstring"]
ALLOWED = {"Minimap.lua": {"OnUpdate"}, "Echo.lua": {"C_Timer"}}
NO_SEND_FILES = {"Minimap.lua", "Echo.lua"}
```
Add `"UI_Import.lua": {"C_Timer"}` (and `NewTimer` if using `C_Timer.NewTimer`) to `ALLOWED`; add `UI_Import.lua`, `UI_Library.lua`, `Parse.lua`, `Own.lua` to `NO_SEND_FILES` (they must never send). Check `tests/test_build.py` / `tests/probe_release_spec.lua` for assertions on the allow-list.

---

### `UI_Library.lua` (new, component, list render)

**Analogs:** `UI.lua` (frame + ScrollBox pattern), `UI_Window.lua` (geometry).

**Frame + chrome** (UI.lua lines 34, 47, 69-88): `CreateFrame("Frame", "LMTYASLibraryFrame", UIParent, "BasicFrameTemplateWithInset")`, `UIPanelButtonTemplate` buttons sized with `SetSize`/`SetPoint`, constants as named `UI.*` values. Use `tinsert(UISpecialFrames, name)` for the Library (fine to close with Escape); do NOT for the Import window (Pitfall 10).

**ScrollBox list** (UI.lua lines 90-97):
```lua
UI.list = CreateFrame("Frame", nil, frame, "WowScrollBoxList")
UI.list:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD, TOP - HEADER_H - 8)
UI.list:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -(PAD + UI.SCROLLBAR_W), LIST_BOTTOM)
UI.scrollBar = CreateFrame("EventFrame", nil, frame, "MinimalScrollBar")
UI.scrollBar:SetPoint("TOPLEFT", UI.list, "TOPRIGHT", 4, 0)
UI.scrollBar:SetPoint("BOTTOMLEFT", UI.list, "BOTTOMRIGHT", 4, 0)
UI.view = CreateScrollBoxListLinearView(0, 0, 0, 0, UI.ROW_GAP)
ScrollUtil.InitScrollBoxListWithScrollBar(UI.list, UI.scrollBar, UI.view)
```
**Row initializer + init-once guard** (UI.lua lines 120-151): `view:SetElementInitializer("Button", function(row, element) if not row.lmtyasInit then ... end; row.dataIndex = element.index ... end)`. Library elements: group-header elements and story elements (`{ kind = "header" | "story", id, ... }`); selection state in the element/row; use `RegisterForClicks("LeftButtonUp")` + `OnClick`. Use `SetElementExtentCalculator` (lines 219-233) or fixed extents with `CreateScrollBoxListLinearView`.

**Data provider rebuild** (UI.lua lines 291-297): `self.list:SetDataProvider(CreateDataProvider(elements))`. For edits that change extents use `FullUpdate` + `ReinitializeFrames` (lines 264-267).

**Event-driven refresh** (UI.lua lines 357, 485): `ns.Events:On("LIBRARY_CHANGED", ...)`, `ns.Events:On("CURSOR_CHANGED", ...)` for the `line N` progress column.

**Window geometry:** use the new generic `Window.Setup` (see UI_Window below).

Colors: `NORMAL_FONT_COLOR`, `GRAY_FONT_COLOR`, `RED_FONT_COLOR`, `ORANGE_FONT_COLOR`, `HIGHLIGHT_FONT_COLOR` (UI.lua lines 187-206, 235-240).

---

### `UI_Import.lua` (new, component, debounced event-driven)

**Analogs:** `UI.lua` (EditBox lines 405-483, frame/buttons), `UI_Window.lua`.

**EditBox wiring conventions** (UI.lua lines 405-410, 471-483): `SetMultiLine(true)`, `SetAutoFocus(false)`, `SetFontObject("GameFontHighlight")`, `SetMaxBytes(...)` (cap + 4 KB, Pitfall 11), `OnTextChanged` handler gets `(self, userInput)`. Paste box per RESEARCH uses `ScrollingEditBoxTemplate` with `RegisterCallback("OnTextChanged", ...)`; the in-game fallback is a plain EditBox in a scroll frame like the existing `UI.editBox`.

**Preview list:** same ScrollBox pattern as `UI.lua` lines 90-97 and initializer lines 120-217 (badge FontString left, text right, flag at bottom right). Badges via `ns.Story.BadgeFor` (extend `BADGES`, Story.lua line 20, or keep a Parse-local badge table for section/choice/option/goto/error). Colors from the COLORS table (UI.lua lines 235-240).

**Debounce (only here):** generation counter + `C_Timer.After(0.3, ...)`:
```lua
local gen = 0
local function schedule()
  gen = gen + 1
  local mine = gen
  C_Timer.After(0.3, function() if mine == gen then refreshPreview() end end)
end
```
`C_Timer` appears nowhere else except `Echo.lua` (static check). `tests/wowstub.lua` already has `After`/`NewTimer`.

**Save:** `Own.Save(title, source, mode)`; title-clash uses the 3-button StaticPopup from Entry.lua pattern. Never call anything from `Sender`.

---

### `UI.lua` (modify: choice rows, Library button, send state)

**Analog:** itself.

- **Row initializer** (lines 120-217): add handling for `r.kind == "choice"` (teller-only, gray like note, lines 192-195, 206) and tail option elements (`element.option = k`, `element.index` = row index of the choice). Option rows `OnClick` call `ns.Player:Choose(k)` (analogous to `OnClick -> ns.Player:JumpTo`, lines 148-150; never send).
- **Extent calculator** (lines 219-233): add branches for choice/option elements.
- **Refresh** (lines 275-300): rebuild the DataProvider when `cause` is `pick`/`unpick` as well, not only on count change (Pitfall 8):
```lua
if cause == "load" or cause == "restart" or cause == "resume" or self.elementCount ~= #state.rows then
```
Append option elements after the pending choice row; Send button `SetEnabled(false)`/label "Pick an option" while pending; counter gets `+` suffix when pending.
- **Library button:** place in header row, not the bottom bar (Pitfall 9; bottom bar MIN_W 360 is full: lines 69-88).
- **Status copy:** `UI:SetStatus`/`setBaseStatus` (lines 242-254), `ShowNavRefusal` (line 353) for `choice_pending`.

---

### `UI_Window.lua` (modify: generic `Window.Setup`)

**Analog:** itself. Extract the untrusted-geometry logic into a store-parameterised helper and leave the prompter path untouched. Excerpt to generalise:

**Validation** (lines 21-24, 58-80):
```lua
local function finite(v)
  return type(v) == "number" and v == v and math.abs(v) < math.huge
end
...
local validPos = type(ui.point) == "string" and self.VALID_POINTS[ui.point]
  and type(ui.relPoint) == "string" and self.VALID_POINTS[ui.relPoint]
  and finite(ui.x) and finite(ui.y) and math.abs(ui.x) < POS_LIMIT and math.abs(ui.y) < POS_LIMIT
```
**Save** (lines 34-42): `frame:GetPoint(1)`, `GetWidth/GetHeight` into the store table. **Grip** (lines 26-32, 44-51): `StartSizing("BOTTOMRIGHT")`, `StopMovingOrSizing()`. **Resize bounds** (lines 18-19): `SetResizable(true)`, `SetResizeBounds(minW, minH)`. **Drag:** `OnDragStop -> StopMovingOrSizing + Save` (lines 53-56). Stores: `ns.DB.ui.library = {}` / `ns.DB.ui.import = {}` (subtables of `ui`, initialised defensively; `ns.DB.ui` already guaranteed a table by DB.lua). Hook restore on `DB_READY` like line 91. Do not auto-show Library/Import at login.

---

### `DB.lua` (modify)

**Analog:** itself (lines 7-35). Add `"stories"` to the per-feature table loop (line 26) so `self.stories` is a table even when the schema is newer; add `storySeq` numeric default; in `LMTYAS_CharDB` ensure `positions` is a table (`type(self.charDb.positions) ~= "table"` then `{}`), before `Fire("DB_READY")` (line 34).

---

### Dev fixture: `Dev/TestStories.lua` (modify)

**Analog:** itself (`ns.Story.Register({ id = "d:long", schema = 1, ... nodes = { main = { lines = {...} } } })`). Add `d:branch` using `node.choice = { prompt, options = { { label, target } } }` and `node.next`. Loaded via `/lmtyas load d:branch`; stays inside the TOC `#@do-not-package@` block.

---

### Tests

**Common harness** (all specs): first lines
```lua
local _, ns = ...
LMTYAS_DB = nil
LMTYAS_CharDB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")
```
Assertions: `T.ok(cond, msg)`, `T.eq(a, b, msg)`. Run with `.venv/Scripts/python tools/luatest.py`.

- `tests/parse_spec.lua`: copy `tests/story_spec.lua` style (lines 1-12: local `has(list, needle)` and `mk(lines)` helpers, one `T.eq` per rule). Cover every classification-order step, CRLF/BOM, escape hatches, `@background`, errors vs warnings (D-08).
- `tests/walk_spec.lua`, `tests/branch_spec.lua`: copy `tests/nav_spec.lua` (lines 1-30): local `P = ns.Player`, `idx()`/`gen()` helpers, `fired` list via `ns.Events:On("CURSOR_CHANGED", function(_, _, cause) ... end)`, assert `navGen` bumps and `WowStub.calls` unchanged by picks (picks send nothing).
- `tests/own_spec.lua`: copy the reload idiom from `tests/window_spec.lua` (lines 8-12, `LMTYAS_DB = db; ns.DB:Init()`) and `tests/resume_spec.lua` (lines 7-21, `LMTYAS_CharDB = {}; ns.DB:Init()`) to assert: save an own story, "reload", resume returns to `u:*` (Pitfall 2); garbage `stories`/`positions` shapes are replaced.
- `tests/library_spec.lua`, `tests/import_ui_spec.lua`: follow `tests/ui_spec.lua` / `tests/sheet_spec.lua`; extend `tests/wowstub.lua` for `ScrollingEditBoxTemplate` children (`.ScrollBox.EditBox`, `GetEditBox`, `RegisterCallback`) and a recording `StaticPopup_Show`.
- Existing specs referencing `LinearLines`/`BuildPlaylist`/`Fingerprint(lines)` must keep passing (thin wrappers).

## Shared Patterns

### Event bus for engine-to-UI decoupling
**Source:** `Core.lua` lines 36-61 (`ns.Events:On/Fire`, `ns.SafeCall`).
**Apply to:** Player, Own, UI_Library, UI_Import. Engine fires `CURSOR_CHANGED(state, result, cause)` and new `LIBRARY_CHANGED`; UI only listens. Listener errors are isolated by `SafeCall`; listener order is registration (TOC) order.

### Untrusted SavedVariables
**Source:** `DB.lua` lines 9-33; `Player.lua` `validRecord` lines 135-144; `UI_Window.lua` lines 65-80.
**Apply to:** Own (stories, storySeq), Player (positions, picks), window geometry stores. Check `type(...)`, finiteness, integer ranges, array shape, length caps; skip and report invalid entries, never crash.

### Text safety (`|` and control bytes)
**Source:** `Story.lua` `Sanitize` (lines 30-32); validator checks (lines 152-155).
```lua
function Story.Sanitize(text)
  return (tostring(text):gsub("[|%z\1-\31\127]", ""))
end
```
**Apply to:** Parse (content, titles, labels, prompts, quoted error text), preview rows, Own titles.

### Sending stays in the hardware-event path
**Source:** `Entry.lua` lines 55-73, `Player.lua` line 203. Only `Player.Next` calls `ns.Sender.Send`. Choose/Library/Import never import Sender; add them to `NO_SEND_FILES`.

### Index-keyed state invariant
**Source:** `Player.lua` lines 8-21, 119-123. `overrides`, `rowStatus`, `pending[].idx`, ScrollBox `element.index` all mean row index. Pending choice is always the last row; truncating requires clearing these maps above the new `#rows` and bumping `navGen` (line 272).

### Hidden-window reporting
**Source:** `Entry.lua` lines 58-72, 76-87. New actions report via the status line if `ns.UI:IsShown()` else via `print("lmtyas: ..." )` using `ns.Copy` strings.

### Confirm dialogs
**Source:** `Entry.lua` lines 101-118 (`StaticPopupDialogs`, `StaticPopup_Show`, `IsMidStory` gate). `whileDead = true`, `hideOnEscape = true`, `timeout = 0`.

## No Analog Found

| File / feature | Role | Data Flow | Reason |
|----------------|------|-----------|--------|
| Markup line classifier in `Parse.lua` | utility | transform | No text parser exists; use RESEARCH Pattern 6 rules, `Story` helpers for sanitize/split/whitelist |
| `Story.Walk` graph walker | model | transform | Only linear `BuildPlaylist` exists; derive from it (RESEARCH "Walker skeleton") |
| `ScrollingEditBoxTemplate` paste box | component | input | Only a plain inline `EditBox` exists (`UI.editBox`); scroll-bar wiring is an RESEARCH A2 assumption to verify in wow-ui-source |
| 3-button StaticPopup (`button3`/`OnAlt`) | component | request-response | Existing popup is 2-button; RESEARCH verified mechanism, in-game check pending (A9) |
| Debounce timer | utility | event-driven | `Echo.lua` is the only `C_Timer` user (check it for the allowed usage style before writing the debounce) |

## Metadata

**Analog search scope:** repo root `*.lua`, `lmtyas.toc`, `Bindings.xml`, `tools/`, `tests/`, `Dev/`, `Stories/`
**Files scanned:** about 20 (Story, Player, DB, Entry, Core, UI, UI_Window, Minimap, Bindings, TOC, check_static, selected specs, Starter, TestStories)
**Pattern extraction date:** 2026-11-20
