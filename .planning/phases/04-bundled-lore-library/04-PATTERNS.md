# Phase 4: Bundled Lore Library - Pattern Map

**Mapped:** 2026-11-21
**Files analyzed:** 27 new/modified
**Analogs found:** 25 / 27 (the two dev tools have no Lua analog; they extend `tools/build.py` / `tools/luatest.py` conventions)

Phase 4 extends an existing, well-tested engine. Almost every file has an exact in-repo analog (usually itself or a sibling). Reuse prior maps: `.planning/phases/03-own-stories-import-library-branching/03-PATTERNS.md` and `.planning/phases/02-full-teleprompter/02-PATTERNS.md`. All Lua files start with `local _, ns = ...`. Tests use the `T.ok` / `T.eq` helpers and `WowStub` (see `tests/library_spec.lua`).

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|---|---|---|---|---|
| `Voice.lua` (new) | utility/service | transform | `Story.lua` (`isToken`, `Sanitize`) + `DB.lua` charDb access | role-match |
| `Catalog.lua` (new) | utility (pure logic) | transform (filter/group/pick) | `UI_Library.lua` `L:BuildElements` (lines 66-97) | exact (extract from it) |
| `Story.lua` (mod: variants, `ValidateMeta`, `TONES`, `PathRange`, `Walk(story, picks, ctx)`) | model/validator | transform | itself (`validateLines` 146-171, `Stats` 374-385, `appendLineRows` 393-410, `Walk` 421-452) | exact |
| `Parse.lua` (mod: `Parse.Serialize`, `buildStory` meta) | utility | transform | itself (`buildStory` 15-20, `ToStory` 338-346) | exact |
| `Own.lua` (mod: `record.meta`, `Save(..., meta)`, `sanitizeMeta`) | store | CRUD | itself (`validShape` 24-30, `Save` 130-171) | exact |
| `DB.lua` (mod: `tellAs` validation) | config/store | CRUD | itself (`DB:Init` charDb positions block) | exact |
| `UI_Library.lua` (mod: filter bar, detail panel, Group by, Pick, Duplicate, Tell as) | component | event-driven | itself (whole file, 257 lines) | exact |
| `UI_Import.lua` (mod: metadata fields, prefill from Duplicate) | component | request-response | itself (`Import:Open` 360-372, `Import:Save` 342-358) | exact |
| `UI_Sheet.lua` (mod/second instance docked to Library, D-20) | component | event-driven | itself (`Sheet:Render`, `Sheet.Dock`, 59-80) | role-match |
| `Player.lua` (mod: `loadStory` passes `Voice.Context()`; Tell-as reload) | service | event-driven | itself (`loadStory` 166-175, `Walk` calls at 170/375/427/449) | exact |
| `Entry.lua` (`ns.Copy` strings) | config | - | itself (`groupOwn` line 43, `linesFmt` 45, `branchTag` 46) | exact |
| `Stories/Stalvan.lua`, `Hogger.lua` (branching), `Defias.lua`, `Karazhan.lua`, `Hakkar.lua`, `MushaAnshe.lua`, `GromCenarius.lua`, `Naralex.lua` (new, 8 files) | data (bundled story) | static data | `Stories/Starter.lua` | exact |
| `lmtyas.toc` (mod) | config | - | itself | exact |
| `tools/build.py` | config | batch | reads TOC; no change expected | n/a |
| `tools/export_stories.py` (new) | utility (dev) | batch/file-I/O | `tools/luatest.py` (`toc_lua_files`, lupa loader) | role-match |
| `tools/check_verbatim.py` (new) | utility (dev) | batch, network | `tools/check_static.py` / `tools/build.py` (stdlib-only rule) | partial |
| `tests/voice_spec.lua` (new) | test | transform | `tests/walk_spec.lua`, `tests/story_spec.lua` | role-match |
| `tests/catalog_spec.lua` (new) | test | transform | `tests/library_spec.lua` | role-match |
| `tests/serialize_spec.lua` (new) | test | transform | `tests/parse_spec.lua` | role-match |
| `tests/bundled_spec.lua` (new) | test | static validation | `tests/story_spec.lua` | role-match |
| `tests/library_spec.lua` (mod, keep source-group shape) | test | event-driven | itself | exact |
| `tests/wowstub.lua` (mod: `UnitRace`, `UnitFactionGroup`, `MenuUtil`) | test infra | - | itself (frameMT stubs, 9-88) | exact |

