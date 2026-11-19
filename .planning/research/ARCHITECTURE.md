# Architecture Research

**Domain:** WoW: Forever (Mainline FrameXML, Interface 16001) Lua addon: story teleprompter / line-by-line chat playback for roleplay
**Researched:** 2026-11-19
**Confidence:** MEDIUM-HIGH. The structure and UI patterns are well established. The chat and hardware-event rules come from the warcraft.wiki.gg pages for Forever 1.60.1. A few runtime behaviours need an in-game test; each is flagged inline.

---

## 0. Facts That Shape the Architecture (read first)

| Fact | Source / Confidence | Architectural consequence |
|------|--------------------|---------------------------|
| Forever "shares Mainline WoW's UI architecture". Its diffs are tracked against 12.1.5 (Midnight). | Patch 1.60.1/API changes (HIGH) | Use the **modern retail APIs**: Settings, ScrollBox/DataProvider, MenuUtil, Mixins, AddonCompartment. Do not use Classic UI idioms (UIDropDownMenu, FauxScrollFrame, InterfaceOptions_AddCategory). |
| "The addon disarmament changes introduced in Midnight, including secrets, will also be active in Forever." | Patch 1.60.1/API changes (HIGH) | Chat lockdown applies during encounters, M+, PvP matches and on communication-restricted maps such as dungeons and raids. Sends can fail there, so the Sender must handle failure and the UI must show it. |
| "SendChatMessage with the "EMOTE" chat type now requires a hardware event when called from addon code outside of instances." (Forever Beta 4) | Patch 1.60.1/API changes (HIGH) | In Forever, **SAY, YELL and EMOTE all need a hardware event**. No line type except animations can be sent from a timer. The rule is **one press = one chat message**. |
| `C_ChatInfo.SendChatMessage(msg, chatType, languageID, target)` is the current API. Global `SendChatMessage` was deprecated in 11.2.0. | wiki (HIGH) | Wrap it in `ns.Chat.Send()` and fall back to the global only if the namespaced function is nil. |
| `DoEmote` was deprecated in 12.0.0. The replacement is `C_ChatInfo.PerformEmote(emoteName, targetName, suppressMoveError)`, which is available in Forever 1.60.1. There is a server throttle of about 0.25 s. | wiki (HIGH) | Animation lines use PerformEmote. Pass `"none"` as the target so the emote does not hit the teller's current target. Whether PerformEmote needs a hardware event is **undocumented**. Assume it does, because it is always called from the press path anyway. |
| Chat messages are truncated at 255, and the limit is **bytes**, not characters. UTF-8 needs byte-safe splitting. | wiki + Talk page (HIGH / MEDIUM) | Split at authoring/import time so that each stored line is ≤ 255 bytes. Any overflow at send time becomes a "continuation" that needs another press. |
| `RestrictedForMacroChatMessages` (12.0.1): macro-initiated chat on observable channels is blocked during instance encounters. | Secret Values page (HIGH) | Do **not** route sending through `SecureActionButtonTemplate` with `type="macro"`/`macrotext="/say ..."`. Call the API directly from a plain Button's OnClick or from the binding. |
| Addon messages: 16-char prefix, 255-byte payload, 10-message burst per prefix refilling at 1/s. They return `Enum.SendAddonMessageResult`, including `AddOnMessageLockdown` (12.0). Trial and Veteran accounts cannot send addon messages in Forever. `SendAddonMessageLogged` exists "for user-generated content". | wiki (HIGH) | The sharing module needs its own throttled queue. Stories are user-generated text, so **use `SendAddonMessageLogged`**. The UI must handle "cannot send (trial / lockdown)". |
| `C_EncodingUtil.SerializeCBOR/DeserializeCBOR` are available in Forever. | wiki (HIGH). CompressString/EncodeBase64 are MEDIUM, not verified on the page. | Use native serialization for share and export strings, with no LibSerialize/LibDeflate. |
| TOC: `## Interface: 16001`. The suffixes `_Forever.toc` and `_Camelot.toc` are both recognized. The wiki says Camelot "may be changed to Forever in the future". | TOC format page (HIGH) | Ship a **single `lmtyas.toc`** with no suffix and `## Interface: 16001`. That avoids the Camelot→Forever rename problem. Add a suffix file only if multi-flavor support ever happens. |
| `[TextLocale]` and `[Game]` substitution work in TOC file paths. | TOC format page (HIGH) | v1 is English only, but `Locale\[TextLocale].lua` can be added later with no code change. Use an `L` table from the start anyway. |

**Needs in-game verification (put it in the Phase 1 spike):**
1. Confirm that a `<Binding>` Lua body and a plain `Button` OnClick both satisfy the hardware-event requirement for SAY and EMOTE in Forever. This is long-standing community knowledge, MEDIUM confidence.
2. Find out whether **one** hardware event allows **more than one** SAY/EMOTE call. Assume not, and design for it.
3. Check whether `PerformEmote` fails without a hardware event, and what it returns on throttle.
4. Find the actual uiMapIDs for Forever zones with `/dump C_Map.GetBestMapForUnit("player")`. Forever may use Classic-era map IDs (e.g. 1429 Elwynn) rather than retail ones. **Never hard-code retail map IDs from the wiki.**
5. Check that `C_RestrictedActions` exists in Forever for detecting lockdown. If it does not, detect lockdown from the send result instead.

---

## Standard Architecture

### System Overview

