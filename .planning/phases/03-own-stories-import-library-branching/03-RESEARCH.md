# Phase 3: Own Stories: Import, Library & Branching - Research

**Researched:** 2026-11-20
**Domain:** WoW addon (Lua 5.1, FrameXML, Forever 16001): text-markup parser, SavedVariables story store, graph-walking teleprompter cursor, two new windows
**Confidence:** HIGH for engine and codebase integration (read from the repo, offline suite green: 13 specs, 0 failures). MEDIUM for UI behaviours that can only be confirmed in game (paste, ScrollingEditBox, 3-button popup).

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

**Import markup syntax (IMP-01, IMP-02)**
- **D-01:** One non-empty text line = one story line. Blank lines are ignored. Lines over 255 bytes are kept as one authored line. They are split into extra rows at load time (Phase 2 D-21) and get a preview warning.
- **D-02:** Say is the default kind for unmarked lines. Explicit `/s ...` and `say: ...` are also accepted, and the marker is stripped. They act as an escape hatch for lines starting with `*`, `#`, `/`, `?`, `->` or `@`.
- **D-03:** Emote lines accept `*text*`, `/e text` and `/me text`. Markers are stripped. Stored text has no name or asterisks (Phase 1 D-02).
- **D-04:** Note lines start with `#`. The marker is stripped. They are teller-only and never sent. Note: `##` is used inside `@background` only (D-17), so the parser must handle that context.
- **D-05:** Anim lines are a line containing only a whitelisted slash token, for example `/bow`, `/talk` or `/kneel`, matched case-insensitively against the Phase 1 D-07 whitelist of 12 tokens.
- **D-06:** Any other slash line (`/dance`, `/y Hello`, `/flex`, ...) is a preview error with a clear message, for example `/dance is not a storyteller animation`. It is never imported as say text.
- **D-07:** Branch syntax: sections plus option arrows.
  - `@name` on its own line starts a section, which becomes a node. Lines before the first `@name` belong to an implicit start section, so linear stories need no headers.
  - `? prompt text` starts a choice point. The prompt is teller-only and never sent. It is followed by 2-9 option lines of the form `-> Label @section`.
  - A bare `-> @section` (with no label and no `?`) is an unconditional goto. It lets branches rejoin a shared section, for example a common ending.
  - A section that ends with no choice and no goto ends the story on that branch.
  - Reference example (owner-approved shape):
    ```
    say: Come close, friends.
    *pokes the fire*
    ? Which tale do they want?
    -> The drowned bell @bell
    -> The red fox @fox

    @bell
    They say a bell still rings under the lake...
    -> @ending

    @fox
    A fox once outwitted a whole village...
    -> @ending

    @ending
    /bow
    ```
