# Phase 1: Probe & First Campfire Line - Context

**Gathered:** 2026-11-19
**Status:** Ready for planning

<domain>
## Phase Boundary

lmtyas loads on WoW: Forever from a plain `lmtyas.toc` (Interface 16001) and opens and closes via `/lmtyas` and the AddOn Compartment. An in-game probe (`Dev/Probe.lua`) answers the hardware-event questions and is written up as `01-PROBE-REPORT.md`. Following that report, the teller sends one short placeholder story outdoors, one line per button click or keybind press, as `/say`, `/e` and built-in emote animations. Nothing is sent without a press.

Requirements: FND-01, FND-02, FND-03, PLAY-01, PLAY-02, PLAY-08, VOICE-01.
Not in this phase: the scrolling prompter, navigation, edit-before-send, resume, splitting, persisted window and failure UX beyond the status line (Phase 2), plus import, branching and the library (Phase 3+).

</domain>

<decisions>
## Implementation Decisions

### Emote (gesture) lines
- **D-01:** Gesture lines are sent as plain `EMOTE` (`/e`) with no asterisks. Listeners see `Tjoff throws a branch on the fire.` The server prepends the name.
- **D-02:** Stored emote text has no character name and no asterisks: `throws a branch on the fire.`. This settles Open Question 1 in 01-RESEARCH.md.
- **D-03:** **Prompter display overrides the UI-SPEC default.** Emote lines are shown with the player's character name prepended, exactly as listeners will see them, with the `EMOTE` badge: `[EMOTE] Tjoff throws a branch on the fire.`. Use `UnitName("player")` for display only. The name is never added to the sent text.
- **D-04:** No auto-punctuation or auto-capitalisation. Text is sent exactly as written. Sanitizing `|` and control characters is still allowed per the validator.

### Animation lines
- **D-05:** An `anim` line is its own prompter line and takes its own press. Animations are not paired with say or emote lines in v1. If the probe (Q6) shows a press can carry two actions, record that as a future option only and do not build it.
- **D-06:** Animations always play untargeted (`Tjoff bows.`, never `Tjoff bows before Anna.`). Use whichever `PerformEmote` argument variant the probe (Q3) shows produces untargeted text. If untargeted text cannot be forced while a target is selected, the prompter shows a warning on anim lines when `UnitExists("target")`, asking the teller to clear their target. The press is not blocked. It still plays, and the warning makes the risk visible.
- **D-07:** Allowed animation tokens in v1 are a curated storyteller whitelist: `TALK, BOW, WAVE, LAUGH, POINT, SIT, STAND, KNEEL, CRY, SHY, SALUTE, APPLAUD`. All of them come from the verified Forever `EmoteList`. Silly tokens (CHICKEN, RUDE, FLEX, KISS, etc.) are excluded. The validator rejects tokens outside the whitelist.
- **D-08:** The prompter shows anim lines with a friendly name derived from the token, such as `[ANIM] Bow`, not the raw token and not the predicted chat text.

### Placeholder story
- **D-09:** `b:placeholder` is a tellable, original, atmospheric campfire mini-story of 8–12 lines that is not tied to a specific lore event. It must use every line kind at least once (say, emote, anim, note) and be good enough to use as a warm-up with the owner's RP group.
- **D-10:** Claude (the executor) drafts the text. The user reviews and edits it before the task counts as done, which needs a human-verify checkpoint. The text is original, with no Blizzard or wiki wording.
- **D-11:** Language: English.
- **D-12:** At the end of the story, playback stops with the button showing `Story finished` (disabled) and `Restart story` available, per the UI-SPEC. It does not loop.
- **D-13:** The story stays after Phase 1 as a bundled starter or warm-up story. It does not count toward the ≥8 lore retellings (CONT-01). Its id and title may be renamed from "placeholder" to something in-world. The planner or executor chooses the title, and the user approves it with the text.

### Probe session
- **D-14:** The owner runs the probe alone at a quiet outdoor spot. Own-echo events are the evidence. A second player is not required.
- **D-15:** Include the optional cases: **Q11** (indoors or city compared with outdoors), **Q12** (grouped compared with solo), and a new case, **near a Forever camping campfire** (does it behave like open world?). This addresses research Open Question 4. Each one becomes a row in the probe report.
- **D-16:** Probe results come back by **copy-paste**: `/lmtyas probe dump` opens a copyable EditBox, and the user pastes its contents into the Claude session. The executor writes `01-PROBE-REPORT.md` from the pasted dump. Do not depend on reading the SavedVariables file from disk, although the dump format can mirror `LMTYAS_DB.probe.log`. Q9 (cold-start SavedVariables) is still tested, and its result is also reported via the dump after the client restart.
- **D-17:** `Dev/Probe.lua` stays in the git repo so it can be rerun after Forever patches. The install package and the later `.pkgmeta` must exclude it, so players never get it.
- **D-18:** If the probe shows that both the plain Button path and the Binding path fail and only the `SecureActionButtonTemplate` macro fallback is left, **stop and escalate to the user**. Do not build the fallback automatically.