```
┌───────────────────────────────────────────────────────────────────────────┐
│                         INPUT LAYER (hardware events)                      │
│  ┌──────────────────┐  ┌──────────────────┐  ┌───────────────────────────┐ │
│  │ Bindings.xml     │  │ Teleprompter     │  │ Slash cmds (/lmtyas)      │ │
│  │ LMTYAS_SEND_NEXT │  │ "Send next" btn  │  │ open/close/next*  *(typed │ │
│  │ (calls Player)   │  │ OnClick          │  │  /cmd + Enter = HW event) │ │
│  └────────┬─────────┘  └────────┬─────────┘  └────────────┬──────────────┘ │
├───────────┴─────────────────────┴─────────────────────────┴────────────────┤
│                         CONTROL LAYER                                       │
│  ┌──────────────────────────────────────────────────────────────────────┐  │
│  │ Player (playback controller / state machine)                         │  │
│  │  cursor{storyId,nodeId,lineIdx,pendingTail}  next/prev/jump/choose   │  │
│  └───────┬─────────────────────────────┬────────────────────────────────┘  │
│          │ emits callbacks             │ calls synchronously                │
│          ▼                             ▼                                    │
│  ┌──────────────┐            ┌────────────────────┐   ┌──────────────────┐  │
│  │ Callback hub │            │ Sender (chat out)  │   │ Restrictions     │  │
│  │ (ns.Events)  │            │ say/emote/anim     │──▶│ (lockdown detect)│  │
│  └──────┬───────┘            │ byte-safe split    │   └──────────────────┘  │
│         │                    └────────────────────┘                         │
├─────────┴──────────────────────────────────────────────────────────────────┤
│                         PRESENTATION LAYER                                  │
│  ┌──────────────┐ ┌──────────────┐ ┌────────────┐ ┌──────────┐ ┌─────────┐  │
│  │ Teleprompter │ │ Library      │ │ Editor     │ │ Import   │ │Settings │  │
│  │ window       │ │ browser      │ │ (later)    │ │ (later)  │ │ panel   │  │
│  └──────────────┘ └──────────────┘ └────────────┘ └──────────┘ └─────────┘  │
├────────────────────────────────────────────────────────────────────────────┤
│                         DOMAIN / DATA LAYER                                 │
│  ┌──────────────────┐ ┌───────────────────┐ ┌──────────────┐ ┌──────────┐   │
│  │ Story model +    │ │ Library (registry)│ │ DB (SavedVars│ │ Text     │   │
│  │ validator        │ │ bundled ∪ user    │ │ + migrations)│ │ utils    │   │
│  └──────────────────┘ └───────────────────┘ └──────────────┘ │ (UTF-8)  │   │
│  ┌──────────────────┐ ┌───────────────────┐                  └──────────┘   │
│  │ Bundled stories  │ │ Comms (later)     │ ┌──────────────┐                │
│  │ (read-only Lua)  │ │ share/receive     │ │ Zone (later) │                │
│  └──────────────────┘ └───────────────────┘ └──────────────┘                │
└────────────────────────────────────────────────────────────────────────────┘
```

**Dependency direction is strictly downward.** UI depends on Player, Library and DB. Player depends on Library, Sender and DB. Sender depends only on TextUtil and the WoW API. Data modules never reference UI frames. Upward notification goes through the callback hub.

### Component Responsibilities