## Pattern Assignments

### `Stories/<Name>.lua` (8 bundled stories; data, static)

**Analog:** `Stories/Starter.lua` (whole file, 37 lines). One file per story, id `b:<slug>`, `schema = 1`, `start = "main"`, background with the five headings in order Names, Places, Facts, If asked..., Sources.

```lua
local _, ns = ...
ns.Story.Register({
  id = "b:starter", schema = 1, rev = 1, title = "Embers and Roads", start = "main",
  meta = { starter = true, author = "tjoffe75", lang = "en" },
  background = {
    { heading = "Names", text = "line1\nline2" },
    ...
    { heading = "Sources", text = "Original text written for lmtyas by tjoffe75. No outside sources." },
  },
  nodes = {
    main = { lines = {
      { kind = "note", text = "..." },
      { kind = "emote", text = "leans closer to the flames and warms both hands." },
      { kind = "say", text = "..." },
      { kind = "anim", token = "BOW" },
    } },
  },
})
```

Phase 4 additions (from RESEARCH Patterns 1-2): `meta` gains `zones`, `faction`, `tone`, `tags`, `suits`, `summary`, `author = "tjoffe75"`; say/emote lines optionally carry `variants = { Tauren = "...", Horde = "..." }` with a neutral `text` base. Branching stories (Stalvan, Hogger, optionally Grom & Cenarius) add nodes with `choice = { prompt=, options = { { label=, target= } } }` and `next = "<section>"` for rejoin. Check the shape in `Story.lua` `validateChoice` (177-203) before authoring. Authoring rules enforced by tests: no `|`, each say/emote and variant <= 255 bytes, node names lowercase `[%w_-]+`, labels/prompts without `@`, no background line starting with `@` or `##`, no blank/untrimmed background lines, Sources section holds `warcraft.wiki.gg/wiki/` URLs, 15-40 sendable lines per walked path, titles <= 52 bytes (room for " (copy)").

### `Story.lua` (validator/model, transform)

**Analog:** itself.

**Line validation to extend with `variants`** (lines 146-171): add the variants block after the `else` text checks. Copy the style of `errors[#errors+1] = where .. "..."`. `badText(s, max)` (173-175) already enforces 1..max bytes with no `|`/control bytes; reuse it for variants (needs moving above `validateLines` or forward-declared, since it is defined after).

```lua
local function badText(s, max)
  return type(s) ~= "string" or s == "" or #s > max or s:find("[|%z\1-\31\127]") ~= nil
end
```

**Where meta validation hooks in:** `Story.Validate` (205+) returns early with `fail(msg)`; add `Story.ValidateMeta(story.meta, errors)` after the node checks, only when `type(story.meta) == "table"`. Existing `meta` keys `starter`, `own`, `lang` must stay accepted (unknown keys ignored).

**Row building to make voice-aware** (lines 393-410, 412-452): thread `ctx` through `appendLineRows(rows, node, name, ctx)`, `Story.BuildPlaylist(story, ctx)`, `Story.Walk(story, picks, ctx)`. Single change point:

```lua
local parts = Story.Split(line.text or "", Story.MAX_BYTES)   -- becomes Voice.Resolve(line, ctx)
```

Fingerprint (`Fingerprint` 330, `GraphFingerprint` 343) stays on base text (decision in RESEARCH Pattern 1). The invariant is that variants never change the row count (<=255 bytes, say/emote only).

**Stats to reuse for length** (374-385): `Story.Stats(story)` returns `{ sendable, nodes, branching }`; add `Story.PathRange` beside it using `SortedNodeNames` (137-144) for deterministic order.

### `Voice.lua` (new, utility)

**Analog:** `Story.lua` small pure helpers plus `DB.lua` for charDb access. Must not touch SavedVariables at file scope; read `ns.DB.charDb` lazily (see `Player.lua` line 56: `local cdb = ns.DB and ns.DB.charDb`).

```lua
local cdb = ns.DB and ns.DB.charDb      -- Player.lua:56 pattern; guard nil before DB_READY
```

