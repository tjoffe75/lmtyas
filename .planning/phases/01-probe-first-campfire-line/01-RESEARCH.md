# Phase 1: Probe & First Campfire Line - Research

**Researched:** 2026-11-19
**Domain:** WoW: Forever (Interface 16001, 12.1.5-based client) addon scaffold, in-game API probe harness, one-press-one-line chat send
**Confidence:** MEDIUM-HIGH. API signatures and TOC/Bindings/compartment mechanics are HIGH (read from the Forever `wow-ui-source` branch and warcraft.wiki.gg). Hardware-event behaviour of `PerformEmote`, multi-send per press and cold-start SavedVariables is deliberately **unknown** until the probe runs.

No `01-CONTEXT.md` exists for this phase, so there are no locked user decisions. Project-level locked choices come from `CLAUDE.md`, `STATE.md` and `PROJECT.md` (see Project Constraints).

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| FND-01 | Loads on Forever from plain `lmtyas.toc` without "out of date" | TOC section: `## Interface: 16001`, single un-suffixed TOC, folder name == TOC base name. Wiki TOC page has a TODO about Forever's incompatible-range rule, so verify in-game. |
| FND-02 | `/lmtyas` and AddOn Compartment open/close the window | Compartment TOC directives and the exact callback signature read from Forever `Blizzard_Minimap/Mainline/AddonCompartment.lua`; slash command pattern below. |
| FND-03 | Probe results recorded and drive send design | Probe harness spec, probe question list, report template and decision matrix below. |
| VOICE-01 | Spoken lines as `/say`, gestures as `/e` | `C_ChatInfo.SendChatMessage(msg,"SAY"/"EMOTE")`; EMOTE text is prefixed by the server with the character name (author text without name). |
| PLAY-01 | One click or keybind = at most one chat message, window hidden or shown | `Bindings.xml` Lua-body binding + plain Button `OnClick` calling the same `ns.Player:Next()`; Player owns state, not the frame. |
| PLAY-02 | Each line sent as its declared kind (say / emote / built-in animation, never targeting) | Sender adapter; `C_ChatInfo.PerformEmote(token, "none")`; token whitelist taken from Forever `EmoteList`. |
| PLAY-08 | Nothing sent automatically | Architectural rule + offline static check (no `C_Timer`/`OnUpdate`/`NewTicker` in send path) + test stub where `C_Timer` throws. |
</phase_requirements>

## Summary

Phase 1 is a walking skeleton with one purpose: prove, on the real Forever client outdoors, which input paths and chat/emote calls the client lets through, and then build the one-press-one-line sender on exactly what was proven. The stack is already decided (plain Lua 5.1, no libraries, `C_ChatInfo`, plain Button/Binding). Research here is about (a) exact API facts verified against the Forever source branch, (b) which questions the probe must answer and how to build a probe that produces machine-readable evidence, (c) how to verify Lua offline on this Windows machine, and (d) how to sequence the plans so the human in-game step is a single, well-defined checkpoint.

Verified facts that change earlier project research: `SendChatMessage` has **no return value** (so there is no synchronous success signal; the probe must watch events); the deprecated globals `SendChatMessage`/`DoEmote` still exist on Forever but only behind `GetCVarBool("loadDeprecationFallbacks")`, so call `C_ChatInfo.*` directly with no global fallback; Blizzard's own `Bindings*.xml` use `category="BINDING_HEADER_X"` (a global-string name), not `category="ADDONS"` as ARCHITECTURE.md sketched, so use `header=` only as the wiki documents; and Questie's field notes show a **cold-start SavedVariables restore failure on Forever build 69913** that reload-only tests do not reveal. The live Forever branch is now `1.60.1.70959`, so the probe must re-test it on the build the human actually runs.

The offline toolchain works on this machine without admin rights: official `luacheck.exe` v1.2.0 (verified running) and Python 3.11 + `lupa` (Lua 5.1 runtime, verified: `_VERSION == "Lua 5.1"`, byte-length of "å" is 2) for a tiny WoW-API-stub test runner. No `lua` binary is installed.

**Primary recommendation:** Three plans in strict order: (1) scaffold + tooling + window/slash/compartment, (2) probe harness + report template, then a **blocking human in-game checkpoint** that fills `01-PROBE-REPORT.md` from the SavedVariables probe log, (3) story model + Sender/Player + keybind/button built from the report's decision matrix, with a final human outdoor campfire checkpoint.

## Architectural Responsibility Map

Single-tier addon (all client Lua). "Tiers" below are the addon's internal layers.

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Hardware-event input capture | Input layer (Button `OnClick`, `Bindings.xml` body, slash handler) | — | Only these carry the hardware event; they must call the send path synchronously. |
| One-press-one-line decision | Player (state machine) | — | Player owns the cursor so the keybind works with the window hidden (Anti-Pattern 5 in ARCHITECTURE.md). |
| Line kind to API call | Sender (pure adapter) | — | Isolates `C_ChatInfo` calls so the send design can change after the probe without touching UI. |
| Story shape and validation | Story model (pure Lua) | — | Node graph + `schema`; testable offline; later reused for import/share. |
| Persistence (`schema`, probe log) | DB module on `ADDON_LOADED` | — | SavedVariables nil until `ADDON_LOADED` for this addon. |
| Window, status text | UI (hand-built frame) | Events hub | View only; subscribes to cursor changes. |
| Entry points | `Entry.lua` globals (compartment fns, `LMTYAS_SendNext`, binding names) | Slash handler | Compartment and Bindings need **global** functions. |
| Probe evidence collection | Probe module (dev-only) | DB | Logs return values, errors and chat events to SavedVariables. |

## Standard Stack