| Component | Owns | Talks to | Implementation |
|-----------|------|----------|----------------|
| **Init / Core** (`Core.lua`) | Private namespace, ADDON_LOADED/PLAYER_LOGIN bootstrap, module registry, event frame | Everything (wires it together) | `local addonName, ns = ...`. One hidden event frame with a `handlers[event]` table. |
| **Events hub** (`ns.Events`) | Internal pub/sub between modules (`CURSOR_CHANGED`, `STORY_LOADED`, `LIBRARY_CHANGED`, `SEND_FAILED`, `ZONE_CHANGED`) | Any module | `CreateFromMixins(CallbackRegistryMixin)` + `:GenerateCallbackEvents{...}`, or a ~30-line custom registry. |
| **DB** (`DB.lua`) | SavedVariables (`LMTYAS_DB` account-wide, `LMTYAS_CharDB` per character), defaults, schema version, migrations | Library, Player, Settings | Plain tables. `DB:Init()` on ADDON_LOADED for our addon name. |
| **Story model** (`Story.lua`) | Shape of a story, `Validate(story)`, `Normalize(story)`, line kinds, node traversal helpers | Library, Editor, Import, Comms | Pure Lua, no WoW API calls, so it can be unit tested outside the game (busted). |
| **Library** (`Library.lua`) | Registry merging bundled (read-only) and user stories. Lookup by id, list, filter by tag/zone, duplicate-to-edit, save/delete user story | DB, Story, bundled data files | `ns.Library:RegisterBundled(tbl)` called from each `Stories/*.lua`. Bundled stories stay in memory and are never copied into SavedVariables. |
| **Player** (`Player.lua`) | Playback cursor, `Next()` / `Prev()` / `JumpTo(i)` / `Choose(k)` / `EditPending(text)`, continuation of over-long lines, persistence of the cursor | Library (read), Sender (send), DB (cursor), Events (notify) | A state machine. **Must not** use timers for sending. Every send happens synchronously within the caller's hardware event. |
| **Sender** (`Sender.lua`) | Mapping line kind → API call, byte-safe split, `/e` vs animation, language arg, result/failure reporting | WoW chat API, TextUtil, Restrictions | `ns.Sender:SendLine(line) -> ok, sentText, remainder, err` |
| **Restrictions** (`Restrictions.lua`) | "Can I send right now?" (lockdown, instance, combat state), user-facing reason | Sender, UI | Wraps `C_RestrictedActions` if present (verify in Forever). `IsInInstance()` is the fallback. |
| **TextUtil** (`TextUtil.lua`) | UTF-8 byte-safe split at word boundaries, trimming, stripping invalid chat chars, escaping `|` | Sender, Import, Editor | Pure Lua (testable). |
| **Teleprompter UI** (`UI/Teleprompter.lua`+`.xml`) | Main window: title, current line (editable), upcoming lines list, Send/Prev/Skip buttons, choice buttons (later) | Player (commands), Events (updates) | Mixin + XML template, `ScrollBox` linear view for lines, `ButtonFrameTemplate`/`PortraitFrameTemplate` chrome, movable and resizable. |
| **Library UI** (`UI/Library.lua`) | Browse/search/select stories, show tags/zone/source credits | Library, Player:Load | ScrollBox + DataProvider. `MenuUtil` context menu (duplicate/delete/export). |
| **Settings** (`UI/Settings.lua`) | Options (default chat language, confirm-before-send, font size, lock window, show minimap/compartment) | DB | `Settings.RegisterVerticalLayoutCategory` + `Settings.RegisterAddOnSetting(cat, varName, key, LMTYAS_DB.settings, type, name, default)`. |
| **Entry points** | AddonCompartment, slash command, keybinding header | UI toggles | TOC `## AddonCompartmentFunc: LMTYAS_OnCompartmentClick` (global function). No LibDBIcon in v1. |
| **Editor** (later) | Create and modify user stories and line kinds, reorder, branching node editor | Story, Library, TextUtil | Multi-line `EditBox` inside a `ScrollFrame` (InputScrollFrameTemplate). ScrollBox for line rows. |
| **Import** (later) | Paste text → split into lines (sentences / paragraphs / markers like `*emote*`, `[sit]`), preview, save | TextUtil, Story, Library | A pure parser function `Import.Parse(text, opts) -> story`, plus a preview UI. |
| **Comms** (later) | Offer/request/transfer stories between players. Chunking, throttling, reassembly, versioning, consent | Story (validate!), Library, C_ChatInfo | Prefix `"LMTYAS"`. Serialize with CBOR → (compress) → base64-ish. Own queue or ChatThrottleLib. `SendAddonMessageLogged`. |
| **Zone** (later) | Current uiMapID plus parent chain, and suggestions of stories whose `zones` match | C_Map, Library, Events | `ZONE_CHANGED_NEW_AREA` + `PLAYER_ENTERING_WORLD`. Walk `C_Map.GetMapInfo(id).parentMapID`. |

---

## Recommended Project Structure

```
lmtyas/                          # repo root (CurseForge packager reads .pkgmeta)
├── .pkgmeta                     # packaging (ignore tests/, .planning/)
├── .luarc.json                  # LuaLS config + WoW API annotations (Ketho's vscode-wow-api)
├── tests/                       # busted specs for pure-Lua modules (Story, TextUtil, Import, migrations)
└── lmtyas/                      # the addon folder that ships
    ├── lmtyas.toc               # ## Interface: 16001  (single TOC, no suffix)
    ├── Bindings.xml             # auto-loaded; NOT listed in TOC
    ├── Locale/
    │   └── enUS.lua             # ns.L table (English only in v1)
    ├── Core/
    │   ├── Core.lua             # namespace, event dispatcher, module registry, slash cmds
    │   ├── Events.lua           # internal callback hub
    │   ├── TextUtil.lua         # UTF-8 byte-safe split, sanitizing
    │   ├── DB.lua               # SavedVariables defaults + migrations
    │   └── Restrictions.lua     # lockdown/instance detection
    ├── Model/
    │   ├── Story.lua            # schema constants, Validate, Normalize, traversal
    │   └── Library.lua          # bundled + user registry
    ├── Playback/
    │   ├── Sender.lua           # line → chat/emote API
    │   └── Player.lua           # cursor/state machine
    ├── Stories/                 # bundled read-only content, one file per story
    │   ├── _index.lua           # optional: ordering / collections
    │   └── campfire_*.lua       # ns.Library:RegisterBundled({...})
    ├── UI/
    │   ├── Templates.xml        # shared virtual templates (line row, choice button)
    │   ├── Teleprompter.xml
    │   ├── Teleprompter.lua     # LMTYAS_TeleprompterMixin
    │   ├── Library.lua
    │   ├── Settings.lua
    │   └── Entry.lua            # compartment fn, binding globals
    ├── Editor/                  # (later milestone)
    ├── Import/                  # (later)
    ├── Comms/                   # (later)
    └── Zone/                    # (later)
```

**TOC load order** (order is significant: everything in one addon shares `ns`, and later files can rely on earlier ones being defined):

```
## Interface: 16001
## Title: Let Me Tell You A Story
## Notes: Teleprompter for campfire storytelling
## Author: tjoffe75
## Version: @project-version@
## SavedVariables: LMTYAS_DB
## SavedVariablesPerCharacter: LMTYAS_CharDB
## IconTexture: Interface\Icons\INV_Misc_Book_09
## AddonCompartmentFunc: LMTYAS_OnCompartmentClick
## AddonCompartmentFuncOnEnter: LMTYAS_OnCompartmentEnter
## AddonCompartmentFuncOnLeave: LMTYAS_OnCompartmentLeave
## Category: Roleplay

Locale\enUS.lua
Core\Core.lua
Core\Events.lua
Core\TextUtil.lua
Core\DB.lua
Core\Restrictions.lua
Model\Story.lua
Model\Library.lua
Stories\_index.lua
Stories\campfire_example.lua
Playback\Sender.lua
Playback\Player.lua
UI\Templates.xml
UI\Teleprompter.xml
UI\Teleprompter.lua
UI\Library.lua
UI\Settings.lua
UI\Entry.lua
```