Module shape: `local Voice = {}; ns.Voice = Voice`. Contents are given in RESEARCH "Code Examples > Voice" (`RACES`, `RACE_FACTION`, `IsVariantKey`, `Resolve`, `Context`, Get/SetTellAs). TOC position: after `Parse.lua`, before `Stories\`. `Story.lua` references `ns.Voice` lazily inside functions.

### `Catalog.lua` (new, pure logic)

**Analog:** `UI_Library.lua` `L:BuildElements` (lines 66-97) is the logic to extract and generalise. Keep this exact sort and the `Own.IsOwnId` split.

```lua
local function titleKey(e) return (e.title or ""):lower() end
...
table.sort(bundled, function(a, b)
  if titleKey(a) ~= titleKey(b) then return titleKey(a) < titleKey(b) end
  return a.id < b.id
end)
```

For `groupBy == "source"` with no filters, `BuildElements()` must keep today's exact output: `{header=Copy.groupOwn}`, own stories, `{hint=Copy.emptyOwn}` if none, `{header=Copy.groupBundled}`, bundled (guarded by `tests/library_spec.lua`, which asserts `els[1].header == groupOwn`). Entries are built from `ns.Library[id].meta`, `ns.Story.Stats`, `ns.Player:PositionOf(id)`, and sanitized titles via `ns.Story.Sanitize(tostring(s or ""))` (UI_Library 57-59). Never use `pairs()` order for output; always sort. Search uses `string.find(hay, q, 1, true)` with a capped query.

### `Parse.lua` (add `Parse.Serialize`; `buildStory` meta)

**Analog:** itself. `buildStory` hardcodes `meta = { own = true }` (line 18); `ToStory(record)` (338-346) calls `Parse.Run(record.source)` and `buildStory(result, record.id, record.title, record.modified)`. Extend `buildStory` to accept sanitized `record.meta`. Serializer body: RESEARCH "Serializer core" (inverse grammar: `/e `, `# `, `/<token>`, `? prompt`, `-> label @target`, `-> @target`, `@background`, `## heading`). Use `ns.Story.SortedNodeNames`. The grammar is the contract in `Parse.Run` (line 35+); read its prefix order before finalising prefix rules.

### `Own.lua` (record.meta, `Save` signature)

**Analog:** itself.

**Shape check stays strict on old fields, meta optional** (24-30):
```lua
return type(r) == "table" and Own.IsOwnId(id) and r.id == id
  and type(r.title) == "string" and #r.title >= 1 and #r.title <= S.TITLE_MAX
  and type(r.source) == "string" and #r.source <= S.MAX_SOURCE_BYTES
  and finite(r.created) and finite(r.modified)
```
Do not add `meta` here. Add a separate `sanitizeMeta(r.meta)` returning a clean table or nil, never erroring.

**Save pattern** (130-171): `Save(title, source, replaceId)` returns `true, id` or `false, { msgs }`; builds `record = { id, title, source, created, modified }`, re-parses with `ns.Parse.ToStory(record)`, then `stories[id] = record; ns.Library[id] = story; ns.Events:Fire("LIBRARY_CHANGED", id)`. Add a 4th param `meta` and put the sanitized value into `record.meta` before `ToStory`. Duplicate uses `Own.UniqueTitle(title .. " (copy)")` (117-127, already trims to `TITLE_MAX`).

### `DB.lua` (Tell-as setting)

**Analog:** itself, per-feature validation in `DB:Init` (lines 22-26):
```lua
self.charDb = LMTYAS_CharDB
if type(LMTYAS_CharDB.positions) ~= "table" then LMTYAS_CharDB.positions = {} end
```
Add `tellAs`: if not a string, default `"auto"`. Value validation against `Voice.RACES` happens in `Voice.Context()` (the Voice module may load after DB), falling back to `auto`.

### `Player.lua` (voice at load)

**Analog:** itself. `loadStory` (166-175): `rows, _, consumed = ns.Story.Walk(s, picks)`; additional `Walk` calls at lines ~375, 427, 449 (choice picks / rewinds). All must pass the same ctx or the rows would differ between loads. Cleanest: store `local voiceCtx` set in `loadStory` (`ns.Voice.Context()`) and pass it at every `Walk` call. `Player.IsMidStory()` and `Player.Reload()` are the hooks for Tell-as changes (reload only when not mid-story).

### `UI_Library.lua` (component, event-driven)

**Analog:** itself. Patterns to keep:

**Window setup, size growth** (19-23): `ns.Window.Setup(frame, getStore, { defaultW = 440, defaultH = 460, minW = 360, minH = 300 })`; raise to about 560x560 / min 480x420 (RESEARCH).

**Buttons** (27-46): `CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")`, `SetSize(BUTTON_W, BUTTON_H)`, `SetPoint`, `SetText`; click wiring at the bottom (247-249): `L.tellButton:SetScript("OnClick", function() L:Tell(L.selectedId) end)`. Move Tell/Edit/Delete into the detail panel and add Duplicate/Background buttons in the same style.

