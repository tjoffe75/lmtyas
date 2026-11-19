<!-- GSD:project-start source:PROJECT.md -->
## Project

**Let Me Tell You A Story (lmtyas)**

A World of Warcraft addon for **WoW: Forever** aimed at roleplayers. When players gather around a campfire, the storyteller opens a teleprompter window and tells a story at their own pace: each button/key press sends the next line as `/say`, `/e` or an emote, and the teller can skip, edit or improvise lines live. The addon ships with original, lore-grounded stories and lets players write, import and share their own.

**Core Value:** At the campfire, the storyteller can deliver a story smoothly, line by line, in their own rhythm — with the full text in front of them and one press to send the next line in character.

### Constraints

- **Tech stack:** Lua + WoW FrameXML/XML, no external runtime — it's what the client loads
- **Compatibility:** WoW: Forever client, Interface 16001 — the only target flavor
- **Platform rules:** must comply with Blizzard UI Add-On Development Policy (free, readable code) — required for CurseForge publishing
- **Chat API:** one chat message per hardware event outdoors — enforced by the client
- **Content licensing:** bundled stories must be original text — public distribution
- **Libraries:** prefer no or minimal embedded libs (Ace3 only if clearly justified) — keep the addon light and easy to maintain
<!-- GSD:project-end -->

<!-- GSD:stack-start source:research/STACK.md -->
## Technology Stack

