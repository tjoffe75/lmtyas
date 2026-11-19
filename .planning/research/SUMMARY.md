# Project Research Summary

**Project:** Let Me Tell You A Story (lmtyas)
**Domain:** WoW: Forever (Interface 16001, modern 12.1.5-based client) roleplay storytelling / teleprompter addon, Lua + FrameXML, CurseForge release
**Researched:** 2026-11-19
**Confidence:** MEDIUM-HIGH (API/stack facts HIGH; Forever runtime behaviour MEDIUM until probed in-game)

## Executive Summary

lmtyas is a solo-teller prompter for campfire roleplay: the teller sees the whole story and sends it one line per key press as `/say`, `/e` or a built-in emote animation. Build it as a small, dependency-free Lua addon on the native modern UI stack (Settings API, ScrollBox/DataProvider, MenuUtil, AddOn Compartment, `Bindings.xml`), with all chat sent synchronously from a hardware-event handler. Forever is **not** a Classic client: it runs the retail 12.x API with Midnight's addon restrictions and secret values. Classic-era snippets, `DoEmote`, `UIDropDownMenu`, `InterfaceOptions_AddCategory` and the global `SendChatMessage` are wrong targets; use `C_ChatInfo.SendChatMessage` and `C_ChatInfo.PerformEmote`.

**What lmtyas should be good at from day one:**
1. Full-story prompter with **teller-only notes** that are never sent.
2. **Longer, sourced, zone-tagged Warcraft lore retellings** with background sheets.
3. **Teller-choice branching.**
4. **Multi-voice lines** (narrator `/e`, own `/say`, TRP3 NPC speech).

The data model must support branching from day one even though the branching UI ships later.

Dominant technical risk: the **hardware-event rule**. Forever 1.60.1 extends it to `EMOTE`, so SAY, YELL, CHANNEL and EMOTE all need one hardware event outdoors. Whether `PerformEmote` also consumes one, and whether one press may carry more than one send, is undocumented. Phase 1 must be an **in-game probe spike** before UI work. Secondary risks: byte-safe UTF-8 splitting at 255 bytes, `|` escaping, SavedVariables schema versioning before first public release, copyright/CC BY-SA hygiene for bundled stories, and silent send failures.

## Key Findings

### Recommended Stack

Plain Lua 5.1 on native FrameXML, **no embedded libraries in v1** (Questie had to patch AceGUI on Forever). Native: CallbackRegistryMixin, Settings, ScrollBox, MenuUtil, AddOn Compartment, `C_EncodingUtil` CBOR (later sharing). Tooling: VS Code + LuaLS 3.19.2 + Ketho WoW API 0.22.3 (covers Mainline 12.0.1, not ~176 Forever-only globals → small local stub file), luacheck 1.2.0 in CI, BigWigsMods/packager v2.7.0+ via GitHub Actions. Dev via `mklink /J` junction into `_forever_\Interface\AddOns`. Reference: Gethe/wow-ui-source `forever` branch. Optional reference skills: JBurlison/WoWAddonAPIAgents (MIT, Forever branch).

- **`C_ChatInfo.SendChatMessage` / `C_ChatInfo.PerformEmote`** — current chat/emote APIs.
- **`Bindings.xml` + plain Button `OnClick`** — carry the hardware event. NOT SecureActionButton/macrotext.
- **SavedVariables `LMTYAS_DB` (account) / `LMTYAS_CharDB` (char)** — init in `ADDON_LOADED`.
- **busted (offline)** — unit tests for pure-Lua modules.

### Expected Features

**Core strengths:** D1 teller-only notes + background sheet; D2 substantial lore retellings (15–40 lines) with sources/zones/faction/tone metadata; D4 teller-choice branching; D3 multi-voice lines; full scrolling prompter.