### Core (all native, no packages)
| Technology | Version | Purpose | Why Standard |
|-----------|---------|---------|--------------|
| Lua | 5.1 (WoW dialect) | All addon code | Only language the client runs. [CITED: CLAUDE.md] |
| `C_ChatInfo.SendChatMessage(message [, chatType [, languageID [, target]]])` | Forever 1.60.1 | SAY / EMOTE sends. **No return value.** | Verified in Forever `ChatInfoDocumentation.lua`: `HasRestrictions = true`, `RestrictedForMacroChatMessages = true`. [VERIFIED: Gethe/wow-ui-source forever branch] |
| `C_ChatInfo.PerformEmote(emoteName [, targetName [, suppressMoveError]])` -> `success` | Forever 1.60.1 | Built-in emote animation | Verified signature, `HasRestrictions = true`. Hardware-event status not documented. [VERIFIED: forever branch] |
| `C_ChatInfo.InChatMessagingLockdown()` -> bool | Forever 1.60.1 | "Can I send?" pre-check | Documented: true if chat API security restrictions are in effect. [VERIFIED: forever branch] |
| `C_ChatInfo.AreOutgoingAddonChatMessagesRestricted()` -> bool | Forever 1.60.1 | Realm-level addon-chat restriction | Documented per-realm switch. [VERIFIED: forever branch] |
| `C_SocialRestrictions.CanSendChat/IsChatDisabled/IsSilenced/IsMuted` | Forever 1.60.1 | Account-level failure reasons | Function names verified in `SocialRestrictionsDocumentation.lua` (return shapes: read in-game with `/api`). [VERIFIED: forever branch] |
| `C_RestrictedActions.IsAddOnRestrictionActive(type)` / `GetAddOnRestrictionState` / event `ADDON_RESTRICTION_STATE_CHANGED` | Forever 1.60.1 | Lockdown detection | Exists on Forever (answers ARCHITECTURE open item 5). [VERIFIED: forever branch] |
| `Bindings.xml` | — | Keybind that runs Lua | Auto-loaded, not listed in TOC. [CITED: warcraft.wiki.gg/wiki/Creating_key_bindings] |
| TOC AddonCompartment directives | — | Compartment entry without a library | [VERIFIED: forever `Blizzard_Minimap/Mainline/AddonCompartment.lua`] |

### Supporting (dev tooling only, never shipped)
| Tool | Version | Purpose | When to Use |
|------|---------|---------|-------------|
| luacheck (official standalone `luacheck.exe`) | 1.2.0 | Lint, global-leak check | Every plan. Verified running here (`Luacheck: 1.2.0`). Download from `github.com/lunarmodules/luacheck/releases` into an ignored `tools/bin/`. [VERIFIED: gh release list + executed] |
| Python 3.11 + `lupa` | lupa 2.8 | Offline Lua 5.1 runtime for a stub-based test runner | Pure-Lua modules (Story, TextUtil, Sender, Player). `from lupa.lua51 import LuaRuntime`. [VERIFIED: executed, `_VERSION` = "Lua 5.1"] |
| Gethe/wow-ui-source `forever` branch | 1.60.1.70959 | Authoritative API/template reference | Shallow-clone outside the repo; grep. [VERIFIED: `version.txt`] |
| Directory junction | — | Dev deploy | `mklink /J "<WoW>\_forever_\Interface\AddOns\lmtyas" "E:\Egna_appar\lmtyas"`. Folder name must equal TOC base name. [CITED: CLAUDE.md] |
| BugGrabber + BugSack, `/console scriptErrors 1` | — | See Lua errors in-game | Install on the dev client before the probe. [CITED: CLAUDE.md] |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| lupa test runner | busted via luarocks | Needs a Lua + luarocks install the machine does not have; lupa is one `pip install` in a venv. |
| lupa test runner | Node `fengari` (Lua 5.3) | Wrong Lua version; byte/format semantics differ from 5.1. |
| Plain Button + Binding body | `SecureActionButtonTemplate` `type="macro"` with `PreClick` setting `macrotext` | Only a **fallback** if the probe shows plain handlers are rejected. Adds attribute/combat rules and hits `RestrictedForMacroChatMessages` in encounters. LOW confidence it would help. |

**Installation (dev tooling, local, not in repo):**
```bash
# Python venv outside the repo or in an ignored .venv/
python -m venv .venv
.venv/Scripts/python -m pip install lupa
# luacheck: download official release asset
gh release download v1.2.0 -R lunarmodules/luacheck -p luacheck.exe -D tools/bin
```

## Package Legitimacy Audit

| Package | Registry | Age | Downloads | Source Repo | slopcheck | Disposition |
|---------|----------|-----|-----------|-------------|-----------|-------------|
| lupa | PyPI | long-lived (scoder, Cython author) | widely used | github.com/scoder/lupa | [OK] (`slopcheck scan lupa --pkg pypi`) | Approved. Dev-only, local venv. |
| luacheck.exe | GitHub release asset, not a registry package | official lunarmodules release v1.2.0 with `.asc` signature | — | github.com/lunarmodules/luacheck | n/a (not a registry package) | Approved. Verify against `luacheck.exe.asc` if desired. |

**Packages removed due to slopcheck [SLOP] verdict:** none
**Packages flagged as suspicious [SUS]:** none
No package is embedded in or shipped with the addon (no-libraries constraint holds).

## Architecture Patterns

### System Architecture Diagram

```
 HARDWARE EVENT SOURCES (the only things allowed to start a send)
 ┌──────────────┐ ┌───────────────────┐ ┌──────────────────┐ ┌─────────────────┐
 │ Bindings.xml │ │ Button OnClick    │ │ typed /lmtyas ...│ │ Compartment menu│
 │ <Binding>    │ │ (window shown)    │ │ + Enter          │ │ click           │
 └──────┬───────┘ └─────────┬─────────┘ └────────┬─────────┘ └────────┬────────┘
        │ LMTYAS_SendNext() │                    │ (probe only;       │ toggles window ONLY,
        └─────────┬─────────┘                    │  not a send path)  │ never sends
                  ▼                              ▼
          ns.Player:Next()   ◄── probe harness calls Sender directly per test case
                  │  synchronous, same call stack, no timers
                  ▼
          line = story.nodes[cursor.node].lines[cursor.idx]
                  │
      ┌───────────┼───────────────┬──────────────┐
      ▼           ▼               ▼              ▼
   kind=say   kind=emote     kind=anim       kind=note
      │           │               │         (shown, no send,
      ▼           ▼               ▼          auto-advance)
 C_ChatInfo.   C_ChatInfo.   C_ChatInfo.PerformEmote(token,"none")
 SendChatMessage(text,"SAY") SendChatMessage(text,"EMOTE")
      └───────────┴───────┬───────┘
                          ▼
        result {ok | blocked(reason) | error(msg)}   (pcall around the API call)
                          ▼
   advance cursor ONLY on ok  ->  Events: CURSOR_CHANGED / SEND_FAILED  ->  UI text
                          │
        passive observers (never send): CHAT_MSG_SAY / CHAT_MSG_EMOTE /
        CHAT_MSG_TEXT_EMOTE echo, ADDON_ACTION_FORBIDDEN/BLOCKED, UI_ERROR_MESSAGE,
        CHAT_MSG_SYSTEM  ->  probe log in LMTYAS_DB.probe
```