### Structure Rationale

- **Core/Model/Playback/UI split.** The pure-Lua layers (TextUtil, Story, Import parser, DB migrations) can be tested with `busted` outside the client. Only UI and Sender touch WoW-only APIs. Testing the pure layers is the main defence against data bugs that are expensive to debug in game.
- **Stories/ as Lua data files, not SavedVariables.** Bundled content is versioned with the addon, read-only, and never bloats SavedVariables. Updating the addon updates the stories automatically.
- **Bindings.xml at the addon root.** The client auto-loads it. Listing it in the TOC is wrong (wiki).
- **No embedded libraries in v1.** Everything needed (Settings, ScrollBox, MenuUtil, CallbackRegistryMixin, CBOR, AddonCompartment) is native in Mainline FrameXML. This matches the PROJECT.md "minimal libs" constraint. Revisit ChatThrottleLib only for Comms.

---

## Architectural Patterns

### Pattern 1: Private addon namespace + single event dispatcher

**What:** Every file starts with `local addonName, ns = ...`. Modules hang off `ns`. There is one event frame and a handler table. Globals are limited to the SavedVariables, the compartment callbacks, the `BINDING_*` strings and one optional debug handle.
**When:** Always (standard practice, e.g. in BigWigs, WeakAuras, Blizzard's own addons).
**Trade-offs:** Minimal global pollution and no taint vectors. Cross-addon integration (TRP3) later needs a deliberately exposed API table.

```lua
-- Core/Core.lua
local addonName, ns = ...
ns.modules = {}
local frame = CreateFrame("Frame")
local handlers = {}
function ns:RegisterEvent(event, fn)
  handlers[event] = handlers[event] or {}
  table.insert(handlers[event], fn)
  frame:RegisterEvent(event)
end
frame:SetScript("OnEvent", function(_, event, ...)
  for _, fn in ipairs(handlers[event]) do fn(event, ...) end
end)
ns:RegisterEvent("ADDON_LOADED", function(_, name)
  if name ~= addonName then return end
  ns.DB:Init()                 -- SavedVariables are available now
  for _, m in ipairs(ns.modules) do if m.OnInit then m:OnInit() end end
end)
ns:RegisterEvent("PLAYER_LOGIN", function()
  for _, m in ipairs(ns.modules) do if m.OnLogin then m:OnLogin() end end
end)
```

### Pattern 2: "One press → one message": synchronous send in the input handler

**What:** Every outbound chat call happens **synchronously** inside a Button `OnClick` or a `<Binding>` body. Nothing is queued for later. `C_Timer.After`, `OnUpdate` and event callbacks are **not** hardware events, so a deferred send fails silently or errors outdoors.
**Why a plain Button rather than SecureActionButton:** `C_ChatInfo.SendChatMessage` is hardware-event-restricted, not protected (secure-only). A SecureActionButton with `type="macro"` would hit `RestrictedForMacroChatMessages` in encounters, adds combat-lockdown attribute rules, and gains nothing. A plain button also works in combat (frames that are not protected can be clicked during combat).
**Binding wiring:** Bind directly to Lua so that there is exactly one code path:

```xml
<!-- Bindings.xml (root of addon folder, not in TOC) -->
<Bindings>
  <Binding name="LMTYAS_SEND_NEXT" header="LMTYAS" category="ADDONS">
    LMTYAS_SendNext()
  </Binding>
  <Binding name="LMTYAS_PREV" header="LMTYAS" category="ADDONS">
    LMTYAS_Prev()
  </Binding>
  <Binding name="LMTYAS_TOGGLE" header="LMTYAS" category="ADDONS">
    LMTYAS_Toggle()
  </Binding>
</Bindings>
```

```lua
-- UI/Entry.lua
local _, ns = ...
BINDING_HEADER_LMTYAS = "Let Me Tell You A Story"
BINDING_NAME_LMTYAS_SEND_NEXT = "Send next line"
BINDING_NAME_LMTYAS_PREV = "Previous line"
BINDING_NAME_LMTYAS_TOGGLE = "Toggle teleprompter"
function LMTYAS_SendNext() ns.Player:Next() end   -- same function the button's OnClick calls
function LMTYAS_Prev() ns.Player:Prev() end
function LMTYAS_Toggle() ns.UI.Teleprompter:Toggle() end
```

An alternative is `<Binding name="CLICK LMTYAS_SendButton:LeftButton">`, which needs a named global button. Calling a Lua function is simpler and does not depend on the window being shown. That matters because the teller may hide the window and use only the key. (The `category` attribute and the hardware-event status of binding bodies are MEDIUM confidence: verify in the Phase 1 spike.)

### Pattern 3: Sender as a pure "line → API" adapter returning a remainder

**What:** `Sender:SendLine(line)` sends **at most one** chat message and returns any unsent remainder. The Player stores the remainder as `cursor.pendingTail`. The next press sends the tail before advancing. A badly authored 400-byte line therefore still works, at two presses.

```lua
-- Playback/Sender.lua
local _, ns = ...
local Send = (C_ChatInfo and C_ChatInfo.SendChatMessage) or SendChatMessage
local Emote = (C_ChatInfo and C_ChatInfo.PerformEmote) or DoEmote
local MAX = 255

function ns.Sender:SendLine(line, text)
  local ok, reason = ns.Restrictions:CanSendChat()
  if not ok then return false, nil, text, reason end
  if line.kind == "anim" then
    Emote(line.token, "none")               -- token e.g. "SIT", "POINT"
    return true, line.token, nil
  elseif line.kind == "note" then
    return true, nil, nil                    -- teller-only, never sent
  end
  local chatType = (line.kind == "emote") and "EMOTE" or (line.kind == "yell" and "YELL" or "SAY")
  local head, tail = ns.TextUtil.SplitBytes(text, MAX)   -- UTF-8 + word boundary safe
  Send(head, chatType, ns.DB:GetLanguageID())
  return true, head, tail
end
```

Line kinds: `say`, `emote` (`/e` text), `anim` (PerformEmote token), `note` (stage direction shown only to the teller, which auto-advances without sending). `yell` is optional. An `anim` line can carry an optional `text` so that "/e sits by the fire" plus the SIT animation are one logical step. That step still costs **two presses** unless PerformEmote turns out not to consume the hardware event: test this.

### Pattern 4: Story as a node graph from day one (linear = one node)

**What:** Even v1 linear stories use the branching-capable shape. A linear story is one node with `next = nil`. Branching later adds nodes and `choices` with **no SavedVariables migration**, and the cursor is already `{nodeId, lineIdx}`.

```lua
-- Stories/campfire_example.lua
local _, ns = ...
ns.Library:RegisterBundled({
  id = "b:the-fallen-lantern",     -- "b:" bundled, "u:" user (u:<realm-name>-<time>-<rand>)
  schema = 1,
  rev = 3,                          -- bump when content changes → invalidates saved cursor
  title = "The Fallen Lantern",
  author = "lmtyas",
  lang = "enUS",                    -- story text language (UI is English regardless)
  tags = { "campfire", "ghost", "elwynn" },
  zones = { 1429 },                 -- uiMapIDs (VERIFY Forever IDs in game)
  sources = { { title = "Elwynn Forest", url = "https://warcraft.wiki.gg/wiki/Elwynn_Forest" } },
  start = "intro",
  nodes = {
    intro = {
      lines = {
        { kind = "anim",  token = "SIT" },
        { kind = "note",  text = "Wait for everyone to settle." },
        { kind = "say",   text = "Have you ever wondered why the lantern on the Goldshire road never goes out?" },
        { kind = "emote", text = "leans closer to the fire, lowering their voice." },
      },
      -- linear: next = "middle"; branching (later):
      choices = {
        { label = "Audience is spooked", target = "ghost" },
        { label = "Audience laughs",     target = "comic" },
      },
    },
    ghost = { lines = { ... } },
    comic = { lines = { ... } },
  },
})
```

**Validator rules (Story.Validate):** `start` exists in `nodes`. Every `next`/`choices[].target` resolves. Every `kind` is in the allowed set. `text` is a string ≤ 255 bytes (warn, do not reject). `anim.token` is uppercase `[A-Z_]+`. No functions or userdata. The cap is about 2,000 lines per story. The **same validator** guards bundled data at load (dev-time errors), editor saves and **incoming shared stories** (security boundary).

### Pattern 5: Versioned SavedVariables with ordered migrations

```lua
-- Core/DB.lua
local _, ns = ...
local SCHEMA = 2
local defaults = {
  schema = SCHEMA,
  settings = { languageID = nil, confirmSend = false, fontSize = 14, locked = false },
  userStories = {},          -- [id] = story (same shape as bundled)
  sessions = {},             -- [storyId] = { rev, nodeId, lineIdx, pendingTail, updated }
  ui = { teleprompter = { point = nil, w = 420, h = 320 } },
}
local migrations = {
  [1] = function(db) -- v1 -> v2: example: progress -> sessions
    db.sessions = db.progress or {}; db.progress = nil
  end,
}
function ns.DB:Init()
  LMTYAS_DB = LMTYAS_DB or {}
  local db = LMTYAS_DB
  local v = db.schema or 1
  if v > SCHEMA then ns.DB.readOnly = true; return end   -- downgraded addon: don't clobber
  while v < SCHEMA do migrations[v](db); v = v + 1 end
  db.schema = SCHEMA
  ns.TableUtil_MergeDefaults(db, defaults)                  -- fill missing keys only
  LMTYAS_CharDB = LMTYAS_CharDB or { activeStoryId = nil }
  self.db, self.char = db, LMTYAS_CharDB
end
```

- **Account-wide** (`LMTYAS_DB`): user stories, settings, per-story session cursors. The same story can be resumed on any character.
- **Per-character** (`LMTYAS_CharDB`): which story was open, so `/reload` reopens it.
- Cursor validity: if `session.rev ~= story.rev`, clamp `lineIdx` and warn ("story was updated; resumed near line N").
- Never store frames, functions or secret values in SavedVariables (secrets serialize to nil per 12.0 notes).
- Saving happens only on logout/reload. A crash loses unsaved edits. Accept this; the editor should not depend on more frequent saves.

### Pattern 6: XML templates + Lua mixins for the window; pure Lua for dynamic rows

Use XML for the static window skeleton (anchors, `ButtonFrameTemplate` chrome, `mixin="LMTYAS_TeleprompterMixin"`, `OnLoad`/`OnShow`) because it is declarative and matches Blizzard's own code. Use `ScrollBox` + `CreateScrollBoxListLinearView` + `CreateDataProvider` for the line list and the library list: rows are recycled, which handles stories of more than 1,000 lines. Use the `ElementInitializer` to highlight the current line, and `ScrollToElementDataIndex(idx, ScrollBoxConstants.AlignCenter)` to keep it centered. Make the window movable (`SetMovable`, `RegisterForDrag`, `StartMoving`), resizable (`SetResizable`, `SetResizeBounds`, plus a `PanelResizeButtonTemplate` grip if present, or a custom button) and clamped (`SetClampedToScreen`). Persist the anchor to `db.ui`. Add the window name to `UISpecialFrames` only if Esc-to-close is wanted. It is probably **not** wanted: an accidental Esc mid-story is annoying, so make it a setting.

Use `MenuUtil.CreateContextMenu` for context menus. Forever 1.60.1 added `MenuUtil.CreateSearchEntry`, which is useful for library search. Avoid the deprecated UIDropDownMenu.

---

## Data Flow

### Primary flow: "Send next line"

```
[Key press / button click]  (hardware event begins)
    ↓
LMTYAS_SendNext() / OnClick
    ↓
Player:Next()
    ├─ if cursor.pendingTail → text = pendingTail
    ├─ else line = Library:Get(storyId).nodes[nodeId].lines[lineIdx]
    │        text = cursor.editedText or line.text   (live edit override)
    ↓
Sender:SendLine(line, text)  ── Restrictions:CanSendChat() ──✗──▶ return false, reason
    ↓ ✓ (synchronously, still inside hardware event)
C_ChatInfo.SendChatMessage / PerformEmote
    ↓ returns (ok, sent, remainder)
Player updates cursor: remainder → pendingTail, else advance lineIdx
    (end of node: if choices → state = AWAIT_CHOICE; if next → nodeId = next, lineIdx = 1)
    ↓
DB.sessions[storyId] = cursor  (in-memory, flushed by client on logout/reload)
    ↓
Events:Fire("CURSOR_CHANGED", cursor)  ──▶ Teleprompter UI re-renders highlight / next preview
                                       ──▶ (later) Comms could broadcast "now at line N" to co-tellers
```

### Secondary flows

1. **Load story:** Library UI → `Player:Load(id)` → Library returns the story table (bundled from memory, user from DB). Player restores `DB.sessions[id]` if `rev` matches → Events `STORY_LOADED` → Teleprompter builds its DataProvider from `nodes[nodeId].lines`.
2. **Edit before send (v1):** Teleprompter current-line EditBox → `Player:SetPendingEdit(text)`. This is a transient override and does **not** mutate the story. Optional "save edit to story" applies only to user stories; for bundled stories it offers "duplicate to my stories".
3. **Author/Import (later):** EditBox text → `Import.Parse` (pure) → `Story.Validate` → preview → `Library:SaveUser(story)` → `DB.userStories[id]` → Events `LIBRARY_CHANGED` → Library UI refresh.
4. **Share (later), sender:** `Story` → strip local-only fields → `C_EncodingUtil.SerializeCBOR` → compress → encode to an addon-message-safe alphabet (no NUL) → chunk into payloads of about 240 bytes with header `id|seq|total` → throttled queue (≤ 1 msg/s per prefix sustained, burst ≤ 10) → `C_ChatInfo.SendAddonMessageLogged("LMTYAS", chunk, "WHISPER"/"PARTY"/"RAID", target)`.
5. **Share (later), receiver:** `CHAT_MSG_ADDON` (prefix registered at login) → reassembly buffer keyed by `sender+transferId` with a timeout of about 60 s and a size cap → decode → `DeserializeCBOR` in `pcall` → `Story.Validate` → **user confirmation popup** ("X wants to share 'Title' (N lines)") → `Library:SaveUser` with `id` rewritten to `u:` + `origin = sender`.
6. **Zone suggestions (later):** `PLAYER_ENTERING_WORLD` / `ZONE_CHANGED_NEW_AREA` → `C_Map.GetBestMapForUnit("player")` → walk `parentMapID` chain → `Library:FindByZone(set)` → Events `ZONE_SUGGESTIONS` → subtle badge on the compartment tooltip or Library tab. **Never** auto-open the window.

### State Management

```
DB (SavedVariables, source of truth for user data + cursors)
   ↑ write              ↓ read at init
Library (merged view)   Player (single active cursor, in-memory authoritative during play)
   ↓ events                ↓ events
UI modules subscribe via ns.Events; UI never writes DB directly except through Settings (RegisterAddOnSetting binds to db.settings)
```

---

## Scaling Considerations

The relevant scale here is content volume and comms load, not users.

| Scale | Architecture Adjustments |
|-------|--------------------------|
| 5–20 bundled stories, short | Everything in memory. Fine. |
| 100+ bundled stories / large lore library | Split bundled content into a **LoadOnDemand** companion addon (`lmtyas_Library`, `## LoadOnDemand: 1`, `## Dependencies: lmtyas`) loaded via `C_AddOns.LoadAddOn` when the library is opened. This keeps login memory small. |
| Users with hundreds of user stories | SavedVariables load time grows with size. Keep stories compact (short keys are not needed; just avoid duplicated data such as the full bundled copy). Offer export/delete. |
| Sharing long stories in a raid | Throttle-bound. A 20 KB story ≈ 85 chunks ≈ 85 s at 1 msg/s. Compress first. Show progress. Allow one transfer at a time. Prefer WHISPER/PARTY over RAID. |

### Scaling Priorities

1. **First bottleneck:** addon message throughput when sharing. Mitigate with compression, a progress UI and on-demand requests (listeners request rather than broadcasting).
2. **Second bottleneck:** ScrollBox row cost with very long stories. This is already solved by element recycling. Do not build the list with one FontString per line.

---

## Anti-Patterns

### Anti-Pattern 1: Auto-advancing / timer-driven playback
**What people do:** `C_Timer.NewTicker(3, SendNextLine)` for "autoplay", or queueing chunks of a long line onto a timer.
**Why it's wrong:** SAY/YELL/EMOTE outdoors require a hardware event in Forever. The sends fail, and it is also the automation Blizzard is guarding against. (It is out of scope in PROJECT.md.)
**Do this instead:** Every send happens synchronously in OnClick or a binding. Long lines become `pendingTail`, sent on the next press.

### Anti-Pattern 2: Copying bundled stories into SavedVariables
**What people do:** On first run, write all bundled stories into `LMTYAS_DB.stories` to get "one list".
**Why it's wrong:** Addon updates can then never fix typos or add lines. SavedVariables bloat. Migrations get harder.
**Do this instead:** Bundled stories stay read-only in Lua files. The Library merges them at runtime. "Duplicate to edit" creates a `u:` copy with `forkedFrom = "b:..."`.

### Anti-Pattern 3: Secure templates / macros for chat
**What people do:** `SecureActionButtonTemplate` with `macrotext="/say ..."` updated per line.
**Why it's wrong:** Attributes cannot change in combat lockdown. Macro chat is restricted in encounters (12.0.1). It also adds complexity for no gain.
**Do this instead:** Use a plain Button that calls the API directly.

### Anti-Pattern 4: Trusting received data
**What people do:** Use `loadstring` on received text, or insert deserialized tables directly.
**Why it's wrong:** Remote code execution, malformed tables crashing the UI, and spam.
**Do this instead:** CBOR decode in `pcall` → `Story.Validate` (types, sizes, graph integrity) → explicit user accept. Never `loadstring` anything, including imports and export strings.

### Anti-Pattern 5: UI owning state
**What people do:** Keep the current line index in the frame (`self.index`) and have the binding read it.
**Why it's wrong:** Hidden window → keybind breaks. Multiple views (mini-prompter, main window) desync.
**Do this instead:** The Player owns the cursor. UIs are pure views that subscribe to `CURSOR_CHANGED`.

### Anti-Pattern 6: Hard-coding retail uiMapIDs
**Why it's wrong:** Forever's world is the original 1–60 Azeroth. Map IDs may follow the Classic numbering, not retail's.
**Do this instead:** Collect IDs in game during content authoring, and store `zones` as data, not code.

---

## Integration Points

### External (WoW client) APIs

| API | Integration | Notes |
|-----|-------------|-------|
| `C_ChatInfo.SendChatMessage` | Sender, synchronous in a hardware event | SAY/YELL/EMOTE need a hardware event outdoors (Forever). It can be blocked in chat lockdown (instances/encounters). Byte limit 255. |
| `C_ChatInfo.PerformEmote` (fallback `DoEmote`) | Sender, for `anim` lines | Server throttle ~0.25 s. Pass `"none"` as the target. Hardware-event status untested. |
| `GetDefaultLanguage` / `GetLanguageByIndex` | Settings: default language | Pass `languageID` so that Common/Orcish works for in-character speech. |
| Bindings.xml + `BINDING_*` globals | Input | Auto-loaded. Header `LMTYAS`. |
| Settings API | Options | `RegisterVerticalLayoutCategory` + `RegisterAddOnSetting` bound to `LMTYAS_DB.settings`. Open with `Settings.OpenToCategory(category:GetID())` (GetID usage: MEDIUM). Create the settings after ADDON_LOADED, because the SavedVariables table must exist. |
| AddonCompartment (TOC directives) | Entry point | Global functions named in the TOC. No minimap lib needed. LibDBIcon is optional later if users ask for it. |
| `C_ChatInfo.RegisterAddonMessagePrefix` / `SendAddonMessageLogged` / `CHAT_MSG_ADDON` | Comms (later) | Handle `Enum.SendAddonMessageResult` (throttle, lockdown, not in group). Trial accounts cannot send. |
| `C_EncodingUtil` (CBOR, compression, base64) | Comms + export strings (later) | Native, so no LibSerialize/LibDeflate. Verify that CompressString/EncodeBase64 exist in Forever. |
| `C_Map.GetBestMapForUnit`, `C_Map.GetMapInfo` | Zone (later) | Can return nil (loading screens, some instances). Walk parents. |
| Total RP 3 / MSP (later) | Optional: read the teller's RP name for the story header; maybe expose `LMTYAS_API` | Research separately. TRP3 has its own chat-speech formatting hooks. Do not hook the chat frame. |

### Internal Boundaries

| Boundary | Communication | Notes |
|----------|---------------|-------|
| Input → Player | Direct method call (`ns.Player:Next()`) | Must stay synchronous. No events in this path. |
| Player → Sender | Direct call, returns result tuple | Sender is stateless apart from throttle bookkeeping. |
| Player → UI | `ns.Events` callbacks (`CURSOR_CHANGED`, `STORY_LOADED`, `SEND_FAILED`, `AWAIT_CHOICE`) | UI may be hidden; Player does not care. |
| UI → Player | Direct method calls (`Load`, `JumpTo`, `Choose`, `SetPendingEdit`) | |
| Library ↔ DB | Direct (Library reads/writes `ns.DB.db.userStories`) | Only Library touches `userStories`. |
| Comms → Library | Through `Story.Validate` + user confirmation only | Security boundary. |
| Zone → UI | Event `ZONE_SUGGESTIONS` | Suggest; never act. |

---

## Suggested Build Order (dependencies → phases)

```
Core (ns, events, DB, TextUtil) ─┬─▶ Story model + Validate ─▶ Library (+bundled loader) ─┐
                                 └─▶ Sender (+Restrictions) ──────────────────────────────┤
                                                                                         ▼
                                                     Player (cursor state machine) ─▶ Bindings/slash
                                                                                         ▼
                                                     Teleprompter UI ─▶ Library UI ─▶ Settings/Compartment
                                                                                         ▼
                                    (M2) Editor ─▶ Import parser/UI ─▶ (M3) Branching UI (model already supports)
                                                                                         ▼
                                    (M4) Comms/sharing (needs Validate + Library save)   (M4) Zone suggestions (needs zones data)
```

1. **Phase 1, Spike + skeleton (de-risk first):** TOC, Core, Bindings.xml, and a test button that sends hard-coded SAY, EMOTE and PerformEmote from both a click and a keybind. Answer the five in-game verification questions in §0. **Everything else depends on these answers.**
2. **Phase 2, Data core:** TextUtil (UTF-8 split, with busted tests), Story schema + Validate (node-graph shape), Library with 2–3 bundled stories, DB with schema/migration scaffold and sessions.
3. **Phase 3, Playback:** Player state machine (next/prev/jump/pendingTail/pendingEdit, cursor persistence, rev check), Sender, Restrictions, and error surfacing.
4. **Phase 4, Teleprompter UI:** window (movable/resizable/persisted), ScrollBox line list with current-line highlight, editable current line, send/prev/skip, Library browser, Settings, compartment. **v1 ships here.**
5. **Later milestone, Authoring:** Editor (user stories CRUD, line kinds, reorder), then Import (pure parser first, then preview UI), then export/import strings (CBOR + encoding). Export strings give a sharing path that does not need comms.
6. **Later, Branching:** choice UI in the teleprompter (`AWAIT_CHOICE` state) and a node editor. The model and validator are already in place from Phase 2.
7. **Later, Sharing:** comms queue, chunking, reassembly, validation, consent UI. It depends on the Editor/Library save path and benefits from export strings already existing.
8. **Later, Zone suggestions:** needs zone metadata collected in game on Forever and a populated bundled library. It is low risk and can be slotted anywhere after the Library.

**Ordering rationale:** The hardware-event and emote behaviour in Forever is the single biggest unknown and dictates the Player/Sender contract, so it comes first. The node-graph data model is decided before any stories are written, so that branching never forces a content or SavedVariables migration. UI comes after the controller, so the keybind works without the window (a core-value requirement: "one press to send"). Comms is last because it carries the most policy risk (trial accounts, lockdown, logged messages, untrusted input) and the least core value.

**Research flags:** Phase 1 (in-game API verification is mandatory). Sharing milestone (CTL vs. custom queue, `C_EncodingUtil` availability, 12.0 lockdown result codes in Forever). TRP3 integration (separate research). Phases 2–4 are standard patterns and unlikely to need more research.

---

## Sources

- Patch 1.60.1 (Forever) API changes: Mainline basis, EMOTE hardware event, trial addon messages, Midnight restrictions active (HIGH): https://warcraft.wiki.gg/wiki/Patch_1.60.1/API_changes
- C_ChatInfo.SendChatMessage, chat types and hardware-event table (HIGH): https://warcraft.wiki.gg/wiki/API_C_ChatInfo.SendChatMessage
- SendChatMessage (deprecated 11.2.0, 255 truncation): https://warcraft.wiki.gg/wiki/API_SendChatMessage
- DoEmote (deprecated 12.0.0, ~0.25 s throttle, `"none"` target): https://warcraft.wiki.gg/wiki/API_DoEmote
- C_ChatInfo.PerformEmote (Forever availability): https://warcraft.wiki.gg/wiki/API_C_ChatInfo.PerformEmote
- Secret Values: chat lockdown triggers, RestrictedForMacroChatMessages: https://warcraft.wiki.gg/wiki/Secret_Values
- Patch 12.0.0 API change notes: instance chat/addon message lockdown, C_RestrictedActions, SavedVariables and secrets: https://warcraft.wiki.gg/wiki/Patch_12.0.0/API_changes/notes
- TOC format: 16001, `_Forever`/`_Camelot` suffixes, AddonCompartment directives, `[TextLocale]`: https://warcraft.wiki.gg/wiki/TOC_format
- Bindings.xml: https://warcraft.wiki.gg/wiki/Bindings.xml
- ScrollBox / DataProvider: https://warcraft.wiki.gg/wiki/Making_scrollable_frames
- Settings API: https://warcraft.wiki.gg/wiki/Settings_API
- C_ChatInfo.SendAddonMessage: limits, throttle, result enum, Logged variant: https://warcraft.wiki.gg/wiki/API_C_ChatInfo.SendAddonMessage
- C_EncodingUtil.SerializeCBOR: https://warcraft.wiki.gg/wiki/API_C_EncodingUtil.SerializeCBOR
- C_Map.GetBestMapForUnit: https://warcraft.wiki.gg/wiki/API_C_Map.GetBestMapForUnit
- UTF-8 byte limit discussion: https://warcraft.wiki.gg/wiki/Talk:Valid_chat_message_characters
- Emote Splitter (prior art for RP message splitting): https://www.curseforge.com/wow/addons/emote-splitter
- ChatThrottleLib (logged-message support added in Ace3 trunk): https://www.wowace.com/projects/chatthrottlelib/issues/4

---
*Architecture research for: WoW: Forever roleplay storytelling addon (lmtyas)*
*Researched: 2026-11-19*