**Table stakes (v1):** T1 one press = one line (button + keybind); T2 per-line say/emote/anim; T3 prompter with current/upcoming lines, channel badge, byte counter; T4 back/skip/jump/restart; T5 transient edit-before-send; T6 byte-safe UTF-8 split into extra prompter lines + pipe handling; T8 library browser with filters + "pick for me"; T9 resume (rev-checked); T11 safety + visible failure feedback; T12 movable/compact window, slash command, compartment; T7/D2 ≥8 original sourced stories for public release.

**v1.x:** T10 paste-import, D3 NPC-speech, D5 zone suggestions, D8 pacing glow, D11 flourishes, D10 TRP3 tokens.
**v2+:** D6 editor, D4 branching UI, D7 sharing (export strings first, then addon messages), D9 camping awareness.
**Anti-features:** auto-play/timed playback, multi-message bursts per press, verbatim Blizzard/wiki text, unreviewed AI-generated stories (community is sensitive), scripting in stories, multi-actor cueing, public-channel sending, listener voting in v1.

### Architecture Approach

Layered, strictly downward: input (binding / OnClick / slash) → **Player** state machine → **Sender** adapter → WoW API. UI subscribes to a callback hub and owns no state; keybind works with window hidden. **Story = node graph from day one** (linear = one node). Bundled stories are read-only Lua data, never copied into SavedVariables. SavedVariables carry `schema` + ordered migrations from first release.

Components: Core/Events/DB; TextUtil + Story model/validator (pure, tested); Library (bundled ∪ user); Player (cursor `{storyId,nodeId,lineIdx,pendingTail,pendingEdit}`, no timers); Sender + Restrictions (≤1 message per call, reason on failure); Teleprompter UI / Library UI / Settings / Entry; later Editor, Import, Comms, Zone.

### Critical Pitfalls

1. Automating EMOTE/animations — one chat call per press from OnClick/binding/EditBox Enter only; test **outdoors**.
2. Splitting with `string.sub` — 255 is bytes; split on UTF-8/word boundaries at authoring time; overflow = next prompter line.
3. `PerformEmote` targets current target and is throttled (~0.25 s) — always pass `"none"`; separate step until probe proves otherwise.
4. SavedVariables without schema versioning / bundled stories copied into SV — add `schema` + migrations + `_backup`; store `rev` with cursor.
5. Silent failures (lockdown, silenced, trial, cross-faction scrambling, `|`) — show status, don't advance on known failure, sanitize pipes.
6. Copyright/policy — original retellings only (wiki prose is CC BY-SA); two licenses (code MIT/GPL, stories CC BY/BY-SA); no in-game donation/ads; readable code.

## Hardware-Event Rule and Open Probe Questions

**Established:** SAY/YELL/CHANNEL need a hardware event outdoors (8.2.5+); **Forever 1.60.1 adds EMOTE**. `RestrictedForMacroChatMessages` only affects instance encounters but rules out secure macro buttons. Chat lockdown can block sends. Party/raid chat not HW-restricted.

**Probe in Phase 1 (live Forever, outdoors, with/without target):**
1. EMOTE from `C_Timer` vs keybind/OnClick — failure surface.
2. Does `PerformEmote` need a HW event? Return when throttled/restricted?
3. Can one HW event carry >1 send (SAY+PerformEmote, SAY+SAY)? Assume no.
4. Do Bindings.xml body, Button OnClick, typed `/lmtyas next`, EditBox OnEnterPressed all count?
5. Does `C_RestrictedActions` exist on Forever?
6. Any synchronous send success/failure signal, or watch `UI_ERROR_MESSAGE`/`CHAT_MSG_SYSTEM`?
7. `C_SocialRestrictions` function names on Forever.
8. SavedVariables survive a **cold client start** (Questie anomaly build 69913)?
9. Forever uiMapIDs (`/dump C_Map.GetBestMapForUnit("player")`).
10. PerformEmote understood cross-faction?
11. TRP3 3.5.x NPC-speech wire format vs pipe escaping (v1.x).

Rule of thumb regardless of outcome: **one press = one chat message**.

## Conflicts Between Research Files (resolved)