### Recommended Project Structure (Phase 1 subset of ARCHITECTURE.md)
```
lmtyas/                       # repo root
├── .luacheckrc               # std = "lua51", declared globals
├── .gitignore                # .venv/, tools/bin/, *.zip
├── .pkgmeta                  # package-as: lmtyas; ignore tests/, tools/, .planning/, types/
├── tools/
│   ├── luatest.py            # lupa runner: stubs WoW API, runs tests/*_spec.lua
│   ├── check_no_timers.py    # PLAY-08 static check (or a grep line in a script)
│   └── bin/                  # luacheck.exe (ignored)
├── tests/
│   ├── wowstub.lua           # CreateFrame/C_ChatInfo/C_Timer stubs
│   ├── story_spec.lua
│   └── sender_player_spec.lua
└── lmtyas/                   # shipped addon folder
    ├── lmtyas.toc
    ├── Bindings.xml
    ├── Core.lua              # ns, event frame, ADDON_LOADED -> DB init, slash
    ├── DB.lua                # LMTYAS_DB defaults + schema=1
    ├── Story.lua             # schema, Validate, line kinds
    ├── Stories/placeholder.lua
    ├── Sender.lua            # kind -> API; returns result table
    ├── Player.lua            # cursor, Next()
    ├── UI.lua                # window + Send button + status text
    ├── Entry.lua             # compartment fns, LMTYAS_SendNext, BINDING_* strings
    └── Dev/Probe.lua         # probe harness (dev-only; remove or gate before Phase 5)
```
The CLAUDE.md "junction target" is the **repo root**, but the shipped addon folder must be named `lmtyas` and contain `lmtyas.toc`. ARCHITECTURE.md uses an inner `lmtyas/` folder while CLAUDE.md's junction command points `lmtyas` at the repo root. Decide one layout in plan 1. Recommendation: **flat layout** (TOC and Lua at repo root, `.pkgmeta` ignores everything non-addon), which makes the documented junction work unchanged and the packager `package-as: lmtyas` correct. The subfolder layout would require junctioning `E:\Egna_appar\lmtyas\lmtyas`. Either is valid; flat avoids a second path to get wrong. [ASSUMED: planner/user to confirm]

### Pattern 1: Synchronous send inside the input handler
**What:** Every `C_ChatInfo.SendChatMessage` / `PerformEmote` runs in the same call stack as the Button `OnClick` or Binding body. Nothing deferred.
**When:** Always. The `C_Timer` path is exercised **only** as a negative probe case, and that probe code must never be reachable from `Player`/`Sender`.
```lua
-- Source: pattern from ARCHITECTURE.md, API shape from Forever ChatInfoDocumentation.lua
local _, ns = ...
local C = C_ChatInfo

function ns.Sender.Send(line)
  if line.kind == "note" then return { ok = true, sent = false } end
  if C.InChatMessagingLockdown() then return { ok = false, reason = "lockdown" } end
  if line.kind == "anim" then
    local okcall, res = pcall(C.PerformEmote, line.token, "none")
    if not okcall then return { ok = false, reason = "error", detail = res } end
    return { ok = res == true, sent = res == true, reason = res and nil or "emote_rejected" }
  end
  local chatType = (line.kind == "emote") and "EMOTE" or "SAY"
  local okcall, err = pcall(C.SendChatMessage, line.text, chatType)  -- returns nothing
  if not okcall then return { ok = false, reason = "error", detail = err } end
  return { ok = true, sent = true }   -- "attempted"; real delivery signal comes from the probe result
end
```
Note: because `SendChatMessage` returns nothing, `ok = true` means "call did not throw". Whether the client silently dropped it is exactly what the probe determines (see Q6). If the probe finds no usable signal, the design is "advance on attempted, show last-sent line, offer Resend" rather than pretending to know.

