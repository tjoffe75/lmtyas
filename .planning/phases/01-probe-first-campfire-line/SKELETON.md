# Walking Skeleton — Let Me Tell You A Story (lmtyas)

**Phase:** 1
**Generated:** 2026-11-19

## Capability Proven End-to-End

Standing outdoors on WoW: Forever, the teller installs lmtyas from a zip and opens the window with `/lmtyas` or the AddOn Compartment. Each press of the button or the keybind (window shown or hidden) sends the next line of the bundled starter story as `/say`, `/e` or an untargeted emote animation. The send path follows the in-game probe report.

## Architectural Decisions

| Decision | Choice | Rationale |
|---|---|---|
| Runtime / "framework" | Plain Lua 5.1 + native FrameXML API, frames built in Lua from Blizzard templates (`BasicFrameTemplateWithInset`, `UIPanelButtonTemplate`). No embedded libraries. | This is what the client loads. CLAUDE.md forbids libraries in v1, and it keeps the code small and reviewable for CurseForge. |
| Target flavor | WoW: Forever only. One plain `lmtyas.toc` with `## Interface: 16001`. | No suffix TOC, so there is no TOC-name caching trap (Questie) and no rename churn. |
| Namespace | `local addonName, ns = ...` in every file. Modules hang off `ns` (`ns.DB`, `ns.Events`, `ns.UI`, `ns.Story`, `ns.Library`, `ns.Sender`, `ns.Player`, `ns.Probe`). Globals are limited to the declared list in `.luacheckrc`. | No global pollution or taint. luacheck enforces it. |
| Event model | One event frame in `Core.lua`. A tiny in-addon callback hub `ns.Events:On(name, fn)` / `ns.Events:Fire(name, ...)` is used for `CURSOR_CHANGED` and `SEND_FAILED`. | The UI observes and never owns state (ARCHITECTURE Anti-Pattern 5). |
| Data layer | SavedVariables `LMTYAS_DB` (account-wide), initialized only in `ADDON_LOADED` for `lmtyas`, with `LMTYAS_DB.schema = 1`. All reads are type-checked (untrusted file). Phase 1 persists only `schema`, plus `probe.*` in dev builds. | This is the native persistence. The cold-start restore risk on Forever (Q9) means Phase 1 stores nothing valuable yet. |
| Story model | A node graph from day one: `{ id, schema = 1, rev, title, start, nodes = { [nodeId] = { lines = { {kind, text} or {kind = "anim", token} } } } }`. A linear story is a single node. Kinds: `say`, `emote`, `anim`, `note`. Bundled stories are Lua data files under `Stories/` registered through `ns.Story.Register` (validated). | Branching (Phase 3) and import add nodes and choices without a data migration. |
| Send contract | Synchronous send inside the hardware-event handler (Button `OnClick` / `Bindings.xml` body → `LMTYAS_SendNext()` → `ns.Player:Next()` → `ns.Sender.Send(line)`). It makes at most one `C_ChatInfo.SendChatMessage` / `C_ChatInfo.PerformEmote` call per press and uses no timers, OnUpdate, coroutines or queues. The cursor advances only when the call did not throw, was not in lockdown and the emote was not rejected. The final input path and PerformEmote argument come from `01-PROBE-REPORT.md` (Send Design Contract). | Forever requires a hardware event outdoors for SAY, YELL, EMOTE and CHANNEL. It is also the addon-policy and RP-etiquette rule (PLAY-08). |
| Input entry points | Global `LMTYAS_SendNext`, `LMTYAS_Toggle`, the compartment trio `LMTYAS_OnAddonCompartmentClick/Enter/Leave`, the bindings `LMTYAS_SEND_NEXT` and `LMTYAS_TOGGLE` (no `default=`, D-22) and slash `/lmtyas`. | Compartment and Bindings require globals. Everything routes into `ns`. |
| Deployment target | A local zip built by `tools/build.py`. Release: `dist/lmtyas-<version>.zip`. Dev (includes `Dev/Probe.lua`): `dist/lmtyas-<version>-dev.zip`. Each zip has a top-level `lmtyas/` folder. The user unzips it into `<WoW>\_forever_\Interface\AddOns\` like a CurseForge download (D-19, D-20, D-21). There is no directory junction. | This is the user's choice: standard addon install. The build mimics BigWigs packager semantics (`@project-version@` substitution, `#@do-not-package@` and `<!--@do-not-package@-->` blocks stripped in release) so Phase 5 CI is a drop-in. |
| Dev-only code | `Dev/Probe.lua` stays in git (D-17). It is listed in the TOC and probe bindings in `Bindings.xml` inside `do-not-package` blocks and is stripped from release builds and `.pkgmeta`. | It can be rerun after Forever patches, and players never get it. |
| Directory layout | Flat. `lmtyas.toc`, `*.lua`, `Bindings.xml`, `Stories/` and `Dev/` sit at the repo root. The tooling lives in `tools/` (`luatest.py`, `check_static.py`, `build.py`, `bin/luacheck.exe` ignored) and `tests/` (`wowstub.lua`, `*_spec.lua`, `test_build.py`). The build uses an allowlist (TOC-listed files + `Bindings.xml` + README). | It matches `package-as: lmtyas` for the BigWigs packager. One path to get right. |
| Offline verification | `luacheck.exe` 1.2.0 (`std = "lua51"`), a Python 3.11 + `lupa` (Lua 5.1) stub test runner that loads TOC-listed files with `("lmtyas", ns)`, and `tools/check_static.py` (TOC sanity, XML well-formedness, no timers or deprecated chat APIs in the send path). | No admin rights and no Lua install are needed. Version-correct byte semantics (`#"å" == 2`). |
| Auth | Not applicable (local client addon, no accounts, no network). | — |