| Topic | Resolution |
|-------|------------|
| TOC suffix | Ship only plain `lmtyas.toc`, `## Interface: 16001` (immune to Camelot→Forever rename; Questie cache bug). Never `_Classic.toc`. |
| EMOTE HW status | Trust 1.60.1 notes: restricted. Confirm via probe #1. |
| `DoEmote` | Use `C_ChatInfo.PerformEmote`. |
| Pipes | Strip/replace raw pipes in authored text; escape for display only. Revisit for TRP3 NPC lines. |
| Repo layout | Repo root = addon folder; `.pkgmeta ignore` for tests/.planning/types/.github. |
| Share serialization | Native `C_EncodingUtil`; never `loadstring`. |
| SV names | `LMTYAS_DB` / `LMTYAS_CharDB`. |
| Phase order | Probe → data core → playback → UI. |
| Import in v1 | Minimal paste-import right after v1 core (end of v1 or v1.1). Decide at requirements. |
| Story count | 2–3 placeholders for dev; ≥8 original sourced stories for public release. |

## Implications for Roadmap

1. **Scaffold + Hardware-Event Probe Spike** — TOC, Core namespace/dispatcher, Bindings.xml, slash, luacheck/LuaLS, junction deploy, throwaway probe panel answering #1–#8. *Needs research (in-game).*
2. **Data Core** — TextUtil (UTF-8 split, sanitizing), node-graph Story schema + validator, Library, DB with schema/migrations/backup/sessions, 2–3 placeholder stories. *Standard.*
3. **Playback Engine** — Player, Sender, Restrictions, language selector, keybind/slash → `Player:Next()`. *Standard after probe.*
4. **Teleprompter UI, Library Browser, Settings** — ScrollBox prompter with centered line, badges, byte counter, editable current line, teller notes (D1), library browser, settings, compartment. *Standard.*
5. **Bundled Lore Content** (parallel from Phase 2) — ≥8 original retellings (Stalvan, Stonemasons/Defias, Hogger, Karazhan/Medivh, Hakkar, Mu'sha & An'she, Grom & Cenarius, Naralex), 15–40 lines, sources, Forever zone IDs, STORY_SOURCES.md, stories license, human author credit. *Needs research (lore verification).*
6. **Release Readiness** — .pkgmeta, GitHub Actions (packager v2.7.0+), licenses, CurseForge Forever project, "looks done but isn't" checklist incl. cold-restart SV test. *Standard.*

Later: v1.1 import + polish; v1.2 voices + TRP3 light + zone suggestions; v2 editor + branching; v2.x sharing; optional camping awareness.

## Confidence Assessment

| Area | Confidence | Notes |
|------|------------|-------|
| Stack | HIGH | Verified vs wiki, GitHub releases, Questie notes |
| Features | MEDIUM-HIGH | RP conventions MEDIUM/LOW |
| Architecture | MEDIUM-HIGH | HW-event semantics of bindings need in-game confirmation |
| Pitfalls | MEDIUM | Policy text from 2009; some API names from training knowledge |

**Gaps:** PerformEmote HW status & sends per press; send-failure detection; import timing; Forever lore era & uiMapIDs; pipe policy vs TRP3; SV cold-start anomaly; current addon policy text.

## Sources

Detailed source lists are in STACK.md, ARCHITECTURE.md and PITFALLS.md. Key primary sources:
- https://warcraft.wiki.gg/wiki/Patch_1.60.1/API_changes
- https://warcraft.wiki.gg/wiki/API_C_ChatInfo.SendChatMessage
- https://warcraft.wiki.gg/wiki/API_C_ChatInfo.PerformEmote
- https://warcraft.wiki.gg/wiki/TOC_format
- https://warcraft.wiki.gg/wiki/Secret_Values
- https://github.com/BigWigsMods/packager
- https://warcraft.wiki.gg/wiki/Warcraft_Wiki:Copyrights

---
*Research completed: 2026-11-19*
*Ready for roadmap: yes*