### Pattern 2: Binding body and button share one global entry
```xml
<!-- Bindings.xml (addon root, NOT in the TOC). Source: warcraft.wiki.gg/wiki/Creating_key_bindings -->
<Bindings>
  <Binding name="LMTYAS_SEND_NEXT" header="LMTYAS">
    LMTYAS_SendNext()
  </Binding>
  <Binding name="LMTYAS_TOGGLE">
    LMTYAS_Toggle()
  </Binding>
</Bindings>
```
```lua
-- Entry.lua
local _, ns = ...
BINDING_HEADER_LMTYAS = "Let Me Tell You A Story"
BINDING_NAME_LMTYAS_SEND_NEXT = "Send next line"
BINDING_NAME_LMTYAS_TOGGLE = "Show / hide window"
function LMTYAS_SendNext() ns.Player:Next() end
function LMTYAS_Toggle() ns.UI:Toggle() end
function LMTYAS_OnAddonCompartmentClick(addonName, buttonName) ns.UI:Toggle() end
function LMTYAS_OnAddonCompartmentEnter(addonName, menuButtonFrame) end  -- optional tooltip
function LMTYAS_OnAddonCompartmentLeave(addonName, menuButtonFrame) end
```
- Binding `name` that is not a built-in command runs the tag body as Lua; `keystate` is available; do not set `runOnUp` (a send on key-up would fire twice if both edges ran). Omit `default=` (avoid colliding with player binds). `category=` is **not** used (Blizzard's own files set it to a `BINDING_HEADER_*` string; the wiki documents `header`). [CITED: wiki + VERIFIED: Forever `Bindings_Camelot.xml`]
- Forever ships `Bindings_Camelot.xml`, so the client supports game-suffixed binding files; plain `Bindings.xml` is the documented, un-suffixed choice and matches the single-TOC decision. Verify the binding appears in Key Bindings UI under "Let Me Tell You A Story" (cheap in-game check, include in probe step).
- Compartment callbacks receive `(addonName, buttonName)` for click and `(addonName, menuButtonFrame)` for enter/leave, and are called after `forceinsecure()`. They must be **globals**. [VERIFIED: forever `AddonCompartment.lua`]

### Pattern 3: Story as node graph, linear = one node (schema 1)
```lua
-- Stories/placeholder.lua  (ORIGINAL text; no wiki/Blizzard wording)
local _, ns = ...
ns.Library = ns.Library or {}
ns.Library["b:placeholder"] = {
  id = "b:placeholder", schema = 1, rev = 1,
  title = "The Placeholder Campfire",
  start = "main",
  nodes = {
    main = {
      lines = {
        { kind = "emote", text = "settles by the fire and warms their hands." },
        { kind = "say",   text = "Gather round, friends. The night is long and the fire is kind." },
        { kind = "anim",  token = "TALK" },
        { kind = "say",   text = "I once heard of a lantern that no wind could ever put out." },
        { kind = "note",  text = "Pause. Let them wonder." },
        { kind = "emote", text = "throws a branch on the fire." },
        { kind = "say",   text = "That is a tale for another night. Sleep well." },
        { kind = "anim",  token = "BOW" },
      },
      -- next = "otherNode"  (later); choices = {...} (later)
    },
  },
}
```
Validator (pure Lua): `start` exists; every kind in `{say, emote, anim, note}`; `say`/`emote` have string `text` without `|` or control chars; `anim.token` in the whitelist; text byte length <= 255 (warn only in Phase 1, hard split logic is PLAY-06 in Phase 2). `LMTYAS_DB.schema = 1` from the first write.

### Anti-Patterns to Avoid
- **Probe code reachable from the send path.** The timer/deferred test cases live in `Dev/Probe.lua` only and are never required by `Player`/`Sender`.
- **Frame owns the cursor.** The keybind must work with the window hidden; `Player` holds state.
- **Global `SendChatMessage` / `DoEmote` fallback.** Both exist on Forever only behind `loadDeprecationFallbacks`; `C_ChatInfo` exists unconditionally. [VERIFIED: forever `Deprecated_ChatInfo.lua`]
- **Reading SavedVariables at file scope.** Initialise in `ADDON_LOADED` where `arg1 == "lmtyas"`.
- **Advancing the cursor before the send call returns without error.**

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Window chrome | Custom textures | `CreateFrame("Frame", nil, UIParent, "BasicFrameTemplateWithInset")` (exists: `Blizzard_UIPanelTemplates/Mainline/UIPanelTemplates.xml:602`) and `UIPanelButtonTemplate` (exists: `SharedUIPanelTemplates.xml:315`) | Native look, free close button, matches client. [VERIFIED: forever branch] |
| Minimap entry | LibDBIcon / own minimap button | TOC `AddonCompartmentFunc` | No library, native. |
| Keybind UI | Own key-capture UI | `Bindings.xml` + `BINDING_*` globals | Blizzard's Key Bindings UI does it. |
| Emote tokens | Own token list from memory | Tokens from Forever `EmoteList` in `Blizzard_ChatFrameBase/Mainline/ChatEmoteConstants.lua` (WAVE, BOW, DANCE, APPLAUD, BEG, CHICKEN, CRY, EAT, FLEX, KISS, LAUGH, POINT, ROAR, RUDE, SALUTE, SHY, TALK, STAND, SIT, SLEEP, KNEEL, LEAN) | Verified to exist; all have animations. [VERIFIED: forever branch] |
| Lua runtime for tests | Compiling Lua / vendoring a `lua.exe` | `lupa` in a venv | No admin, version-correct (5.1). |
| Config validation of globals | Manual review | luacheck with `.luacheckrc` | Catches accidental globals (taint/collisions). |

**Key insight:** The only genuinely custom logic in Phase 1 is Player/Sender/Story/Probe. Everything visual and every registration mechanism is a native template or TOC directive.

## Runtime State Inventory

Not applicable (greenfield, no rename/refactor/migration).

## The Probe: what it must answer and how to build it

### Principles
1. **Human actions are the only trigger.** Every sending test case is a button click, a key press, or a typed slash command + Enter. Passive observers and logging may use timers (they never send).
2. **Evidence is machine-readable.** Each test writes a record to `LMTYAS_DB.probe.log` (written to `WTF\Account\<ACCOUNT>\SavedVariables\lmtyas.lua` on `/reload` or logout; the executor can read that file instead of the human transcribing). Also `print` a one-line result and offer `/lmtyas probe dump` into a copyable EditBox.
3. **Conditions are recorded, not assumed.** Each record logs: build (`select(4, GetBuildInfo())`, `GetBuildInfo()` build number), `IsInInstance()`, `InCombatLockdown()`, `C_ChatInfo.InChatMessagingLockdown()`, `UnitExists("target")`, `IsInGroup()`, `GetZoneText()`, `GetTime()`.
4. **Pacing:** server emote throttle ~0.25 s [CITED: wiki DoEmote]; space cases >= 2 s apart so throttle or spam filters do not contaminate results. Run in a quiet outdoor spot (spam reports exist, see PITFALLS 7). Do not use `/yell`.
5. **Probe is dev-only:** lives in `Dev/Probe.lua`; Phase 5 removes it from the packaged build or gates it behind a debug flag.

### Probe questions (each becomes a row in the report)

| # | Question | Test case(s) (outdoors, run with and without a target selected where relevant) | Observable evidence |
|---|----------|------------------------------------------------------------|---------------------|
| Q1 | Does SAY via **Button OnClick** work outdoors? | click -> `SendChatMessage("probe say","SAY")` | own `CHAT_MSG_SAY` echo within ~2 s; visible in chat |
| Q2 | Does **EMOTE** via Button OnClick work outdoors? | click -> `SendChatMessage("probe emote","EMOTE")` | `CHAT_MSG_EMOTE` echo |
| Q3 | Does **PerformEmote("TALK","none")** work from OnClick? Return value? Does it show targeted text with a target selected when called with `"none"` vs no 2nd arg? | click with target selected, once with `"none"`, once with `nil` | return value logged; `CHAT_MSG_TEXT_EMOTE` text shows "you ..." vs "you ... at <target>" |
| Q4 | Does a **deferred** send fail? (failure surface) | click -> `C_Timer.After(0, fn)` doing SAY; same for EMOTE and PerformEmote; also `C_Timer.After(0.5, ...)` | echo present or absent; any `ADDON_ACTION_FORBIDDEN/BLOCKED`, `UI_ERROR_MESSAGE`, `CHAT_MSG_SYSTEM` text; pcall error text |
| Q5 | Does `PerformEmote` need a hardware event? | call it from a `C_Timer.After(0.5)` callback (separate from Q4's send) | return value and text-emote echo |
| Q6 | **Sends per press:** can one hardware event carry >1 action? | one click doing (a) SAY+SAY, (b) SAY+EMOTE, (c) SAY+PerformEmote, (d) PerformEmote+SAY, (e) EMOTE+EMOTE | count of echoes (`CHAT_MSG_SAY` / `_EMOTE` / `_TEXT_EMOTE`) per click; which one(s) dropped |
| Q7 | Which **input paths** count as hardware events? | same SAY+EMOTE+PerformEmote trio via: Bindings.xml body (window **hidden**), Button OnClick, typed `/lmtyas probe <case>` + Enter, EditBox `OnEnterPressed`, compartment menu click (expected to be a plain toggle; probe only to learn) | echo present/absent per path |
| Q8 | **Failure signal:** is there any synchronous or event signal when a send is dropped? | any Q4 failing case | pcall result, return values, `ADDON_ACTION_FORBIDDEN/BLOCKED`, `UI_ERROR_MESSAGE`, `CHAT_MSG_SYSTEM`, red text; absence of own-message echo within 2 s as inferred signal |
| Q9 | **Cold-start SavedVariables** | counter + marker + timestamp written to `LMTYAS_DB.probe.cold`, read at `ADDON_LOADED` and again 2 s after `PLAYER_ENTERING_WORLD` (Questie reduced-reproducer pattern) | login, `/reload` (count increments), then **fully exit the client** and start it; compare first-read value against the file on disk |
| Q10 | Plain `.toc` accepted (no "out of date")? Key Bindings UI entry? Compartment entry present and icon? | observation at addon list / key bindings / minimap compartment | screenshot or human yes/no; `/dump select(4, GetBuildInfo())` = 16001 |
| Q11 (optional) | Indoors/inn vs outdoors difference | repeat Q1/Q2 inside a building or city | confirms what "outdoors" means for the HW rule |
| Q12 (optional) | Language arg and group | SAY with `languageID` default only; note result while grouped (wiki: language only works not in a group) | informational; Phase 1 passes no language |

Observers to register for the duration of each test (log with timestamps relative to the press): `CHAT_MSG_SAY`, `CHAT_MSG_EMOTE`, `CHAT_MSG_TEXT_EMOTE`, `CHAT_MSG_SYSTEM`, `UI_ERROR_MESSAGE`, `ADDON_ACTION_FORBIDDEN`, `ADDON_ACTION_BLOCKED`, `ADDON_RESTRICTION_STATE_CHANGED`. Identify "my own" echo by comparing the sender GUID (arg12 for chat events) to `UnitGUID("player")`; wrap compares in `pcall` and guard with `issecretvalue` if it exists (chat payloads can be secret during lockdown; outdoors they should not be, record whichever happens). [ASSUMED: exact arg positions, confirm with `/etrace` in-game]

### Harness shape
- `/lmtyas probe` opens a small panel (a second frame in `Dev/Probe.lua`): one `UIPanelButtonTemplate` button per case id (e.g. `Q1`, `Q2`, `Q3a`, `Q3b`, `Q4-say`, `Q4-emote`, `Q4-anim`, `Q5`, `Q6a`..`Q6e`), plus an EditBox for Q7, plus a "mark target: yes/no" label that mirrors `UnitExists("target")`.
- Keybind cases use dedicated bindings `LMTYAS_PROBE_A/B/C` in `Bindings.xml` (SAY / EMOTE / PerformEmote, window hidden) so Q7 can be run with the panel hidden.
- Each case function: `snapshot()` conditions, run the action inside `pcall`, record return values, arm observers for 3 s, then a timer (log-only) writes a summary `{case, conds, results, echoes, errors}` and prints one line.
- `/lmtyas probe dump` shows all records in a scrolling EditBox for copy/paste; `/lmtyas probe clear` resets.
- The harness must be commit-safe: no case runs at login, none runs without a click/keypress, and the panel states the "needs to be outdoors, quiet spot" instruction.

### Report and sequencing
`01-PROBE-REPORT.md` (in the phase dir) holds: build number and date, character/zone/conditions, one table row per Q with `result`, `evidence`, `confidence`, and a **Decision** section. Template decision matrix (planner copies into plan 3's inputs):

| If the probe finds | Then the send design is |
|---|---|
| Q1/Q2/Q7 pass for Button and Binding | Plain Button + Binding body -> `Player:Next()`. Default expectation. |
| Binding body fails but Button works | Binding uses `CLICK <NamedButton>:LeftButton` (`SetBindingClick`-style via `<Binding name="CLICK LMTYASSendButton:LeftButton">`) on a named global button; keybind still works with window hidden if the button exists while hidden (a hidden frame can still receive a CLICK binding). |
| Neither plain path works | Fall back to `SecureActionButtonTemplate` `type="macro"` with `PreClick` setting `macrotext` out of combat. LOW confidence; stop and escalate to the user before building. |
| Q6: one HW event carries only one action | One press = one action. `anim` and text stay separate prompter lines (matches PLAY-01/PLAY-02 as written). |
| Q6: PerformEmote does not consume the HW event and is not restricted | Still keep one action per press in v1 (conservative, matches "at most one chat message"); record the finding as a future option (`line.alsoAnim`). Do not build it in Phase 1 without a user decision. |
| Q5: PerformEmote needs a HW event | Already satisfied (it is only called from the press path); document. |
| Q8: no usable failure signal | Advance on "call did not throw", show the last sent line and a "Resend" control; never claim confirmed delivery. If echo detection proves reliable outdoors, optionally use the own-echo as the confirmation signal (Phase 2, PLAY-07). |
| Q9: cold-start restore fails | Treat SavedVariables as best-effort: Phase 1 stores only `schema`; Phase 2 resume logic (PLAY-05) must tolerate nil at startup; record in report, flag to user, consider `SavedVariablesPerCharacter` or file-scope fallbacks only after testing. |
| Q3: `"none"` does not suppress the target text | Use `nil`/omit or clear nothing; adopt whichever variant produced the untargeted text, and tell the user to untarget as a documented caveat. |

The plan must contain an explicit **`checkpoint:human-action`** (human runs the probe) followed by an executor task that reads the SavedVariables file and writes the report, then a **`checkpoint:human-verify`** on the decisions before plan 3 builds the Sender. The planner should not let plan 3 start without the report.

## Offline verification (no game needed)

| What | How | Covers |
|------|-----|--------|
| Lint + global leaks | `tools/bin/luacheck.exe .` with `.luacheckrc`: `std = "lua51"`, `max_line_length = false`, `globals = { "LMTYAS_DB", "LMTYAS_CharDB", "SLASH_LMTYAS1", "SlashCmdList", "BINDING_HEADER_LMTYAS", "BINDING_NAME_LMTYAS_SEND_NEXT", "BINDING_NAME_LMTYAS_TOGGLE", "LMTYAS_SendNext", "LMTYAS_Toggle", "LMTYAS_OnAddonCompartmentClick", "LMTYAS_OnAddonCompartmentEnter", "LMTYAS_OnAddonCompartmentLeave" }`, `read_globals = { "CreateFrame", "C_ChatInfo", "C_Timer", "UIParent", "GetTime", "UnitExists", "UnitGUID", "InCombatLockdown", "IsInInstance", "GetBuildInfo", "print", "date", "time", ... }` | syntax, typos, accidental globals |
| Stub-based unit tests | `tools/luatest.py` loads `tests/wowstub.lua`, then `loadfile("<addon>/X.lua")("lmtyas", ns)` for each module (WoW passes `(addonName, ns)` as `...`) and runs `tests/*_spec.lua` | Story.Validate, Sender, Player |
| One-press-one-message invariant | Stub `C_ChatInfo` records calls; test: for every line kind, `Player:Next()` yields exactly <= 1 recorded call to `SendChatMessage`+`PerformEmote`; `note` lines yield 0 | PLAY-01, PLAY-02 |
| PLAY-08 | Stub `C_Timer.After/NewTicker/NewTimer` and `OnUpdate` assignment throw; plus static grep that `Sender.lua`/`Player.lua`/`Core.lua`/`UI.lua` contain none of `C_Timer`, `NewTicker`, `NewTimer`, `OnUpdate`, `coroutine` (Probe.lua excluded and checked separately) | PLAY-08 |
| Blocked send does not advance | Stub `InChatMessagingLockdown` true or `pcall` throw; assert cursor unchanged and result carries reason | Pitfall "advance on failure" |
| Story validity | `Story.Validate` on the placeholder; negative fixtures: unknown kind, missing text, bad token, missing start node | VOICE-01/PLAY-02 data |
| Non-ASCII bytes | `#"å"` is 2 under lupa-5.1; assert validator reports byte length, not char length | groundwork for PLAY-06 |
| XML well-formedness | `python -c "import xml.dom.minidom,sys; xml.dom.minidom.parse('Bindings.xml')"` (invalid XML silently drops all bindings) | `Bindings.xml` |
| TOC sanity | small script: every file listed in the TOC exists; first non-comment `## Interface` is `16001`; `SavedVariables` names match `DB.lua` globals; `Bindings.xml` is NOT listed | FND-01 |

Offline tests cannot prove any client behaviour (hardware events, templates rendering, binding registration). Those remain human in-game checks, listed in Environment Availability and the checkpoints.

## Common Pitfalls

### Pitfall 1: Treating `ok = true` from `SendChatMessage` as delivery
**What goes wrong:** The API returns nothing; a hardware-event denial is silent, so the teller thinks a line went out when it did not.
**How to avoid:** Q8 decides the signal. Until then, log own-message echo during probe; UI shows "sent (unconfirmed)" at most.
**Warning signs:** Probe log with a call but no echo.

### Pitfall 2: Testing indoors or in a city and concluding "it works"
**What goes wrong:** The HW rule applies "outdoors, not in an instance/battleground"; instances are exempt for SAY/EMOTE but chat lockdown can apply there. A pass in a dungeon proves nothing.
**How to avoid:** Run the matrix at a real outdoor spot; record `IsInInstance()` per case.

### Pitfall 3: `PerformEmote` second argument
**What goes wrong:** Omitting the target uses the current target ("You wave at Bob"). Blizzard's own edit-box code passes the raw message string as target, so `""` may behave like omitted.
**How to avoid:** Always pass `"none"`; Q3 verifies it still produces untargeted text on Forever.

### Pitfall 4: Reload-only testing hides cold-start SavedVariables loss
**What goes wrong:** Questie measured nil restoration after a full client restart on build 69913 while `/reload` tests passed. The wiki lists a "SavedVariables not loading" fix at build 70009; live is now 70959, so the bug may or may not persist.
**How to avoid:** Q9 requires a **full client exit/restart**, comparing the first read with the file on disk. Phase 1 stores only `schema` so a loss costs nothing yet.

### Pitfall 5: `Bindings.xml` problems fail silently
**What goes wrong:** Malformed XML or listing it in the TOC drops bindings with no error; `<` in Lua body must be escaped or in CDATA.
**How to avoid:** XML parse check offline; bind appears under header "Let Me Tell You A Story" in Key Bindings UI (Q10); no `default=`.

### Pitfall 6: Compartment function not global or missing at load
**What goes wrong:** The compartment calls `_G[funcName]`; a local function or typo errors only on click.
**How to avoid:** Define all three as globals in `Entry.lua`; luacheck lists them in `globals`; click it in-game.

### Pitfall 7: Client caches renamed TOC filenames
**What goes wrong:** Questie saw the client keep an old `_Camelot.toc` name after a rename and report the addon missing.
**How to avoid:** Create `lmtyas.toc` once under its final name; if the name ever changes, restart the client, not only `/reload`. Adding/removing files also needs a client restart (`/reload` only reloads existing files). [CITED: CLAUDE.md, Questie notes]

### Pitfall 8: Spam reports during probing
**What goes wrong:** Repeated `/say` lines in a city may get the account reported or throttled.
**How to avoid:** Few, short, clearly labelled probe lines ("lmtyas probe 7"), quiet location, >= 2 s apart.

## Code Examples

### Slash command + toggle
```lua
-- Source: standard WoW slash registration; verified usable on Forever (modern client)
SLASH_LMTYAS1 = "/lmtyas"
SlashCmdList["LMTYAS"] = function(msg)
  msg = strtrim(msg or ""):lower()
  if msg == "" or msg == "toggle" then ns.UI:Toggle()
  elseif msg:sub(1, 5) == "probe" and ns.Probe then ns.Probe:Slash(msg:sub(7))
  else print("lmtyas: /lmtyas [probe]") end
end
```

### Event bootstrap with SavedVariables
```lua
-- Source: ARCHITECTURE.md Pattern 1/5, CLAUDE.md ("initialize in ADDON_LOADED")
local addonName, ns = ...
local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:SetScript("OnEvent", function(_, event, name)
  if event == "ADDON_LOADED" and name == addonName then
    LMTYAS_DB = LMTYAS_DB or { schema = 1 }
    ns.DB.db = LMTYAS_DB
    f:UnregisterEvent("ADDON_LOADED")
  end
end)
```

### TOC
```
## Interface: 16001
## Title: Let Me Tell You A Story
## Notes: Teleprompter for roleplay storytellers - send your story line by line.
## Author: tjoffe75
## Version: @project-version@
## Category: Roleplay
## IconTexture: Interface\Icons\INV_Misc_Book_09
## AddonCompartmentFunc: LMTYAS_OnAddonCompartmentClick
## AddonCompartmentFuncOnEnter: LMTYAS_OnAddonCompartmentEnter
## AddonCompartmentFuncOnLeave: LMTYAS_OnAddonCompartmentLeave
## SavedVariables: LMTYAS_DB

DB.lua
Core.lua
Story.lua
Stories\placeholder.lua
Sender.lua
Player.lua
UI.lua
Entry.lua
Dev\Probe.lua
```
`IconTexture: Interface\Icons\INV_Misc_Book_09` is a placeholder icon path [ASSUMED: texture exists on Forever; falls back harmlessly if not]. `## Version: @project-version@` stays literal in dev builds (packager substitutes it later; it shows as text in the AddOn list locally, acceptable).

### Test runner skeleton (lupa)
```python
# tools/luatest.py   (run: .venv/Scripts/python tools/luatest.py)
from lupa.lua51 import LuaRuntime
import glob, sys, pathlib
lua = LuaRuntime(unpack_returned_tuples=True)
lua.execute(pathlib.Path("tests/wowstub.lua").read_text(encoding="utf-8"))
loadfile = lua.eval("loadfile")
# modules are loaded with WoW's (addonName, ns) varargs
ns = lua.eval("{}")
for f in ["Story.lua", "Stories/placeholder.lua", "Sender.lua", "Player.lua"]:
    chunk = loadfile(f)
    chunk("lmtyas", ns)
failed = 0
for spec in sorted(glob.glob("tests/*_spec.lua")):
    chunk, err = loadfile(spec)
    if chunk is None: print(err); sys.exit(1)
    failed += int(chunk("lmtyas", ns) or 0)
sys.exit(1 if failed else 0)
```

## State of the Art

| Old Approach | Current Approach (Forever) | Impact |
|--------------|----------------------------|--------|
| `SendChatMessage`, `DoEmote` globals | `C_ChatInfo.SendChatMessage`, `C_ChatInfo.PerformEmote`; globals exist only behind `loadDeprecationFallbacks` | Call `C_ChatInfo` directly. |
| `SAY/YELL/CHANNEL` HW only | plus `EMOTE` HW outdoors (1.60.1; retail 12.1.7) | One action per press for all kinds. |
| Wiki "DoEmote does not require a hardware event" (old retail note) | Unverified for `PerformEmote` on Forever | Probe Q5, do not rely on it. |
| `InterfaceOptions`, `UIDropDownMenu` | Settings API, `MenuUtil` | Not used in Phase 1. |

**Deprecated/outdated for this project:** Classic-era snippets (`this`, `arg1`), `getglobal`, `category="ADDONS"` on bindings (use `header`).

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | Flat repo layout (TOC at repo root) is preferred over an inner `lmtyas/` folder | Project Structure | Wrong junction/packager config; cheap to change in plan 1, ask user/planner. |
| A2 | Chat event arg positions for sender GUID (arg12) and that payloads are not secret outdoors | Probe | Echo detection logic needs adjusting; verify with `/etrace`. |
| A3 | `IconTexture` path `INV_Misc_Book_09` exists on Forever | TOC | Missing icon in compartment only; cosmetic. |
| A4 | Compartment click is a hardware event | Probe Q7 | Irrelevant to design (compartment only toggles window). |
| A5 | Binding Lua body counts as a hardware event | Pattern 2 | Core path; this is exactly what Q7 settles. Fallback `CLICK` binding documented. |
| A6 | A hidden frame still receives a `CLICK Name:LeftButton` binding | Decision matrix | Only matters if A5 fails; probe-verify if needed. |
| A7 | `PerformEmote(token,"none")` yields untargeted text on Forever | Pitfall 3 | Probe Q3 settles. |
| A8 | The probe's quiet-spot, few-lines pacing avoids spam enforcement | Pitfall 8 | Low-probability account chat penalty. |

## Open Questions (RESOLVED)

1. **VOICE-01 asterisk style.** Roadmap criterion 4 shows gesture lines as `/e` text "*throws a branch on the fire*". `/e` text is server-prefixed with the character name and needs no asterisks ("Name throws a branch on the fire."). Recommendation: store emote text without name and without asterisks and send via `EMOTE`; treat asterisks as a display/authoring convention only. Confirm with the user during plan check.
   - RESOLVED: CONTEXT D-01/D-02. Plain `EMOTE` with no asterisks, and stored text has no name. D-03: the prompter shows the name for display only.
2. **Where is the WoW Forever install?** Not found in common paths on this machine. The human provides `<WoW>\_forever_` for the junction and for reading the SavedVariables file path (`...\_forever_\WTF\Account\<ACCOUNT>\SavedVariables\lmtyas.lua`).
   - RESOLVED: CONTEXT D-19/D-21. There is no junction and the path is not needed. The user unzips the build into `<WoW>\_forever_\Interface\AddOns\`. Probe evidence comes back by copy-paste dump (D-16), not from the SavedVariables file.
3. **Is the SavedVariables cold-start bug still present on the current build?** Only Q9 answers.
   - RESOLVED (by procedure): probe case Q9 (Plan 01-02 cold-start record, Plan 01-03 full client restart + DUMP 2). The result becomes `COLD_START_SV` in 01-PROBE-REPORT.md.
4. **Is "outdoors" enough, or does the camping/campfire mechanic change anything?** CAMP-01 is deferred; the probe should note whether standing at a Forever campfire behaves like open world.
   - RESOLVED (by procedure): CONTEXT D-15 adds a `campfire` probe case (Plan 01-03 step 7, tag `campfire`). The result becomes `CAMPFIRE_DIFFERS` in 01-PROBE-REPORT.md.

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| WoW: Forever client with dev addon folder | All in-game checks, probe | Unknown (not found in common paths; human has it) | 1.60.1 | None; blocks Phase 1 completion (human checkpoint) |
| Python | luatest runner | yes | 3.11.0 | — |
| lupa (PyPI) | luatest runner | no (installable in venv, verified) | 2.8 | skip stub tests, rely on luacheck |
| luacheck.exe | lint | downloadable (verified runs) | 1.2.0 | LuaLS diagnostics |
| lua / luajit / luarocks / busted | alternative test path | no | — | use lupa |
| Node | not needed | yes | 22.21 | — |
| gh CLI | fetch luacheck, wow-ui-source | yes | 2.81.0 | direct download |
| git | repo | yes | 2.51.2 | — |
| BugGrabber/BugSack on Forever | seeing Lua errors during probe | unknown (human) | — | `/console scriptErrors 1` |
| Another player/listener or second client | seeing what others receive (echo is enough for the probe) | not required | — | own-echo events; a nearby friend is a bonus for VOICE-01 visual check |

**Missing with no fallback:** the WoW client path/access (human must run the probe).
**Missing with fallback:** lupa (install in venv), luacheck (download).

## Security Domain

Applicable to a local-only addon with no network, no addon messages and no external input in Phase 1.

| ASVS Category | Applies | Standard Control |
|---------------|---------|------------------|
| V2/V3 Auth, Session | no | — |
| V4 Access Control | no | — |
| V5 Input Validation | yes (small) | Story validator: kinds/tokens whitelist, strip `|` and control characters from outgoing text (bundled content is trusted, but the validator is the same code later used on imports) |
| V6 Cryptography | no | — |

| Pattern | STRIDE | Mitigation |
|---------|--------|------------|
| `loadstring` on data | Tampering/EoP | Never used; stories are Lua data files shipped with the addon |
| Spam / automated send (ToS) | Abuse | One action per hardware event, no timers (PLAY-08), static check |
| Global namespace pollution/taint | Tampering | `local addonName, ns = ...`, luacheck globals list, no Blizzard function replacement |
| Escape-sequence injection (`|c`, `|H`) | Spoofing | Validator rejects `|` in outgoing text |

## Project Constraints (from CLAUDE.md)

- Plain Lua 5.1 + FrameXML, **no embedded libraries in v1** (no Ace3, LibStub, LibDataBroker, LibDBIcon).
- Single `lmtyas.toc`, `## Interface: 16001`; no suffix TOC.
- Chat via `C_ChatInfo.SendChatMessage`; emotes via `C_ChatInfo.PerformEmote` (never `DoEmote`, never global `SendChatMessage`).
- One chat message per hardware event outdoors; send synchronously in OnClick/binding; **no `C_Timer`, OnUpdate or queued sends** for SAY/EMOTE.
- Native UI only: Settings API, `MenuUtil`, ScrollBox, AddOn Compartment, `Bindings.xml`; avoid `UIDropDownMenu`, `FauxScrollFrame`, `InterfaceOptions_AddCategory`.
- Initialize SavedVariables in `ADDON_LOADED`, never at file scope; do not use `LoadSavedVariablesFirst`; skip `AllowLoadGameType`.
- Do not use `WOW_PROJECT_ID` to detect Forever; do not anchor to Blizzard unit/minimap/action-bar frames; standalone movable frame.
- Tooling: LuaLS + Ketho annotations (not covering Forever-only globals), luacheck, junction deploy, `/reload` vs restart rules.
- Must comply with Blizzard UI Add-On Development Policy (readable code, free); bundled stories original text.
- Work must go through a GSD workflow (no direct edits outside it).

## Sources

### Primary (HIGH confidence)
- Gethe/wow-ui-source `forever` branch (version.txt `1.60.1.70959`): `Blizzard_APIDocumentationGenerated/ChatInfoDocumentation.lua` (SendChatMessage, PerformEmote, InChatMessagingLockdown, AreOutgoingAddonChatMessagesRestricted, chat events), `RestrictedActionsDocumentation.lua`, `SocialRestrictionsDocumentation.lua`, `Blizzard_DeprecatedChatInfo/Deprecated_ChatInfo.lua`, `Blizzard_ChatFrameBase/Mainline/ChatEmoteConstants.lua`, `Shared/ChatFrameEditBox.lua`, `Blizzard_Minimap/Mainline/AddonCompartment.lua`, `Blizzard_FrameXML/Bindings_Camelot.xml`, `Blizzard_UIPanelTemplates/.../UIPanelTemplates.xml`.
- warcraft.wiki.gg: `API:SendChatMessage` and `API_types/SendChatMessageType` (HW table, 255, languageID rule), `API:DoEmote` (tokens, `"none"`, ~0.25 s throttle), `Creating_key_bindings`, `Addon_compartment`, `TOC_format`, `Patch_1.60.1/API_changes` (TOC 16001, SavedVariables-not-loading fix at 70009, `forever` game type at 70291), `Patch_1.60.1/API_changes/notes` (EMOTE hardware event).
- Executed locally: `luacheck.exe` 1.2.0 runs; lupa 2.8 lua51 `_VERSION == "Lua 5.1"`; `slopcheck scan lupa --pkg pypi` = OK.

### Secondary (MEDIUM confidence)
- Questie `docs/saved-variables-investigation.md` and `docs/forever-development.md`: cold-start SavedVariables failure on 69913 with reduced reproducer; client caching old `_Camelot.toc`; junction deploy.
- Project research: STACK.md, ARCHITECTURE.md, PITFALLS.md, SUMMARY.md (read; used as baseline, two corrections noted: binding `category`, global-fallback).

### Tertiary (LOW confidence, validate in-game)
- Hardware-event status of `PerformEmote`, multi-send per press, binding-body-as-HW-event, own-echo detection argument positions, SecureActionButton `PreClick` fallback viability.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH, all APIs read from the Forever source/wiki; tooling executed locally.
- Architecture: HIGH for structure, MEDIUM for input-path behaviour until probed.
- Probe design: MEDIUM-HIGH; event argument positions need `/etrace` confirmation.
- Pitfalls: MEDIUM-HIGH; cold-start SavedVariables is a real Forever-specific hazard with a known reproducer.

**Research date:** 2026-11-19
**Valid until:** 2026-12-03 (Forever is in beta/early-live and patching; the API source branch moved from 69913 to 70959 within weeks. Re-check `version.txt` and the TOC format page before executing.)