### Dev deploy / install
- **D-19:** **No directory junction.** The user installs the addon themselves, following the standard WoW: Forever addon rules. A local build script produces `dist/lmtyas-<version>.zip` containing a top-level `lmtyas/` folder with only the shipped addon files: TOC, Lua, `Bindings.xml` and media. It excludes `.planning`, `tests`, `tools`, `Dev`, `.github`, `.vscode` and `*.md` except README. The user unzips it into `<WoW>\_forever_\Interface\AddOns\`, the same as a CurseForge download. This replaces the `mklink /J` recommendation in CLAUDE.md and STACK.md for this project.
- **D-20:** The probe needs a package that **includes** `Dev/Probe.lua`, while the release package excludes it. Offer either a dev variant of the build, such as a `--dev` flag that includes `Dev/`, or a debug-gated include. The planner chooses. The user installs the dev zip for the probe session.
- **D-21:** The WoW install path is not needed by Claude. Install steps are written for the user in a human-action checkpoint, and the AddOns path is given generically.

### Keybinds
- **D-22:** There is no default key for `LMTYAS_SEND_NEXT` or `LMTYAS_TOGGLE`, and `Bindings.xml` sets no `default=`. The user binds the keys in Key Bindings.

### Claude's Discretion
- Friendly-name mapping for the anim tokens (D-08), for example `TALK → Talk`.
- Exact build-script tech for the zip (PowerShell or Python), given the Windows dev machine and Python 3.11 available.
- How the dev and release package split is implemented (D-20).
- Repo layout, flat or with an inner folder (research A1). The zip must still contain `lmtyas/` at top level.
- The placeholder story's title and exact text, subject to the user's approval (D-10, D-13).

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Phase 1 research and design contract
- `.planning/phases/01-probe-first-campfire-line/01-RESEARCH.md` — stack, patterns (sync send in the handler, shared binding entry, node-graph schema 1), probe questions Q1–Q12, harness shape, decision matrix, offline verification, pitfalls
- `.planning/phases/01-probe-first-campfire-line/01-UI-SPEC.md` — approved window layout, copy, colours and interaction contract. **Exception:** emote display now prepends the player name (D-03), and anim display uses the friendly name (D-08). The planner should update or annotate the UI-SPEC accordingly.

### Project-level
- `.planning/PROJECT.md` — vision, constraints, key decisions
- `.planning/REQUIREMENTS.md` — FND-01..03, PLAY-01/02/08, VOICE-01 definitions
- `.planning/ROADMAP.md` §Phase 1 — goal, success criteria, node-graph note
- `.planning/research/STACK.md`, `.planning/research/ARCHITECTURE.md`, `.planning/research/PITFALLS.md` — stack rationale, module layout, pitfalls. Note that D-19 replaces the junction deploy described there.
- `CLAUDE.md` — tech-stack rules (C_ChatInfo, no libs, no timers in the send path, ADDON_LOADED init)

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- None. This is a greenfield repo containing only README.md, CLAUDE.md and `.planning/`.

### Established Patterns
- None yet. Phase 1 sets them: the `local addonName, ns = ...` namespace, one event frame, `ADDON_LOADED` init, Lua-created frames from Blizzard templates, and a stub-based lupa test runner plus luacheck (per 01-RESEARCH.md).

### Integration Points
- WoW client: `C_ChatInfo.SendChatMessage`, `C_ChatInfo.PerformEmote`, `Bindings.xml`, TOC `AddonCompartmentFunc`, `LMTYAS_DB` SavedVariables (schema 1).

</code_context>

<specifics>
## Specific Ideas

- The prompter should show the teller exactly what listeners will see for emotes, for example `Tjoff throws a branch on the fire.`
- The starter story is something the owner could actually tell at the start of an RP evening, not test gibberish.
- The owner wants an install package handled "according to the standard WoW: Forever addon rules", so it must behave like a normal downloaded addon.

</specifics>

<deferred>
## Deferred Ideas

- Pairing an animation with a say or emote line in one press (`line.alsoAnim`). Revisit only if the probe Q6 shows it is allowed, and only with a user decision in a later phase.
- Other animation tokens beyond the curated set. Revisit if story authors ask for them.
- A debug-flag probe in the release build, for bug reports from users. It was rejected for now in favour of excluding the probe from the package (D-17).

</deferred>

---

*Phase: 01-probe-first-campfire-line*
*Context gathered: 2026-11-19*