## Stack Touched in Phase 1

- [ ] Project scaffold: TOC, namespace, event frame, luacheck, lupa test runner, static checks, zip build (Plan 01)
- [ ] "Routing": `/lmtyas` slash command, AddOn Compartment entry, `Bindings.xml` key bindings (Plans 01, 05)
- [ ] Data: SavedVariables `LMTYAS_DB.schema` written at `ADDON_LOADED` and read back after `/reload` and a cold restart (Plan 01, probe Q9 in Plans 02/03)
- [ ] UI: the window's `Send next line` button and keybind wired through Player → Sender → `C_ChatInfo` (Plans 04, 05)
- [ ] Deployment: dev zip installed for the probe (Plan 03), release zip installed for the campfire test (Plan 05)

## Out of Scope (Deferred to Later Slices)

- Scrolling story list, byte counter, note styling beyond the badge, window resize and persisted position (Phase 2: PROMPT-01..05)
- Back, skip, jump and edit-before-send (Phase 2: PLAY-03/04), resume after reload (PLAY-05), 255-byte splitting (PLAY-06), rich send-failure UX beyond the status line (PLAY-07)
- Import, library browser, branching and choice UI (Phase 3), the bundled lore library and filters (Phase 4), CI packaging and licenses (Phase 5)
- Pairing an animation with a say or emote line in one press (`line.alsoAnim`). This is deferred even if probe Q6 allows it.
- Animation tokens beyond the D-07 whitelist, a release-build debug probe, Settings panel, minimap icon library
- Directory-junction dev deploy (replaced by zip install, D-19)

## Subsequent Slice Plan

Each later phase adds one vertical slice on top of this skeleton without altering its architectural decisions:

- Phase 2: Full teleprompter. A scrolling prompter with badges, notes, background sheet, navigation, edit-before-send, safe splitting, failure feedback and resume, all on the same Player/Sender contract.
- Phase 3: Own stories. Paste-import into `LMTYAS_DB` stories (same schema 1 node graph), a library browser and branching choice points (`nodes[*].choices`).
- Phase 4: Bundled lore library. At least 8 original retellings as more `Stories/*.lua` data files, with metadata, filters and "pick for me".
- Phase 5: Release. BigWigs packager CI with `.pkgmeta`, the same `do-not-package` semantics as `tools/build.py`, licenses and the release checklist.