**List** (48-55): `WowScrollBoxList` + `MinimalScrollBar` + `CreateScrollBoxListLinearView` + `ScrollUtil.InitScrollBoxListWithScrollBar`. Re-anchor `L.list` below the filter rows and above the detail panel. Element initializer (115-148) distinguishes `e.header`, `e.hint`, story rows via `row.storyId = e.id`; keep headers non-selectable. For Pick, find the element index by `e.id` in `self.elements` (headers are elements too), call `L:Refresh()`, then `L.list:ScrollToElementDataIndex(idx)`. The stub already supports `ScrollToElementDataIndex` (`tests/wowstub.lua` line 70).

**Row text** (99-113): `Copy.linesFmt:format(e.stats.sendable)`, `Copy.branchTag`, `Copy.progressFmt:format(pos)`. Add zone and `~min` via a `Copy` format; always pass `sanitize(...)` output as args, never as the format string.

**Selection/refresh** (155-176): `UpdateButtons` toggles `SetEnabled` from `ns.Own.IsOwnId(id) and ns.Own.Get(id) ~= nil`; keep Edit/Delete gated this way (bundled read-only). `Refresh` drops a stale `selectedId`, then `SetDataProvider(CreateDataProvider(elements))`.

**StaticPopup pattern** (197-221): built lazily in `ensureDialogs()` because `ns.Copy` loads later; text is `"%s"` and the caller passes the finished sentence. Copy for any new confirmation.

**Dropdowns (new, no in-repo analog):** use the verified API from RESEARCH Pattern 5 (`CreateFrame("DropdownButton", nil, frame, "WowStyle1DropdownTemplate")`, `SetDefaultText`, `SetupMenu(function(_, root) root:CreateRadio(label, isSelected, onSelect) end)`, `GenerateMenu()` after Clear). Search box: `CreateFrame("EditBox", nil, frame, "SearchBoxTemplate")`, `SetAutoFocus(false)`, `OnTextChanged`, no `C_Timer`.

**Events:** `ns.Events:On("LIBRARY_CHANGED", onChanged)` and `CURSOR_CHANGED` (251-255). Filter state lives in `L.state` (session only, D-18).

### `UI_Import.lua` (metadata fields)

**Analog:** itself. `Import:Open(storyId)` (360-372) prefills `self.titleBox` and `self.box` from `ns.Own.Get(storyId)`; add the metadata fields (Zone edit box, Tone and Faction dropdowns, Tags edit box) next to the title and fill them from `record.meta`. `Import:Save()` (342-358) collects `title`, `source`, checks `ns.Own.FindByTitle`, and calls `self:Commit("direct", { title, source })`; extend the payload with `meta` and pass it to `ns.Own.Save`. The title-clash StaticPopup path (`ensureDialog`, `copy().titleClash:format(Story.Sanitize(title))`, data = `{ otherId, title, source }`) must carry `meta` too. Duplicate opens the window on the freshly saved id via `Import:Open(newId)`, so no separate prefill path is needed.

### `UI_Sheet.lua` (Background from the Library, D-20)

**Analog:** itself. `Sheet:Render(storyId)` (59-65) uses `Sheet.Format(story.background)` into one `editBox`; `Sheet.renderedId` and the `CURSOR_CHANGED` hook (97-101) are coupled to the prompter's story. Do not call `Render` for another story from the Library (it would clobber `renderedId`). Create a second read-only instance docked to the Library, reusing `Sheet.Format` and the same EditBox setup (lines ~1-57; read once at implementation time), or add a separate `ShowFor` that keeps its own text state.

### `Entry.lua` (`ns.Copy`)

**Analog:** itself (lines ~43-46): `groupOwn = "Your stories"`, `linesFmt = "%d lines"`, `branchTag = "branch"`. New strings (filter labels, `Group by` items, "For you (%s)", empty-state, `Sources: %d`, `%d lines (~%d min)`, "Tell as" items) go here as plain formats.

### `lmtyas.toc`

Current order (lines 14-29): `Core, DB, Story, Parse, Stories\Starter.lua, Own, Sender, Player, ...`. New order: `Core, DB, Story, Parse, Voice, Catalog, Stories\Starter.lua, Stories\<8 files>, Own, ...`. `tools/build.py` and `tools/luatest.py` both read the TOC, so no further build changes. Keep Dev files inside the `#@do-not-package@` block.