## TL;DR (prescriptive)
- Use plain Lua 5.1 and native FrameXML APIs. Do not embed any libraries in v1. No Ace3, LibStub, LibDataBroker or LibDBIcon.
- Ship one TOC, `lmtyas.toc`, with `## Interface: 16001`.
- Send chat with `C_ChatInfo.SendChatMessage`. The global `SendChatMessage` is deprecated. Perform emotes with `C_ChatInfo.PerformEmote`, because `DoEmote` was removed in 12.0.0.
- On Forever, `SAY`, `YELL`, `EMOTE` and `CHANNEL` all require a hardware event outdoors. One click or keypress sends exactly one line. This confirms the core UX and is not optional.
- Use the native modern UI: Settings API, `MenuUtil` context menus, ScrollBox lists, the AddOn Compartment entry and `Bindings.xml` keybinds.
- Tooling:
## 1. Game flavor facts (verified)
| Fact | Value | Confidence | Source |
|------|-------|------------|--------|
| Forever patch / interface | **1.60.1 / `16001`** | HIGH | warcraft.wiki.gg TOC format; Questie `Questie_Forever.toc`; many CurseForge pages |
| Client base | Modern client built on **12.1.5** (diff "12.1.5 (69952) → 1.60.1 (70205)"). It includes Midnight's addon restrictions and secret values. | HIGH | warcraft.wiki.gg Patch 1.60.1/API changes |
| Game type | Internal name `camelot`, with `forever` as an alias. Blizzard said it "may be changed to Forever in the future". `WOW_PROJECT_CAMELOT = 18` exists. | HIGH | wiki Patch 1.60.1 page |
| `WOW_PROJECT_ID` at runtime | Reports **1**, the same as Retail, according to Questie's live testing. Do not use it to detect Forever. Use the interface range 16000–16999 instead. | MEDIUM (one credible source) | Questie `docs/forever-development.md` |
| AddOns folder | `World of Warcraft\_forever_\Interface\AddOns` | MEDIUM-HIGH (CurseForge blog plus several guides) | CurseForge blog "wow-forever-migrate-addons-beta-to-live" |
| Verify in-game | `/dump select(4, GetBuildInfo())` should print `16001` | HIGH | — |
## 2. TOC file
### Which file name
- Suffixed TOCs only help multi-flavor addons, and lmtyas targets Forever only.
- The plain `.toc` is unaffected by a possible Camelot → Forever rename.
- Questie found that the client **cached an old `_Camelot.toc` filename** after a rename and then reported the addon as missing. Avoiding suffix churn avoids that trap.
- BigWigsMods/packager reads `16???` as game type `forever` (supported since v2.6.0).
### Fields to use
## Interface: 16001
## Title: Let Me Tell You A Story
## Notes: Teleprompter for roleplay storytellers - send your story line by line.
## Author: tjoffe75
## Version: @project-version@
## Category: Roleplay
## IconTexture: Interface\AddOns\lmtyas\Media\icon
## AddonCompartmentFunc: LMTYAS_OnAddonCompartmentClick
## AddonCompartmentFuncOnEnter: LMTYAS_OnAddonCompartmentEnter
## AddonCompartmentFuncOnLeave: LMTYAS_OnAddonCompartmentLeave
## SavedVariables: LMTYAS_DB
## SavedVariablesPerCharacter: LMTYAS_CharDB
## X-Curse-Project-ID: <fill after creating CurseForge project>
## X-License: <choose, e.g. MIT>
## X-Website: https://github.com/tjoffe75/lmtyas
| Field | Why | Confidence |
|-------|-----|------------|
| `Interface: 16001` | Without it the addon is marked out of date. | HIGH |
| `Title`, `Notes`, `Author` | Shown in the AddOns list and on CurseForge. `Title` can be localized (`Title-deDE`), but that is not needed for v1. | HIGH |
| `Version: @project-version@` | The packager replaces this with the git tag, so the version lives in one place. | HIGH |
| `Category` | Groups the addon in the modern AddOns list. It is free text. | HIGH (directive exists). The "Roleplay" value is our choice. |
| `IconTexture` (or `IconAtlas`) | Icon in the AddOns list and the compartment. `IconTexture` wins if both are set. | HIGH |
| `AddonCompartmentFunc` (+ `OnEnter` / `OnLeave`) | Gives a minimap-area entry with no library. The `Func` directive alone triggers auto-registration. The functions must be **globals**. | HIGH |
| `SavedVariables` / `SavedVariablesPerCharacter` | Account-wide story library and settings, plus per-character progress if desired. | HIGH |
| `X-Curse-Project-ID` | Lets the packager and tooling link to the CurseForge project. Optional metadata. | HIGH |
| `LoadSavedVariablesFirst` | **Leave it out.** Read SavedVariables in `ADDON_LOADED`, never at file scope. That way load order does not matter. Questie saw file-scope writes overwritten when this was `0`. | MEDIUM |
| `AllowLoadGameType` | Skip it. The wiki warns it is satisfied when none of the listed types are recognized, which makes it a footgun. CurseForge flavor tagging already limits distribution. | MEDIUM |
## 3. What "modern 12.x client" means for this addon
| Area | Implication | Confidence |
|------|-------------|------------|
| **Chat sending** | Use `C_ChatInfo.SendChatMessage(msg, chatType, languageID, target)`. The global `SendChatMessage` has been deprecated since 11.2.0 and will be removed. | HIGH |
| **Hardware events** | `SAY`, `YELL` and `CHANNEL` need a hardware event outdoors (since 8.2.5). Forever 1.60.1 adds: *"EMOTE now requires a hardware event when called from addon code outside of instances."* Every line type must be sent directly from an `OnClick` or keybind handler. No `C_Timer` deferral, no queued sends. | HIGH |
| **Emotes/animations** | `DoEmote` was removed in 12.0.0 (standard). Use `C_ChatInfo.PerformEmote(emoteName [, targetName [, suppressMoveError]])` → `success`. Its hardware-event requirement is **not documented**. Test it in-game, and assume it is required to stay safe. | HIGH for the API; LOW for the HW rule |
| **Macro chat restriction** | `RestrictedForMacroChatMessages` only applies to *macro-initiated* messages during *instance encounters*. Campfire RP outdoors is unaffected. | HIGH |
| **Secret values** | They mostly affect combat and unit data (`UnitHealth`, auras, GUIDs) and data in "chat messaging lockdown" (encounters, M+, PvP, communication-restricted maps). A teleprompter barely touches them. 1.60.1 also makes `GetFrameStrata` return secrets for some frames, so do not read strata from Blizzard frames. | HIGH |
| **Addon messages (later "share stories" milestone)** | `C_ChatInfo.SendAddonMessage` is restricted or blocked in instances under Midnight rules (sources disagree on the details). On Forever, *trial accounts can no longer send addon messages*. Design sharing as "works in the open world, fails gracefully elsewhere". | MEDIUM |
| **Message length** | A chat message is capped at 255 bytes, and UTF-8 non-English text uses more bytes per character. The story importer and editor must split lines or warn. | HIGH (long-standing limit). Re-test on Forever. |
| **Options UI** | Settings API: `Settings.RegisterVerticalLayoutCategory(name)`, `Settings.RegisterAddOnSetting(category, variable, variableKey, variableTbl, type, name, default)`, `Settings.CreateCheckbox` and `CreateSlider`, `Settings.RegisterAddOnCategory`, `Settings.OpenToCategory(category)`. The old `InterfaceOptions_AddCategory` is gone. Note the breaking changes in 11.0.2: use the current signature. | HIGH |
| **Menus** | Use `MenuUtil.CreateContextMenu(owner, generator)` and related functions. 1.60.1 added `MenuUtil.CreateSearchEntry`. Do not use `UIDropDownMenu` or LibUIDropDownMenu. | HIGH |
| **Lists** | Use ScrollBox and DataProvider (`CreateScrollBoxListLinearView` + `ScrollUtil.InitScrollBoxListWithScrollBar`) for the story library and line list. Do not use `FauxScrollFrame`. | MEDIUM (standard modern pattern, not re-verified for 1.60.1) |
| **Multi-line edit** | Use `ScrollingEditBoxTemplate` or a plain EditBox in a ScrollFrame for the editor milestone. | MEDIUM |
| **Keybinds** | `Bindings.xml` with `BINDING_HEADER_LMTYAS` and `BINDING_NAME_...` globals. A key binding counts as a hardware event, so a "send next line" keybind is valid. | HIGH |
| **FrameXML removals** | 1.60.1 removed about 1041 FrameXML functions compared with 12.1.5, and reskinned player, target and minimap frames. Do not anchor to Blizzard unit frames. Check that any FrameXML helper still exists in the Forever source branch. | HIGH |
| **Zone awareness (later)** | `C_Map.GetBestMapForUnit("player")` and `C_Map.GetMapInfo`. Forever uses Classic-era content with its own map IDs (e.g. Zephras Isle 2521). Map IDs must come from Forever data, not Retail. | MEDIUM |
## Recommended Stack
### Core Technologies
| Technology | Version | Purpose | Why Recommended | Confidence |
|------------|---------|---------|-----------------|------------|
| Lua | 5.1 (WoW dialect) | All addon logic | It is the only language the client runs. Lua 5.1 semantics with WoW extensions such as `strsplit` and `tinsert`. | HIGH |
| WoW FrameXML / Lua frame API | Forever 1.60.1 (12.1.5 base) | UI: teleprompter window, buttons, lists | Native, no dependencies, styled to match the modern client. Prefer creating frames in Lua with `CreateFrame(..., "BackdropTemplate")` and templates. Use XML only for `Bindings.xml` and optional templates. | HIGH |
| `C_ChatInfo` | 1.60.1 | `SendChatMessage`, `PerformEmote`, later `SendAddonMessage` and `RegisterAddonMessagePrefix` | These are the current, non-deprecated APIs. | HIGH |
| Settings API | 10.0+ (11.0.2 signatures) | Options panel | Native, no AceConfig needed. | HIGH |
| SavedVariables | — | Story library, progress, settings | Native persistence. Initialize defaults in `ADDON_LOADED` for `lmtyas`. | HIGH |
### Supporting Libraries
| Library | Version | Purpose | When to Use | Confidence |
|---------|---------|---------|-------------|------------|
| *(none)* | — | — | v1: event frame + `ns` namespace (`local addonName, ns = ...`) + Settings API + AddOn Compartment covers everything. | HIGH |
| LibSerialize + LibDeflate | latest at the time | Compact story payloads for addon-message sharing | **Later milestone only (sharing)**, if stories exceed one 255-byte addon message. Embed via `.pkgmeta` externals. | MEDIUM |
| ChatThrottleLib (or AceComm-3.0, which bundles it) | latest | Throttled multi-part addon messages | **Later milestone only.** Not needed for chat lines, because one press sends one message. | MEDIUM |
| Total RP 3 / MSP API | — | Optional RP integration | Research in a later milestone. Treat it as `OptionalDeps`, never a hard dependency. | LOW |
### Development Tools
| Tool | Version | Purpose | Notes | Confidence |
|------|---------|---------|-------|------------|
| VS Code + **Lua Language Server** (sumneko/LuaLS) | 3.19.2 (2026-10-13) | Completion, type checks, diagnostics | Set `Lua.runtime.version = "Lua 5.1"` in `.vscode/settings.json` or `.luarc.json`. | HIGH |
| **Ketho WoW API** extension (`ketho.wow-api`) | 0.22.3 (2026-02-24) | WoW API, widget, event and enum annotations for LuaLS | It activates automatically when the folder contains a `.toc` file. Its annotations cover **Mainline 12.0.1**, Mists and Vanilla, but **not Forever 1.60.1**. Most APIs match. The roughly 176 Forever-added globals (e.g. `C_SkillInfo`, `C_GameRules.*`) are missing, and some removed FrameXML still appears. Add a small local `types/forever.lua` stub for anything you use that is missing. | HIGH for version; MEDIUM for coverage |
| **Gethe/wow-ui-source**, branch `forever` | 1.60.1 builds | Blizzard FrameXML and API documentation source for Forever | The authoritative reference for templates, mixins and `Blizzard_APIDocumentationGenerated`. Clone it shallow outside the repo and search it with grep. | HIGH |
| **luacheck** (lunarmodules fork) | 1.2.0 | Lint in CI: globals, unused variables | `.luacheckrc`: `std = "lua51"`, `max_line_length = false`, and list our deliberate globals (`LMTYAS_DB`, `LMTYAS_CharDB`, `SLASH_LMTYAS1`, `BINDING_*`, compartment functions). Add `read_globals` for the WoW API you use, or adapt a published WoW globals list. Run it from GitHub Actions with `lunarmodules/luacheck@v1`. | HIGH |
| **BigWigsMods/packager** | v2.7.0 (2026-11-05) | Build the zip, substitute `@project-version@`, upload to CurseForge (+ Wago, GitHub) | Forever support was added in v2.6.0 (`16???` → `forever`, `-g forever` or `-g camelot`). v2.7.0 allows 16001 in `_Mainline` TOCs and rejects it in `_Classic` TOCs. Use `BigWigsMods/packager@v2` in Actions. Env vars (per README): `CF_API_TOKEN`, `GH_API_TOKEN` (the built-in `GITHUB_TOKEN` is fine), optional `WAGO_API_TOKEN`. Trigger on tag push (`v*`). | HIGH |
| `.pkgmeta` | — | Packaging config | Use `package-as: lmtyas` and an `ignore:` list (`.planning`, `.github`, `.vscode`, `types`, `*.md` except README, `tests`). No `externals` in v1. | HIGH |
| Windows directory junction | — | Local dev deploy | `mklink /J "<WoW>\_forever_\Interface\AddOns\lmtyas" "E:\Egna_appar\lmtyas"`. A junction needs no admin rights, unlike `mklink /D`. Questie's team uses junctions and links successfully. The folder name must equal the TOC base name (`lmtyas`). | HIGH |
| BugGrabber + BugSack | latest on CurseForge (Forever builds) | Capture Lua errors without popups | Install it on the dev client. Also set `/console scriptErrors 1`. Confirm that Forever-flagged builds exist before relying on them. | MEDIUM |
| Built-in dev commands | — | In-game debugging | `/reload` reloads Lua and XML edits. **Restart the client** after adding or removing files or changing the `.toc`. Other commands: `/dump expr`, `/tinspect table`, `/fstack` (frame stack), `/etrace` (event trace), `/api` (in-game API docs), `/console scriptErrors 1`. | HIGH |
| DevTool (optional) | latest | Table and frame inspector | Optional. Nice to have, not needed. | LOW |
### Agent skills and docs (evaluated)
| Resource | Verdict | Why | Confidence |
|----------|---------|-----|------------|
| **JBurlison/WoWAddonAPIAgents** (Claude Code plugin `wow-addon-dev`, MIT, v2.6.0, pushed 2026-11-19, has a `forever` branch) | **Use as a reference.** Install it with `claude plugin marketplace add JBurlison/WoWAddonAPIAgents` and then `claude plugin install wow-addon-dev@wow-addon-api-agents`. | It has 39 skills (native UI, Settings system, CurseForge packaging, API index), targets live and Forever, and checks upstream weekly. It is useful for API lookups during implementation. Treat its output as a hypothesis and verify against the wiki and wow-ui-source. | MEDIUM |
| **Atraeau/WoW-Addons** (Forever multi-addon workspace: deploy/scaffold scripts, LuaLS setup, generated `types/WowForeverAPI.lua` covering 6,577 functions and 1,802 events, `.luacheckrc`) | **Do not adopt; read for ideas only.** | It is a multi-addon monorepo with its own build conventions, which is overkill for one addon. More importantly, it has **no LICENSE**, so its generated types and scripts are not legally reusable in a published addon repo. It does confirm the LuaLS + luacheck + link-deploy approach on Forever. | HIGH (license fact) / MEDIUM (usefulness) |
| warcraft.wiki.gg | **Primary API reference** | It maintains per-patch Forever API change pages (`Patch_1.60.1/API_changes`). | HIGH |
| Questie `docs/forever-*.md` | **Read before the persistence and UI phases** | These are the best public field notes on Forever quirks: WOW_PROJECT_ID, SavedVariables, TOC caching, tooltips. | MEDIUM |
## Installation
# One-time: editor
# Lint (local, optional; CI uses lunarmodules/luacheck action)
# Reference source (outside the repo)
# Dev deploy (cmd.exe, no admin needed)
# Optional: agent skills
## Alternatives Considered
| Recommended | Alternative | When to Use Alternative |
|-------------|-------------|-------------------------|
| Plain `lmtyas.toc` | `lmtyas_Forever.toc` (Questie style) | If the addon later supports a second flavor. Then keep plain `.toc` as the fallback. |
| No libraries | Ace3 (AceAddon/AceDB/AceConfig) | If the options grow to dozens of settings with profiles. It is unlikely for this addon. |
| AddOn Compartment | LibDBIcon + LibDataBroker | If users demand a draggable minimap icon or Titan Panel / ChocolateBar display. |
| Native Settings API | AceConfig-3.0 | Never for this project. |
| BigWigsMods/packager | CurseForge manual zip upload | For the very first upload, before the project ID exists, or if CI is not set up yet. |
| Directory junction | Copy-on-build script | If the repo ever needs a build step (it does not; Lua is shipped as-is). |
| LuaLS diagnostics only | luacheck too | You can skip luacheck locally. Keep it in CI because it catches accidental globals that LuaLS reports less aggressively. |
## What NOT to Use
| Avoid | Why | Use Instead |
|-------|-----|-------------|
| Global `SendChatMessage` | Deprecated in 11.2.0 and scheduled for removal. | `C_ChatInfo.SendChatMessage` |
| `DoEmote` | Removed in 12.0.0 (standard). | `C_ChatInfo.PerformEmote` |
| `C_Timer`, OnUpdate or queued sends for SAY/YELL/EMOTE | They break the hardware-event chain, so the client silently drops or blocks the message outdoors. Automation would also breach policy. | Send synchronously inside the `OnClick` or keybind handler |
| `UIDropDownMenu*` / LibUIDropDownMenu | Legacy API with taint history. The modern client uses Menu. | `MenuUtil.CreateContextMenu` |
| `InterfaceOptions_AddCategory` | Removed. | Settings API |
| `FauxScrollFrame` / HybridScrollFrame | Legacy. | ScrollBox + DataProvider |
| `WOW_PROJECT_ID` checks to detect Forever | It returns 1, the same as Retail (per Questie). | Not needed for single-flavor. If ever needed, use `select(4, GetBuildInfo())` with the range 16000–16999. |
| Reading or writing SavedVariables at file scope | They are not loaded yet, and writes get overwritten. | Initialize in `ADDON_LOADED` (arg1 == "lmtyas") |
| Classic-flavor addon templates or tutorials (`_Vanilla.toc`, `11509`, `this`/`arg1` globals, `getglobal`) | Forever runs the modern client, so Classic Era code patterns and Classic libraries do not load or behave differently. | Retail (12.x) examples cross-checked with the Forever wow-ui-source branch |
| Copying Atraeau `types/` into the repo | It has no license. | Write your own small stubs, or rely on the Ketho extension |
| Anchoring to Blizzard unit, minimap or action-bar frames | Reskinned or reorganized in 1.60.1, and some frames return secret strata. | A standalone movable frame, with position saved in SavedVariables |
## Stack Patterns by Variant
- One event frame, `ns` namespace, SavedVariables, a hand-built frame, `Bindings.xml`, `C_ChatInfo.SendChatMessage` and `PerformEmote`, compartment entry, slash command `/lmtyas`.
- This keeps the code tiny, dependency-free and easy to review for CurseForge.
- Add `C_ChatInfo.RegisterAddonMessagePrefix("LMTYAS")`, chunked `SendAddonMessage` over WHISPER or PARTY, and optionally LibSerialize + LibDeflate + ChatThrottleLib via `.pkgmeta` externals.
- Payloads exceed 255 bytes, and messaging is restricted in instances and for trial accounts.
- Use `OptionalDeps: totalRP3` and runtime detection (`C_AddOns.IsAddOnLoaded("totalRP3")`).
- Never hard-depend. The audience may not use TRP3 on Forever.
## Version Compatibility
| Package | Compatible With | Notes |
|---------|-----------------|-------|
| BigWigsMods/packager v2.6.0+ | Interface 16001 | Earlier versions do not map `16???` to a CurseForge game version. **Use v2.7.0 or later** (`@v2` floats to it). |
| ketho.wow-api 0.22.3 | Mainline 12.0.1 annotations | Covers most of the Forever (12.1.5-based) API. Forever-only additions are missing. |
| LuaLS 3.19.2 | ketho.wow-api 0.22.x | Standard pairing. |
| luacheck 1.2.0 | Lua 5.1 std | Use `std = "lua51"`. |
| Interface 16001 | Forever 1.60.1 builds 69893–70205 observed | Bump the number when Blizzard ships 1.60.2 or later. Watch warcraft.wiki.gg TOC format. |
## Open questions / validate in-game (feed into PITFALLS and phase research)
## Sources
- https://warcraft.wiki.gg/wiki/TOC_format — flavors, suffix precedence, Forever 16001, directives (HIGH)
- https://warcraft.wiki.gg/wiki/Patch_1.60.1/API_changes — 12.1.5 base, camelot/forever alias, EMOTE HW rule, trial addon messages, FrameStrata secret, FrameXML removals (HIGH)
- https://warcraft.wiki.gg/wiki/API_C_ChatInfo.SendChatMessage and https://warcraft.wiki.gg/wiki/API_SendChatMessage — signature, global deprecated in 11.2.0, HW chat types (HIGH)
- https://warcraft.wiki.gg/wiki/API_DoEmote and https://warcraft.wiki.gg/wiki/API_C_ChatInfo.PerformEmote — DoEmote removed in 12.0.0, PerformEmote signature (HIGH)
- https://warcraft.wiki.gg/wiki/Secret_Values — RestrictedForMacroChatMessages, SecretInChatMessagingLockdown (HIGH)
- https://warcraft.wiki.gg/wiki/Settings_API — Settings registration functions (HIGH)
- https://github.com/BigWigsMods/packager — commits 7391c8d "Add WoW Forever support (#202)" and 34709bd/4f0b1df; release v2.7.0 dated 2026-11-05 (HIGH, verified via gh)
- https://github.com/Questie/Questie — `Questie_Forever.toc`, `docs/forever-development.md`, `docs/saved-variables-investigation.md` (MEDIUM, credible field notes)
- https://github.com/Ketho/vscode-wow-api — releases 0.22.3 dated 2026-02-24, flavor badges (HIGH)
- https://github.com/LuaLS/lua-language-server — release 3.19.2 dated 2026-10-13 (HIGH)
- https://github.com/lunarmodules/luacheck — release v1.2.0 (HIGH)
- https://github.com/Gethe/wow-ui-source — `forever` branch exists (HIGH)
- https://github.com/JBurlison/WoWAddonAPIAgents — plugin, MIT, Forever branch, pushed 2026-11-19 (MEDIUM)
- https://github.com/Atraeau/WoW-Addons — Forever workspace, no license file (HIGH for facts)
- https://blog.curseforge.com/wow-forever-migrate-addons-beta-to-live/ — `_forever_` folder (MEDIUM-HIGH)
<!-- GSD:stack-end -->