- **D-08:** Validation severity:
  - Errors (they block Save): an option or goto pointing at a missing section, unknown slash commands, a choice with fewer than 2 or more than 9 options, a story with no sendable line, duplicate section names, and anything over the size cap (D-20 as written in CONTEXT; the size cap itself is Claude's Discretion).
  - Warnings (Save is allowed): unreachable sections, branches that end without rejoining, and over-255-byte lines (which are auto-split).

**Choosing at a branch (BRANCH-01..03)**
- **D-09:** When the cursor reaches a choice, the prompt appears as a teller-only row in the scrolling list. Below it is one clickable row per option, numbered 1-N. Send next is disabled or inert until an option is picked, and the status line says so.
- **D-10:** Picking is pure navigation. Nothing is sent. The cursor moves to the first sendable line of the chosen section. Notes are skipped as in Phase 2 D-07.
- **D-11:** There are 9 new keybinds, "Choose option 1" to "Choose option 9", with no default keys (Phase 1 D-22). They go under the lmtyas Key Bindings header, and the owner will bind them to numpad 1-9. Each one picks that option if a choice is active and otherwise does nothing.
- **D-12:** The list shows the walked path only. It shows lines already told, then the choice, and after a pick the chosen branch's rows are appended. Unchosen branches are never shown, so a branching story reads like one linear story.
- **D-13:** Back across a choice (Prev from the first sendable line of a branch) returns to the choice point with the pick cleared. The options are shown again, and the abandoned branch's rows are removed from the list. This applies to BRANCH-03. Restart clears all picks.
- **D-14:** Resume restores the path of picks. The per-character resume record stores the sequence of picks along with the position, so after `/reload` the teller is on the same branch at the same line. If the story changed and a saved pick no longer resolves, apply the Phase 2 D-19 fallback (`Story changed - starting from the beginning`), or remap if the planner finds a safe way.

**Import window and preview (IMP-01, IMP-03, IMP-04)**
- **D-15:** The import window is a side-by-side layout: a multi-line paste box on the left and the parsed preview list on the right, with kind badges, byte warnings and per-line errors or warnings. It has a title field and a summary line (`1 error, 0 warnings`) with Cancel and Save. The window is movable and resizable, like the prompter.
- **D-16:** The preview updates live, debounced about 0.3 s after typing or pasting stops. A timer is fine here because nothing is sent.
- **D-17:** The background sheet is supported via markup for own stories. An `@background` section holds `## Heading` lines that each start a sheet section, and the text lines after a heading form its body. The result maps to the Phase 2 D-14 `background` shape and goes through the existing validator.
- **D-18:** Save rules: errors block Save and warnings are allowed (D-08). Title is required.
- **D-19:** The raw source text is stored with each own story. "Edit text" in the library reopens the import window pre-filled with it, and Save replaces the story. Resume uses the D-14/Phase 2 D-19 change handling. This is text re-import, not the line editor (EDIT-01 stays v1.x).
- **D-20:** Saving under an existing own-story title asks Replace or Save as new. Save as new suffixes the title, for example `Title (2)`. Own stories use their own id namespace (for example `u:<id>`) separate from bundled `b:` ids, so they never clash with bundled stories.

**Library browser (LIB-01)**
- **D-21:** The library is its own movable window, opened from a Library button on the prompter and from `/lmtyas library`. It has a ScrollBox list with an Import... button and two groups: Your stories and Bundled. There is room for Phase 4 filters and search. (Reference layout: header with [Import...], group header "Your stories" with rows `title  N lines  branch`, group header "Bundled" with rows, bottom buttons [Edit text] [Delete] [Tell].)
- **D-22:** Each row shows title, line count, a branching tag, and progress (for example `line 12`, shown only if the story has been started). Phase 4 adds zone, faction and tone.
- **D-23:** Tell loads the story into the prompter. If another story is mid-telling, a confirmation appears first (`Switch story? You're on line 12 of Embers and Roads.`). Positions are remembered per story, per character, so returning to a story resumes it. This extends the single Phase 2 resume record into a per-story map.
- **D-24:** Actions: own stories offer Tell, Edit text and Delete. Delete is confirmed, and rename happens through Edit text. Bundled stories offer Tell only (duplicate is LIB-04, Phase 4). Deleting the story that is currently loaded falls back to the default starter story.
- **D-25:** Own stories are account-wide in `LMTYAS_DB`. Reading positions stay per character in `LMTYAS_CharDB` (Phase 2 D-18).

### Claude's Discretion
- The import size cap (for example a few hundred lines or about 50 KB per story), with a clear error when it is exceeded.
- Whether branching needs a schema bump or fits schema 1 (the node graph already exists). Any SavedVariables shape changes must load old data defensively.
- The exact choice and goto representation in node data (for example `node.choice = { prompt, options = { {label, target} } }`, `node.next = "section"`) and how the validator walks the graph (all nodes, not just start).
- How split rows, the walked path and the fingerprint interact. The fingerprint should cover all nodes.
- Library and import window sizes, sort order within groups (suggested: own stories by last modified, bundled by title), and the confirm-dialog mechanism. The style stays plain Blizzard-default per Phase 2 specifics.
- Whether Send next on an active choice shows a status message or a brief flash of the option rows.
- Parser edge cases: trailing whitespace, Windows line endings, `*` inside say text, empty `@section`, and a stray `->` outside a choice.

### Deferred Ideas (OUT OF SCOPE)
- Hover tooltip previewing a branch's first lines before picking.
- An option that sends a line when picked (a "say on pick" option; picks stay pure navigation).
- A line-by-line in-game editor (EDIT-01/02, v1.x). Phase 3 only offers text re-import.
- Filters, search, "pick for me" and duplicate bundled to own (Phase 4, LIB-02..04).
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| IMP-01 | Paste a block of text into an import window and get a story split into lines | Parser module (`Parse.lua`), ScrollingEditBoxTemplate paste box, normalisation of CRLF/BOM, debounced live preview |
| IMP-02 | Markup: emote (`*..*`/`/e`), say default, notes `#`, animation lines, choice markers | Line-classification order table, escape hatch rules, section/choice/goto grammar |
| IMP-03 | Preview (lines, kinds, byte warnings) and a title before saving | Preview element model, `Story.ByteFlag`/`Story.Split` reuse, Save rules, summary line |
| IMP-04 | Imported stories saved to own library, persist across sessions | `LMTYAS_DB.stories` store of source text, re-parse + `Story.Validate` at `DB_READY` (before `Player:Resume`) |
| LIB-01 | Browse all stories (bundled + own) and start one | Library window, grouped ScrollBox, `Player.Load(id, {resume=true})`, per-story position map |
| BRANCH-01 | Choice points with 2+ labelled options | Node schema additions `node.choice` / `node.next`, graph-wide validator |
| BRANCH-02 | Options shown, teller picks, playback continues on that branch | Walked-path playlist, `Player.Choose(n)`, 9 binds, option rows |
| BRANCH-03 | Back across a choice returns to the choice point | Branch-aware `Prev` (unpick + truncate), JumpTo/Skip rules |
</phase_requirements>

## Project Constraints (from CLAUDE.md)

- Plain Lua 5.1 and native FrameXML only. No embedded libraries (no Ace3, LibStub). No external packages are needed for this phase.
- `lmtyas.toc` Interface 16001. SavedVariables are `LMTYAS_DB` (account) and `LMTYAS_CharDB` (per character) only. Read or write them only from `ADDON_LOADED`/`DB_READY`, never at file scope.
- Sending: one chat message per hardware event, synchronously in the click/keybind handler. No `C_Timer`, OnUpdate or queues in the send path. Choice picks send nothing.
- Use Settings/`MenuUtil`/ScrollBox/DataProvider modern APIs. No `FauxScrollFrame`, no `UIDropDownMenu`.
- Chat messages are capped at 255 bytes. Blizzard UI Add-On policy: free, readable code (no obfuscation).
- Work must go through a GSD workflow (this research is part of one).
- Project skills: none found in `.claude/skills/`.
- Static check `tools/check_static.py` FORBIDS the tokens `C_Timer`, `NewTimer`, `NewTicker`, `OnUpdate`, `coroutine`, `DoEmote`, `loadstring` in all addon files except an allow-list (`Minimap.lua`: OnUpdate; `Echo.lua`: C_Timer). The D-16 debounce needs `C_Timer`, so the allow-list MUST get an entry for the import UI file (see Pitfall 1).

## Summary

Phase 3 is a pure-Lua extension of a clean ~1900-line codebase (Core/DB/Story/Sender/Player/UI/UI_Window/UI_Sheet/Entry, offline lupa test harness green). No new libraries or packages are needed. Everything required exists natively on the Forever client and was verified in the `forever` branch of Gethe/wow-ui-source: `StaticPopupDialogs` with `button3`/`OnAlt` (`OnAccept(dialog, data)`), `ScrollingEditBoxTemplate` (`.ScrollBox.EditBox`, `GetText/SetText`, `RegisterCallback("OnTextChanged")`), ScrollBox + DataProvider (already used by `UI.lua`).

The work splits into three cleanly separable cores that are all pure Lua and unit-testable offline: (1) a markup parser (`Parse.lua`: text to nodes + preview items + errors/warnings), (2) a generalised story model (schema 1 stays; add `node.choice` / `node.next`, a graph-wide validator, a deterministic graph fingerprint, and a path walker that replaces `BuildPlaylist`'s start-node flattening), and (3) a branch-aware `Player` (choice state, pick path, per-story position map). The UI layer (prompter option rows, Library window, Import window) then sits on events exactly like Phase 2.

The three highest-risk integration points are: load order of own-story registration vs `Player:Resume` (own stories must be registered before Resume runs on `DB_READY`), the fingerprint change invalidating existing Phase 2 resume records, and the `check_static.py` timer ban colliding with the 0.3 s preview debounce. All three have simple, concrete fixes below.

**Primary recommendation:** Keep schema 1; store only `{id, title, source, created, modified}` per own story in `LMTYAS_DB.stories` and derive the node graph by re-parsing at `DB_READY` (single source of truth, validated with the extended `Story.Validate`). Represent the played path as a flat, walked `rows` list (append on pick, truncate on unpick) so all existing index-based machinery (overrides, row status, pending echo, ScrollBox element index) keeps working unchanged.

## Architectural Responsibility Map

This is a client-only addon; "tiers" map to addon layers.

| Capability | Primary Layer | Secondary Layer | Rationale |
|------------|--------------|-----------------|-----------|
| Markup parsing, preview items, error/warning rules | Pure logic (`Parse.lua`, no WoW API) | Story.Validate | Must be unit-testable offline; same validator guards bundled and own stories |
| Story graph model, validation, fingerprint, path walking | `Story.lua` (pure logic) | - | Player and UI consume rows; no frames |
| Own-story store (save/replace/delete/id allocation), re-register on load | `Own.lua` (data layer over `ns.DB.db`) | `DB.lua` | SavedVariables are untrusted; one module owns the shape and defensive init |
| Cursor, picks, Back-across-choice, per-story positions, resume | `Player.lua` | `DB.lua` (charDb) | Single owner of navigation state; fires events, never touches frames |
| Choice option rows, send-button state, status copy | `UI.lua` | `Entry.lua` Copy table | Event-driven rendering (Phase 4.1 will restyle) |
| Choose-option binds, slash `library`/`import` | `Entry.lua` + `Bindings.xml` | - | Global handlers must live where Phase 2 binds live |
| Library window, Import window, confirm popups | New `UI_Library.lua` / `UI_Import.lua` | `UI_Window.lua` helper | Windows reuse the geometry-persistence pattern |
| Debounce timer for preview | `UI_Import.lua` only | `tools/check_static.py` allow-list | Timer must never be reachable from the send path |

## Standard Stack

No external dependencies. Native APIs only.

### Core
| API / Template | Where verified | Purpose | Notes |
|----------------|----------------|---------|-------|
| Lua 5.1 string library (`gmatch`, `find`, `match`, `format`, `byte`) | language | Parser | No `utf8` lib in 5.1; existing `Story.Split` already handles UTF-8 continuation bytes |
| `ScrollingEditBoxTemplate` | [VERIFIED: wow-ui-source forever, Blizzard_SharedXML/Shared/Scroll/ScrollTemplates.xml/.lua] | Multi-line paste box with scrollbar | Children: `.ScrollBox.EditBox` (multiLine, autoFocus=false). Mixin: `GetText()`, `SetText(t)`, `GetEditBox()`, `SetFocus()`, `RegisterCallback("OnTextChanged", fn, owner)` (callback args `editBox, userChanged`), `maxLetters` key value |
| `WowScrollBoxList` + `MinimalScrollBar` + `CreateScrollBoxListLinearView` + `CreateDataProvider` | [VERIFIED: already used in UI.lua] | Library list, preview list | Reuse the extent-calculator + `FullUpdate`+`ReinitializeFrames` pattern |
| `StaticPopupDialogs` / `StaticPopup_Show(which, text_arg1, text_arg2, data)` | [VERIFIED: wow-ui-source forever Blizzard_StaticPopup/StaticPopup.lua:309, :700-750] | Delete confirm, Switch confirm, Replace/Save-as-new | 3 buttons: `button1` -> `OnAccept(dialog, data)`, `button2` -> `OnCancel`, `button3` -> `OnAlt(dialog, data, "clicked")` (legacy path; `noCloseOnAlt` optional). Existing `LMTYAS_RESTART` popup proves the mechanism in game |
| `BasicFrameTemplateWithInset`, `UIPanelButtonTemplate`, `InputBoxTemplate` | existing pattern (UI.lua) | Window chrome, buttons, title field | Plain Blizzard default per CONTEXT |
| `C_Timer.NewTimer(0.3, fn)` (+ `:Cancel()`) or generation-counter + `C_Timer.After` | [ASSUMED: standard API; test stub has `After`/`NewTimer`] | Debounce | Allowed only in `UI_Import.lua`; add to the static-check allow-list |

### Supporting (existing project modules to extend)
| Module | Change |
|--------|--------|
| `Story.lua` | `Validate` walks all nodes + choices; `Walk`/`BuildPath`; graph `Fingerprint`; `Stats`; keep `LinearLines`/`BuildPlaylist` as thin wrappers (5 test references) |
| `Player.lua` | choice state, picks, `Choose`, branch-aware `Prev/Skip/JumpTo/Restart`, per-story positions, `Load(id, opts)`, `Reload` |
| `DB.lua` | `stories` subtable in `LMTYAS_DB`; `positions` subtable in `LMTYAS_CharDB`; defensive init |
| `UI.lua` | choice prompt/option row types, tail option elements, send-button "Pick an option" state, Library button |
| `Entry.lua` / `Bindings.xml` | 9 `LMTYAS_CHOOSE_n` binds, `LMTYAS_Choose(n)`, new Copy strings, 3-4 new popups |
| `UI_Window.lua` | new generic helper `Window.Setup(frame, store, opts)` for the Library and Import windows (leave the prompter code path alone) |
| `tools/check_static.py`, `.luacheckrc`, `lmtyas.toc`, `tools/build.py` (reads the TOC) | allow-list entry, new globals, new files |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Store source only, re-parse on load | Store source + parsed nodes | Parsed copy doubles SavedVariables size and can drift from source; re-parse costs microseconds for a few dozen stories. Recommended: source only |
| `ScrollingEditBoxTemplate` | Plain `EditBox` inside `UIPanelScrollFrameTemplate` | Template is the modern path and its internals are verified; the older scroll frame is the fallback if the template misbehaves in game |
| StaticPopup with `button3` for Replace/Save as new | Custom 3-button frame | StaticPopup is simpler; custom only if taint shows up in game |

**Installation:** none. **Package Legitimacy Audit:** not applicable. This phase installs no external packages (no npm/pip/cargo packages are added to the addon). Dev tooling (lupa venv, luacheck) is unchanged.

## Architecture Patterns

### System Architecture Diagram

```
 paste/typing --> [ScrollingEditBox] --OnTextChanged--> debounce 0.3s (C_Timer, UI_Import only)
                                                              |
                                                              v
                                   Parse.Run(text) --> { nodes, background, items[], errors[], warnings[] }
                                                              |
                         preview list (badges, byte flags) <--+--> Story.Validate(candidate story)
                                                              |
                  Save (errors==0, title ok) --> title clash? --popup Replace / Save as new / Cancel
                                                              v
                                   Own.Save(title, source) --> LMTYAS_DB.stories[u:id] = {id,title,source,created,modified}
                                                              |  fire LIBRARY_CHANGED
 DB_READY: Own.RegisterAll() --Parse+Validate each--> ns.Library["u:..."]  (bad ones flagged, listed in Library)
                                                              |
 Library window (own + bundled) --Tell--> Player.Load(id,{resume=true}) --reads--> charDb.positions[id]
                                                              |
                         Story.Walk(story, picks) --> rows[] (+ pending choice row?)
                                                              |
  Send key/click --> Player.Next(): row sendable ? Sender.Send : (choice row ? refuse "choice_pending")
  1..9 key / option click --> Player.Choose(n): picks[#picks+1]=n, append rows of target section, cursor -> first stop
  Prev: previous stop is a resolved choice ? unpick + truncate rows : normal move
                                                              |
                       saveResume(): charDb.resume + charDb.positions[id] = {fp,index,kind,text,token,picks,pos}
                                                              v
                       CURSOR_CHANGED event --> UI.Refresh (rows + tail option elements)
```

### Recommended Project Structure
```
Parse.lua            # NEW pure logic: ns.Parse.Run(text) (no WoW API)
Own.lua              # NEW store: ns.Own.{Save,Delete,List,Get,RegisterAll}; DB_READY handler
Story.lua            # extended: Validate(all nodes), Walk, Fingerprint(graph), Stats
Player.lua           # extended: picks, Choose, positions map
UI.lua               # extended: option rows, Library button
UI_Library.lua       # NEW window
UI_Import.lua        # NEW window (only file besides Echo.lua allowed to use C_Timer)
Entry.lua            # + LMTYAS_Choose, Copy strings, popups, slash handlers registered via ns.SlashHandlers
Bindings.xml         # + 9 choose binds (before the do-not-package probe block)
tests/parse_spec.lua, walk_spec.lua, branch_spec.lua, own_spec.lua, library_spec.lua, import_ui_spec.lua
```

TOC order (matters, see Pitfall 2): `Core, DB, Story, Parse, Stories\Starter, Own, Sender, Player, Echo, UI, UI_Sheet, UI_Window, UI_Library, UI_Import, Minimap, Entry`. `Own.lua` MUST load before `Player.lua` so its `DB_READY` listener runs first (listeners run in registration order, `Core.lua` `ns.Events:Fire`). Dev files remain inside the `#@do-not-package@` block.

### Pattern 1: Node schema additions (stay on schema 1)
**What:** Additive, optional fields. `nodes[name] = { lines = {...}, choice = { prompt = "...", options = { { label = "...", target = "node" }, ... } }, next = "node" }`. A node has at most one of `choice` / `next`. Old validators/data ignore the new fields, bundled stories are untouched, so no schema bump or migration is needed. The Phase 1 `start = "main"` convention is kept: the parser names the implicit start section `main`.
**Own-story record in SavedVariables:** `LMTYAS_DB.stories["u:7"] = { id = "u:7", title = "...", source = "<raw text>", created = <time>, modified = <time> }`. Derived at load: `story = Parse.ToStory(record)` giving `{ id, schema = 1, rev = modified, title, start = "main", nodes, background, meta = { own = true } }`.
**Id allocation:** `LMTYAS_DB.storySeq` counter, `u:<seq>`, loop while the id exists. Do not use `time()` alone (two saves in one second).

### Pattern 2: Walked-path playlist (the core Player change)
**What:** `Story.Walk(story, picks)` returns `rows, pending, used`. It appends each node's rows (existing per-line row builder, now tagging `node` and `src`), then:
- node has `choice`: append one row `{ kind = "choice", node = name, prompt = ..., options = {labels}, picked = k or nil, bytes = 0 }`. If `picks[pi]` is an integer within `1..#options`, set `picked`, `pi = pi + 1`, continue at the target node; otherwise stop (that choice is pending).
- node has `next`: continue at the target (bounded: stop with a defensive cap, see Pitfall 5).
- neither: end of story.
`Player` keeps `rows` = the result and `picks` = array of integers. Pick = push + re-walk (or append only the new tail; append is O(n) either way and trivially fast). Unpick = pop + truncate rows after the choice row index and clear its `picked`.
**Why:** every existing index-keyed structure (`overrides`, `rowStatus`, `pending[].idx`, ScrollBox element index, `saveResume`) keeps meaning "row index". The pending choice is always the LAST row, so options can be rendered as tail elements without breaking the `element.index == row index` invariant used by `ScrollToCurrent` and `JumpTo`.
**Stop rows:** define `isStop(row) = IsSendable(row.kind) or (row.kind == "choice" and not row.picked)`. `NextSendable`/`PrevSendable` (names kept) use it. Resolved choice rows are skipped like notes. `RowPhase` and `leadStartOf` already treat notes as lead rows; treat `choice` rows (resolved) the same way as `note` for the "lead" run.

### Pattern 3: Branch-aware navigation rules
- `Next` on a pending choice row: return `{ ok = false, sent = false, reason = "choice_pending" }`, nothing sent, nothing changes. Add `Copy.errors.choice_pending = "Pick an option first (press 1-N or click one)."`. Also covers the hidden-window chat print path in `LMTYAS_SendNext` (it already falls back to `Copy.errors[reason]`).
- `Choose(n)`: only when the cursor is on the pending choice row and `1 <= n <= #options`; else return `{ ok = false, reason = "no_choice" }` (silent no-op for the keybind). Pure navigation: bump `navGen` (protects pending echo rollback), `saveResume`, fire `CURSOR_CHANGED(state, nil, "pick")`.
- `Prev`: let `p` = nearest earlier stop-or-resolved-choice row. If it is a resolved choice, unpick it (D-13), truncate, clear `overrides/rowStatus` and prune `pending` entries with `idx` beyond the new `#rows`, cursor on the choice row, cause `"unpick"`. Otherwise the existing behaviour.
- `Skip` while on a pending choice: refuse with `choice_pending` (a skip would have no target).
- `JumpTo(i)` onto a resolved choice row = unpick and sit on it (consistent with D-13; gives the teller a click path to re-pick). Jumping to other earlier rows keeps picks.
- `Restart`: `picks = {}`, rebuild rows (D-13).
- `IsMidStory`: true when past the first stop and not finished (a pending choice counts as mid-story).
- The counter becomes `pos / sendableTotal` over the walked rows; append `+` while a choice is pending (the total is not known yet). Discretion item.

### Pattern 4: Per-story positions and resume
- Keep `charDb.resume` (the record for the currently loaded story; Phase 2 tests and migration stay valid) and add `charDb.positions[storyId]` with the same shape plus `picks` and `pos`. `saveResume()` writes both.
- Record shape: `{ storyId, fp, index, kind, text, token, picks = {int...}, pos = <sendable ordinal> }`. Allowed `kind` additionally includes `"choice"` (with `text = prompt`) for a cursor parked on a pending choice. Do NOT add `choice` to `Story.KINDS` (that table validates authored lines and must keep rejecting it).
- Restore (shared by `Resume` and `Load{resume=true}`): validate record (picks is an array, length cap ~100, each integer 1..9); `Story.Walk(story, picks)`; accept if the walk consumed every pick and (fp equal and `rows[index]` is a stop or `index == #rows+1`). If fp differs: if the walk consumed every pick, remap by row content exactly as Phase 2 does (nearest index with equal kind/text/token; for kind `choice` match on prompt); otherwise `notice = "changed"` and start from the beginning (D-14 fallback, `Copy.resumeChanged`).
- On `Player.Load(id)` without resume (existing dev/test usage) keep today's "start fresh" behaviour. Library Tell uses `Load(id, { resume = true })`. If the saved position is finished (`index > #rows`), start over instead (recommended; a finished story is told again).
- Hygiene: prune `positions` entries for ids not in `ns.Library` at `DB_READY` and cap the table (e.g. 200). Delete the entry when an own story is deleted. SavedVariables are untrusted: `positions` and each record are validated with the same `validRecord`.
- When the current story is replaced by Edit text/Save: after `Own.Save` fires `LIBRARY_CHANGED`, call `Player.Reload()` which re-restores from the saved record (fp differs, so Phase 2 remap applies, with the picks check above). When it is deleted: `Player.Load(ns.DEFAULT_STORY_ID)`.

### Pattern 5: Graph fingerprint (compat-preserving)
Hash every node in SORTED name order (`pairs` order is not deterministic): node name, each line (`kind`, `token`, `text`), `choice.prompt` and each option's `label`/`target`, `next`. To avoid invalidating every existing Phase 2 resume record, when the story is "linear" (only the start node, no `choice`, no `next`) return exactly the old value (`Fingerprint(LinearLines(story))`). `Story.Fingerprint` currently takes a lines list (tests call it that way): keep that signature working and add `Story.GraphFingerprint(story)`; `Player` uses the latter.

### Pattern 6: Parser classification order (per non-empty, trimmed line; keep original line numbers for messages)
1. Normalise first: strip a UTF-8 BOM, convert `\r\n` and `\r` to `\n`, tabs to spaces, then split with `(text .. "\n"):gmatch("(.-)\n")`. Skip empty lines but keep the physical line number.
2. Inside `@background`: `## Heading` (`^##%s*(.-)$`, non-empty) starts a sheet section; every other non-empty line is body text of the current section (joined with `\n`); text before the first heading is an error; a leading single `#` is body text here, not a note. Map to `{ {heading, text}, ... }` and let `Story.Validate` (`validateBackground`) check limits (20 sections, 20000 bytes).
3. `@name` (`^@([%w_%-]+)$`, lowercased): new section. `@background` reserved. Duplicate name = error. `@main` before any content names the start section; a start section that already has content plus an `@main` = duplicate error. An empty section = warning ("section is empty and ends the story").
4. `say:`/`/s ` (case-insensitive prefix, stripped): say. Empty remainder = error. This is checked BEFORE the marker rules so `say: *x*`, `say: #x`, `say: ->x` are literal (D-02 escape hatch).
5. `/e `/`/me ` (and bare `*text*` with length > 2, first and last char `*`): emote with markers stripped. Empty = error.
6. `# text`: note (empty note: drop with a warning). Outside `@background` a `##` line is simply a note whose text starts with `#`.
7. `? prompt`: choice start (empty prompt = error). Next non-blank lines must be `-> Label @target` (2-9). Any other line before the next `@` = error ("lines after a choice are unreachable"). Fewer than 2 or more than 9 options = error.
8. `-> Label @target` / `-> @target`: pattern `^%->%s*(.-)%s*@([%w_%-]+)$`. Label required inside a choice, forbidden outside (bare goto). A goto ends the section: further content lines before the next `@` = error ("unreachable after goto"). A labelled option outside a choice = error ("stray option").
9. `/TOKEN` alone (`^/(%a+)$`, uppercased, whitelist `Story.ANIM_TOKENS`): anim. Any other line starting with `/` = error `"/<word> is not a storyteller animation"` (D-06; never imported as say). Sanitize any user text before it goes into a message (see Pitfall 6).
10. Otherwise say. A line that starts with `*` but does not end with `*` is a say line plus a warning ("starts with * but is not closed; use say: to silence"). Lines of the form `->` / `@` / `?` / `#` that match no rule above stay errors, never silent say.
All text goes through `Story.Sanitize` (strips `|` and control bytes); when anything was stripped add a warning. Lines over 255 bytes: warning with the split count from `Story.Split`. Preview item shape: `{ line = <physical line no>, kind = say|emote|note|anim|section|choice|option|goto|error, text/token/label/target, bytes, parts }` plus `errors[]`/`warnings[]` lists `{ line, msg }`.

### Pattern 7: Validator generalisation (`Story.Validate`)
Factor the existing per-line checks into `validateLines(lines, errors, prefix)`; call it for every node (prefix `""` for the start node keeps current messages, `"node 'x' "` otherwise; check `tests/story_spec.lua`/others that match message text before changing wording). Add: node names are strings; `choice.prompt` non-empty, no `|`/control; `#options` in 2..9; each `label` non-empty and bounded (e.g. 80 bytes), no `|`/control; every `target` and every `next` exists; a node cannot have both `choice` and `next`; goto-only cycles are errors; at least one sendable line reachable from `start` (replaces the start-node-only check). Warnings: unreachable nodes, terminal sections when more than one terminal exists ("branch ends here without rejoining"; the precise rule is an Open Question), long lines. Size caps live in `Story` constants: `MAX_NODES`, `MAX_ROWS`, `MAX_SOURCE_BYTES` (checked by the parser/Own, not Validate, because bundled stories carry no source).

### Anti-Patterns to Avoid
- **Storing nodes and source both.** Drift and double size. Re-parse source on load.
- **Re-using `Story.KINDS` for the choice row kind.** It would let a stored authored line of kind `choice` validate.
- **Putting option rows in the middle of the list.** Breaks `element.index == row index`. Options are tail elements only (a resolved choice shows prompt plus the picked label in one row).
- **Walking the graph without a bound.** A goto cycle or a choice loop would grow rows forever.
- **Rebuilding the DataProvider only when the row count changes** (current `UI.Refresh` logic). A pick or unpick can leave the count equal; rebuild on cause `pick`/`unpick`/`load`/`restart`/`resume` and whenever the rows signature changes.
- **Timers or `OnUpdate` outside `UI_Import.lua`.**
- **Auto-sending anything from a pick** (deferred idea; picks stay pure navigation).

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Multi-line input with scrolling and cursor-into-view | Custom EditBox in a bare ScrollFrame | `ScrollingEditBoxTemplate` | Verified Blizzard widget; handles scroll sync, Enter/Escape callbacks |
| Long list rendering | Manual row pool | ScrollBox + DataProvider (already in `UI.lua`) | Project rule, existing extent-calculator pattern |
| Confirm dialogs | Custom modal frames | `StaticPopupDialogs` with pre-formatted `text_arg1` | Works in game already (`LMTYAS_RESTART`); 3 buttons supported |
| 255-byte splitting | New splitter | `Story.Split` / `Story.ByteFlag` | UTF-8 safe, terminating, already tested |
| Text sanitising | New escape stripper | `Story.Sanitize` | One definition of forbidden bytes (`|`, controls) |
| Window position/size persistence | Per-window ad hoc code | Extract a small generic `Window.Setup` from `UI_Window.lua`'s validation logic | `Restore` already validates untrusted SavedVariables (finite, bounded, valid anchors) |
| Hashing for fingerprints | New hash | Existing djb2 loop in `Story.Fingerprint` | Same 32-bit contract |
| Serialization of own stories | LibSerialize etc. | Plain Lua tables in SavedVariables | CLAUDE.md: no libs; the store is just strings and numbers |

**Key insight:** the parser and the graph walker are small but edge-case heavy; they are the only genuinely new algorithms. Everything else is wiring existing patterns, so effort should go into specs for the parser, walker and Player navigation rather than into UI polish.

## Runtime State Inventory

Not a rename/refactor phase. There is, however, one data-shape change:

| Category | Items Found | Action Required |
|----------|-------------|------------------|
| Stored data | `LMTYAS_CharDB.resume` (single record, Phase 2 shape) | Code edit + defensive migration: keep `resume`, add `positions`; first load of a Phase 2 save has no `positions[...]`, so seed it from `resume` on first `saveResume` (no data migration needed) |
| Stored data | Phase 2 fingerprints of bundled stories | Compat fingerprint for linear stories (Pattern 5), otherwise users get a spurious "Story was updated" notice |
| Live service config | None | None |
| OS-registered state | None | None |
| Secrets/env vars | None | None |
| Build artifacts | `dist/` zips, `tools/build.py` reads the TOC | New files must be in the TOC; rebuild the dev zip (project memory: owner installs from a fresh zip, give the exact path) |

## Common Pitfalls

### Pitfall 1: Static check bans the debounce timer
**What goes wrong:** `tools/check_static.py` fails the build on `C_Timer`/`NewTimer` anywhere except `Echo.lua`.
**Why:** the ban protects the hardware-event send path.
**How to avoid:** add `"UI_Import.lua": {"C_Timer"}` to `ALLOWED` in `tools/check_static.py` (and any test that asserts the allow-list, e.g. `probe_release_spec`/`test_build.py`). Keep the timer inside `UI_Import.lua` only, never in Player/Sender/Entry. Use a generation counter so a stale timer is a no-op.
**Warning signs:** `forbidden token C_Timer` from the static check.

### Pitfall 2: Own stories registered after `Player:Resume`
**What goes wrong:** `Player.lua`'s `DB_READY` handler runs `Resume`; if the resume record points at `u:3` and the own store has not registered yet, `validRecord` fails (`not ns.Library[...]`), the teller silently lands on the starter and `saveResume` OVERWRITES the saved position.
**How to avoid:** `Own.lua` before `Player.lua` in the TOC (listeners fire in registration order). Add a spec that saves an own story, simulates a reload (`DB:Init` again), and asserts resume returns to it. Also: do not prune `positions` for ids until after own registration.

### Pitfall 3: Fingerprint change invalidates Phase 2 records
See Pattern 5. A naive "hash all nodes" rewrite changes the hash of the bundled starter and yields `notice = "updated"` for every existing user on the first launch after upgrade. Keep the linear compat value.

### Pitfall 4: Non-deterministic graph iteration
`pairs()` order over `nodes` differs between sessions and between lupa and the client. Any fingerprint, validator message ordering or "first error" shown to the user must iterate sorted node names, or resume fingerprints will flip and tests become flaky.

### Pitfall 5: Unbounded walks
A pure goto cycle (`@a -> @b`, `@b -> @a`) or a loop through a choice makes the walker append forever. Validator: goto-only cycles are errors. Walker: hard `MAX_ROWS` cap (for example 2000) that ends the walk. Choice loops that revisit sections are legitimate ("ask again"); they only lengthen the walked path.

### Pitfall 6: Escape sequences in FontStrings
User-pasted `|cffff0000...|r` or `|Hitem:...|h` would be interpreted by FontStrings in preview rows, error messages and titles. The parser strips `|` from content via `Story.Sanitize`, but MESSAGES that quote raw user text (`"/dance is not..."`), the title field, labels and prompts must be sanitized too. Titles are validated like other text (no `|`, no controls, length cap about 60 bytes).

### Pitfall 7: Index-keyed state after truncation
`overrides`, `rowStatus` and `pending[].idx` are keyed by row index. After unpick/truncate, clear entries with index greater than the new `#rows` and drop pending records beyond it. `navGen` must be bumped on pick/unpick so a late echo timeout (`EchoTimeout` rollback guard `p.navGen == navGen`) cannot move the cursor to a stale index.

### Pitfall 8: DataProvider rebuilt only on count change
`UI.Refresh` currently rebuilds when `elementCount ~= #state.rows`. Picks append rows (count changes) but unpick truncates and the next pick may append the same count, leaving stale rows. Rebuild on pick/unpick causes (and track a rows version counter from Player in State).

### Pitfall 9: Button bar has no room for a Library button
At `UI.MIN_W = 360` the bottom bar (Prev 32 + Send 140 + Skip 32 + gaps + Restart 104) already uses about 316 of 328 available pixels. Put the Library button in the header row (between title and counter, or top right) instead; the title FontString is anchored `RIGHT` to the counter so it truncates cleanly. Do not add a second bar without recomputing `LIST_BOTTOM`.

### Pitfall 10: Losing a paste on accidental close
`tinsert(UISpecialFrames, name)` makes Escape close the import window and discard text. Do not register the import window in `UISpecialFrames` (or keep the in-memory draft and restore it on reopen). Persisting the draft to SavedVariables is not required.

### Pitfall 11: Unbounded paste and SavedVariables growth
Set the paste box `SetMaxBytes` to the cap plus headroom (about 4 KB) so a runaway paste cannot freeze the client, and report `over the size cap` as an error (a silent hard truncation at exactly the cap would hide it). Cap own-story count (for example 100) and per-story source size. Chosen numbers are [ASSUMED] (see Assumptions Log).

### Pitfall 12: StaticPopup text formatting
`StaticPopup_Show(which, text_arg1, text_arg2, data)`: pre-format the entire message in Lua and pass it as `text_arg1` with `text = "%s"`, rather than relying on `%d`/`%s` substitution rules. Pass the story id via `data` and read it in `OnAccept(dialog, data)`. Delete: `button1 = "Delete"`, `button2 = CANCEL`; Replace/Save as new: `button1 = "Replace"`, `button3 = "Save as new"` (`OnAlt`), `button2 = CANCEL`. `hideOnEscape = true`, `timeout = 0`, `whileDead = true` like the existing popup. In-game confirmation of the 3-button layout is needed.

### Pitfall 13: Invalid own stories vanish silently
If a saved source stops parsing (future parser change, hand-edited SavedVariables), skipping it with a chat print hides the teller's text. Keep the record, list it in the Library as a flagged row ("needs fixing", first error), and keep Edit text and Delete available.

### Pitfall 14: Hidden-window feedback
All new actions that report through the status line (picks, refusals) must also report via chat when the prompter is hidden, as `reportNav` does today (the owner uses binds with the window possibly closed).

## Code Examples

### Walker skeleton (pure Lua)
```lua
-- Source: derived from existing Story.BuildPlaylist; design for this phase
function Story.Walk(story, picks)
  local rows, pi, consumed = {}, 1, 0
  local name, steps = story.start, 0
  while name and steps < Story.MAX_WALK_STEPS and #rows < Story.MAX_ROWS do
    steps = steps + 1
    local node = story.nodes[name]
    if not node then break end
    appendLineRows(rows, node, name)                 -- existing per-line row logic + node tag
    if node.choice then
      local labels = {}
      for i, o in ipairs(node.choice.options) do labels[i] = o.label end
      local row = { kind = "choice", node = name, prompt = node.choice.prompt, options = labels, bytes = 0 }
      rows[#rows + 1] = row
      local k = picks and picks[pi]
      local opt = type(k) == "number" and node.choice.options[k]
      if not opt then return rows, row, consumed end  -- pending choice is the last row
      row.picked = k; pi = pi + 1; consumed = consumed + 1
      name = opt.target
    else
      name = node.next                                  -- nil ends the story
    end
  end
  return rows, nil, consumed
end
```

### Choose handler (Entry.lua pattern, mirrors LMTYAS_Prev)
```lua
function LMTYAS_Choose(n)
  local result = ns.Player:Choose(n)
  if not ns.UI:IsShown() then
    if result.ok then
      local s = ns.Player:State()
      print(ns.Copy.hiddenAt:format(s.pos, s.sendableTotal))
    end
  end
  return result
end
```
```xml
<!-- Bindings.xml, 9 entries, no default keys (Phase 1 D-22), placed before the do-not-package block -->
<Binding name="LMTYAS_CHOOSE_1" category="BINDING_HEADER_LMTYAS">
  LMTYAS_Choose(1)
</Binding>
```
```lua
BINDING_NAME_LMTYAS_CHOOSE_1 = "Choose option 1"   -- ... through 9 (loop at file scope is fine)
```
New globals (`LMTYAS_Choose`, `BINDING_NAME_LMTYAS_CHOOSE_1..9`) must be added to `.luacheckrc`.

### Three-button popup (verified mechanism)
```lua
-- Source: Blizzard_StaticPopup/StaticPopup.lua (forever): index 3 -> OnAlt(dialog, data, "clicked")
StaticPopupDialogs["LMTYAS_TITLE_CLASH"] = {
  text = "%s",
  button1 = "Replace", button2 = CANCEL, button3 = "Save as new",
  OnAccept = function(_, data) ns.UIImport:CommitSave("replace", data) end,
  OnAlt    = function(_, data) ns.UIImport:CommitSave("new", data) end,
  timeout = 0, whileDead = true, hideOnEscape = true,
}
StaticPopup_Show("LMTYAS_TITLE_CLASH", ns.Copy.titleClash:format(title), nil, { id = id })
```

### Paste box wiring
```lua
-- Source: ScrollTemplates.xml/.lua (forever branch)
local box = CreateFrame("Frame", nil, win, "ScrollingEditBoxTemplate")
box:RegisterCallback("OnTextChanged", function(_, editBox, userChanged) scheduleParse() end, box)
-- box:GetText() / box:SetText(src) ; box:GetEditBox():SetMaxBytes(cap + 4096)
local bar = CreateFrame("EventFrame", nil, win, "MinimalScrollBar")
ScrollUtil.InitScrollBoxWithScrollBar(box:GetScrollBox(), bar, ScrollUtil...) -- verify exact helper in-game
```
(The scroll-bar wiring helper name for a plain `WowScrollBox` should be checked against `ScrollUtil` in the forever source during planning; `InitScrollBoxWithScrollBar` is the expected name [ASSUMED].)

## State of the Art

| Old Approach | Current Approach | Impact |
|--------------|------------------|--------|
| `InputScrollFrameTemplate` | `ScrollingEditBoxTemplate` (SharedXML) | Verified present on Forever; use it |
| `UIDropDownMenu` for row actions | Buttons below the list (D-21 layout) | No menu needed this phase |
| Single resume record | `positions[storyId]` map plus current record | Phase 3 change |

**Deprecated/outdated for this phase:** `FauxScrollFrame`, `DoEmote`, global `SendChatMessage` (project rules unchanged; nothing in this phase touches the send API).

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | Size caps: source 32 KB, about 400-600 rows, 100 own stories, preview and positions caps | Pitfall 11 | Too low blocks legitimate long stories; too high bloats SavedVariables. Owner/planner may adjust constants (all in one `Story` block) |
| A2 | `ScrollUtil.InitScrollBoxWithScrollBar(scrollBox, scrollBar, view)` is the wiring call for a plain ScrollBox (the ScrollingEditBox's own ScrollBox already has its view from `OnLoad`; a scroll bar may need `ScrollUtil.AddManagedScrollBarVisibilityBehavior` or similar instead) | Code Examples | Scrollbar for the paste box may need different wiring; verify in `ScrollUtil.lua` of the forever branch before planning that task |
| A3 | `C_Timer.NewTimer(0.3, fn)` and `:Cancel()` behave as in retail on Forever | Standard Stack | Use the generation-counter + `C_Timer.After` fallback (no cancel needed) |
| A4 | Pasting multi-line text with `\r\n` into a multiline EditBox on Forever yields `\n` or `\r\n`; normalise both | Pattern 6 | None if normalised |
| A5 | Finished story + Tell should restart instead of resuming at the end | Pattern 4 | UX preference; trivially switchable |
| A6 | A pending-choice "+" suffix on the counter is acceptable | Pattern 3 | Cosmetic |
| A7 | `/em`, `/emote` are NOT accepted (CONTEXT lists only `/e`, `/me`) | Pattern 6 | They would show as "not a storyteller animation"; cheap to add if the owner wants |
| A8 | Warning rule "terminal section when >1 terminal exists" matches D-08's "branches that end without rejoining" | Pattern 7 | Wrong noise level in warnings only (never blocks Save) |
| A9 | The 3-button popup renders and routes `OnAlt` correctly in game (legacy path in source verified, in-game not verified) | Pitfall 12 | Fallback: two sequential 2-button popups or a custom frame |

## Open Questions

1. **Exact meaning of "branches that end without rejoining" (D-08 warning).**
   - Known: only a warning. Unclear: whether intentional multiple endings should warn.
   - Recommendation: warn only when the story has 2+ terminal sections AND at least one `goto` rejoin exists elsewhere (a hint that the author meant to rejoin). Otherwise stay silent. Planner can pick; low impact.
2. **Does the preview list show one item per physical line including section/choice/option rows?**
   - Recommendation: yes, one item per parsed line with kind badges `SAY/EMOTE/ANIM/NOTE/SECTION/CHOICE/OPTION/GOTO/ERROR`, errors in red, warnings in orange, matching `UI.lua` colors.
3. **Dev test story for branching** (`Dev/TestStories.lua`): add one so the owner can verify bindings in game (owner uses numpad 1-9 per project memory).
4. **Library "lines" column for branching stories:** recommend the count of sendable lines across ALL nodes (`Story.Stats`), shown with the `branch` tag.
5. **Owner-facing in-game checks** (cannot be tested offline): paste behaviour and scrolling of the paste box, 3-button popup, option-row clicks, numpad binds 1-9 picking while the window is closed, `/reload` mid-branch.

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Python venv + lupa (offline Lua 5.1 tests) | `tools/luatest.py` | yes | `.venv` present; suite result: 13 specs, 0 failures | - |
| gh CLI (source lookups) | research only | yes | - | WebFetch |
| WoW Forever client | in-game UAT | owner machine | 1.60.1 | - |
| luacheck | lint | not probed; CI uses it | - | `tools/check_static.py` |

No blocking missing dependencies.

## Validation Architecture

`workflow.nyquist_validation` is `false` in `.planning/config.json`: section skipped per instructions. (For the planner's convenience: the suite is `tools/luatest.py` over `tests/*_spec.lua` with `tests/wowstub.lua`; the stub's frames auto-create no-op methods, but template children such as `box.ScrollBox.EditBox` and `box:GetEditBox()` need stub support, and `StaticPopup_Show` only records the name, so new UI specs should extend the stub rather than the code under test.)

## Security Domain

`security_enforcement` is absent (treated as enabled). Local, offline addon: no network, no auth. Relevant ASVS-style concerns:

| Category | Applies | Control |
|----------|---------|---------|
| V5 Input validation | yes | Parser normalises and sanitises all pasted text (`Story.Sanitize`), `Story.Validate` on every own story at load, caps on size/rows/nodes/options/title, strict section-name pattern |
| V12 Data/file handling (SavedVariables untrusted) | yes | Defensive init for `stories`, `positions`, `picks` (types, integer ranges, array shape, length caps); invalid entries skipped and reported, never executed or trusted |
| Output encoding | yes | Strip `|` and control bytes from anything shown in FontStrings or sent; sanitize quoted user text in messages and titles |
| V2/V3/V4/V6 | no | No auth, sessions, access control or crypto |

| Threat | STRIDE | Mitigation |
|--------|--------|------------|
| Malicious pasted/shared text injects `|H` hyperlinks or `|c` colors | Tampering | Sanitize on parse and in messages (Pitfall 6) |
| Tampered SavedVariables with huge or cyclic graphs | DoS | Size caps, row cap in walker, goto-cycle error, defensive validation before registering |
| Chat-send abuse via text > 255 or control bytes | Tampering | Existing `Story.Split`/`Sanitize` in `Sender` path; choices never send |
| Hardware-event/automation breach via timer | Elevation | Timer confined to `UI_Import.lua`, static check enforced |

## Sources

### Primary (HIGH confidence)
- Repo source read in this session: `Story.lua`, `Player.lua`, `UI.lua`, `UI_Window.lua`, `DB.lua`, `Entry.lua`, `Core.lua`, `Sender.lua`, `Bindings.xml`, `lmtyas.toc`, `tools/check_static.py`, `tests/wowstub.lua`, `Stories/Starter.lua`, `.planning/phases/03-.../03-CONTEXT.md`, `02-RESEARCH.md`
- Gethe/wow-ui-source `forever` branch (via `gh api`): `Blizzard_StaticPopup/StaticPopup.lua` (button3/OnAlt/OnAccept signatures, `StaticPopup_Show(which, text_arg1, text_arg2, data)`), `Blizzard_SharedXML/Shared/Scroll/ScrollTemplates.xml` and `.lua` (ScrollingEditBoxTemplate structure and mixin API), `Blizzard_StaticPopup_Game/GameDialogDefs.lua` (button3/noCloseOnAlt in use)
- Offline suite: `.venv/Scripts/python tools/luatest.py` -> `13 specs, 0 failures`

### Secondary (MEDIUM)
- Phase 2 research (`02-RESEARCH.md`) for previously verified ScrollBox/EditBox behaviours

### Tertiary (LOW, flagged in Assumptions Log)
- Timer API behaviour on Forever, scroll-bar wiring helper for the paste box, in-game rendering of the 3-button popup

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH, no new dependencies; templates verified in the forever source
- Architecture: HIGH for Story/Player/DB design (derived from reading the code); MEDIUM for UI behaviours pending in-game checks
- Pitfalls: HIGH, most come directly from the current code (load order, fingerprint, static check, index-keyed state)

**Research date:** 2026-11-20
**Valid until:** 2026-12-20 (stable; revisit if Forever ships a patch that touches ScrollTemplates or StaticPopup)