### Tests

**Analog (UI/library):** `tests/library_spec.lua` header pattern:
```lua
local _, ns = ...
LMTYAS_DB = nil
LMTYAS_CharDB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")
local Lib = ns.LibraryUI
```
Use `T.ok(cond, msg)` and `T.eq(a, b, msg)`; elements found with an `elementIndex(elements, pred)` helper (lines 17-22). Existing specs assert the source-group shape; extend rather than rewrite (Pitfall 10).

- `tests/voice_spec.lua`: resolution order race, faction, base; unknown token fallback; `#Walk(story, {}, ctx).rows` equal for all contexts. Model on `tests/walk_spec.lua`.
- `tests/catalog_spec.lua`: filter/group/suits/pick with injected rng; union of groups equals filtered set (no repeats).
- `tests/serialize_spec.lua`: round-trip via `Parse.Serialize` then `Parse.Run` then `Parse.ToStory`; adversarial lines starting with `/ * # @ ? ->` and `say:`. Model on `tests/parse_spec.lua`.
- `tests/bundled_spec.lua`: loop over `ns.Library` ids with `b:` prefix; checks from RESEARCH "Content Review Approach" item 3.
- `tests/wowstub.lua`: add `UnitRace` returning `(localized, token, id)` and `UnitFactionGroup`, settable via `WowStub.state`; the frame mock returns no-op for unknown methods (line 9-14), so `DropdownButton` creation already works.

## Shared Patterns

### Untrusted data validation
**Source:** `Own.lua` `validShape` (24-30) and `Story.lua` `badText` (173-175)
**Apply to:** `Own.sanitizeMeta`, `Story.ValidateMeta`, `Voice.Context` (tellAs), variants. Fall back to defaults and never error the login. Count and byte caps on arrays.

### Sanitize before display
**Source:** `UI_Library.lua` 57-59 and `Story.Sanitize` (line 43)
**Apply to:** every FontString fed from story or meta (titles, zones, tags, summary, author). Pass sanitized values as format arguments, never as the format string.

### Event bus, no engine coupling
**Source:** `UI_Library.lua` 251-255; `ns.Events:On/Fire`
**Apply to:** any UI refresh. `LIBRARY_CHANGED` is already fired by `Own.Save`/`Delete`/`RegisterAll`.

### Lazy `ns.Copy` access
**Source:** `UI_Library.lua` 195-221 (`ensureDialogs`) because `Entry.lua` loads last
**Apply to:** any file-scope code that needs copy strings; read `ns.Copy` inside functions.

### Deterministic ordering
**Source:** `Story.SortedNodeNames` (137-144), `Own.lua` `sortedIds` (32-39)
**Apply to:** Catalog zone lists, groups, serializer sections.

### No send-path changes
**Source:** CLAUDE.md and `tests/probe_spec.lua`, `tests/sender_player_spec.lua`
**Apply to:** all new code. Nothing calls `Sender`/`C_ChatInfo`, no `C_Timer`. Voice is resolved at load time only.

## No Analog Found

| File / Concern | Role | Data Flow | Reason |
|---|---|---|---|
| `DropdownButton` / `WowStyle1DropdownTemplate` / `SearchBoxTemplate` usage in `UI_Library.lua`, `UI_Import.lua` | component | event-driven | No MenuUtil dropdown or search box exists yet; use RESEARCH Pattern 5 (verified against Gethe/wow-ui-source `forever`). Stub in tests stays thin. |
| `tools/check_verbatim.py` | dev utility | network batch | No networked tool exists; follow the stdlib-only rule from `tools/build.py` and code in RESEARCH "Verbatim check core". Not part of `luatest.py`. |
| `tools/export_stories.py` | dev utility | file-I/O | Reuse `toc_lua_files` and the lupa loading approach from `tools/luatest.py`. |

## Metadata

**Analog search scope:** repo root `*.lua`, `Stories/`, `Dev/`, `tests/`, `tools/`, `lmtyas.toc`
**Files read:** `Stories/Starter.lua`, `UI_Library.lua`, `Own.lua`, `lmtyas.toc`, targeted ranges of `Story.lua`, `Parse.lua`, `Player.lua`, `DB.lua`, `UI_Sheet.lua`, `UI_Import.lua`, `tests/library_spec.lua`, `tests/wowstub.lua`
**Pattern extraction date:** 2026-11-21