<!-- GSD:conventions-start source:CONVENTIONS.md -->
## Conventions

Conventions not yet established. Will populate as patterns emerge during development.
<!-- GSD:conventions-end -->

<!-- GSD:architecture-start source:ARCHITECTURE.md -->
## Architecture

Architecture not yet mapped. Follow existing patterns found in the codebase.
<!-- GSD:architecture-end -->

<!-- GSD:skills-start source:skills/ -->
## Project Skills

No project skills found. Add skills to any of: `.claude/skills/`, `.agents/skills/`, `.cursor/skills/`, `.github/skills/`, or `.codex/skills/` with a `SKILL.md` index file.
<!-- GSD:skills-end -->

<!-- GSD:workflow-start source:GSD defaults -->
## GSD Workflow Enforcement

Before using Edit, Write, or other file-changing tools, start work through a GSD command so planning artifacts and execution context stay in sync.

Use these entry points:
- `/gsd-quick` for small fixes, doc updates, and ad-hoc tasks
- `/gsd-debug` for investigation and bug fixing
- `/gsd-execute-phase` for planned phase work

Do not make direct repo edits outside a GSD workflow unless the user explicitly asks to bypass it.
<!-- GSD:workflow-end -->



<!-- GSD:profile-start -->
## Developer Profile

> Profile not yet configured. Run `/gsd-profile-user` to generate your developer profile.
> This section is managed by `generate-claude-profile` -- do not edit manually.
<!-- GSD:profile-end -->
