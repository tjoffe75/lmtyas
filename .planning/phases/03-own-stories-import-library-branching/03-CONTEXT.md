# Phase 3: Own Stories: Import, Library & Branching - Context

**Gathered:** 2026-11-20
**Status:** Ready for planning

<domain>
## Phase Boundary

The teller pastes marked-up text into an import window and sees a live preview. They save it as their own story, which is stored account-wide and can be re-opened to fix the text. They browse a library window that lists both their own stories and the bundled ones, and start any story from it. Branching stories can be told: at a choice point the prompter shows labelled options, the teller picks one, and playback continues on that branch. Going Back past a choice returns to the choice point.

Requirements: IMP-01, IMP-02, IMP-03, IMP-04, LIB-01, BRANCH-01, BRANCH-02, BRANCH-03.

Not in this phase: filters, search, "pick for me" and duplicate-to-customize (LIB-02..04, Phase 4); bundled lore stories (Phase 4); custom look (Phase 4.1); the line-by-line in-game editor and metadata editor (EDIT-01/02, v1.x); sharing and export strings (SHARE-*, later).

</domain>

<decisions>
## Implementation Decisions

### Import markup syntax (IMP-01, IMP-02)
- **D-01:** **One non-empty text line = one story line.** Blank lines are ignored. Lines over 255 bytes are kept as one authored line. They are split into extra rows at load time (Phase 2 D-21) and get a preview warning.
- **D-02:** **Say** is the default kind for unmarked lines. Explicit `/s ...` and `say: ...` are also accepted, and the marker is stripped. They act as an escape hatch for lines starting with `*`, `#`, `/`, `?`, `->` or `@`.
- **D-03:** **Emote** lines accept `*text*`, `/e text` and `/me text`. Markers are stripped. Stored text has no name or asterisks (Phase 1 D-02).
- **D-04:** **Note** lines start with `#`. The marker is stripped. They are teller-only and never sent. Note: `##` is used inside `@background` only (D-17), so the parser must handle that context.
- **D-05:** **Anim** lines are a line containing only a whitelisted slash token, for example `/bow`, `/talk` or `/kneel`, matched case-insensitively against the Phase 1 D-07 whitelist of 12 tokens.
- **D-06:** **Any other slash line** (`/dance`, `/y Hello`, `/flex`, ...) is a **preview error** with a clear message, for example `/dance is not a storyteller animation`. It is never imported as say text.
- **D-07:** **Branch syntax: sections plus option arrows.**
  - `@name` on its own line starts a section, which becomes a node. Lines before the first `@name` belong to an implicit start section, so linear stories need no headers.
  - `? prompt text` starts a choice point. The prompt is teller-only and never sent. It is followed by **2–9** option lines of the form `-> Label @section`.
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
- **D-08:** **Validation severity:**
  - **Errors** (they block Save): an option or goto pointing at a missing section, unknown slash commands, a choice with fewer than 2 or more than 9 options, a story with no sendable line, duplicate section names, and anything over the size cap (D-20).
  - **Warnings** (Save is allowed): unreachable sections, branches that end without rejoining, and over-255-byte lines (which are auto-split).

### Choosing at a branch (BRANCH-01..03)
- **D-09:** When the cursor reaches a choice, the prompt appears as a teller-only row in the scrolling list. Below it is **one clickable row per option, numbered 1–N**. Send next is disabled or inert until an option is picked, and the status line says so.
- **D-10:** **Picking is pure navigation.** Nothing is sent. The cursor moves to the first sendable line of the chosen section. Notes are skipped as in Phase 2 D-07.
- **D-11:** There are **9 new keybinds, "Choose option 1" to "Choose option 9"**, with no default keys (Phase 1 D-22). They go under the lmtyas Key Bindings header, and the owner will bind them to numpad 1–9. Each one picks that option if a choice is active and otherwise does nothing.
- **D-12:** **The list shows the walked path only.** It shows lines already told, then the choice, and after a pick the chosen branch's rows are appended. Unchosen branches are never shown, so a branching story reads like one linear story.
- **D-13:** **Back across a choice** (Prev from the first sendable line of a branch) returns to the choice point with **the pick cleared**. The options are shown again, and the abandoned branch's rows are removed from the list. This applies to BRANCH-03. Restart clears all picks.
- **D-14:** **Resume restores the path of picks.** The per-character resume record stores the sequence of picks along with the position, so after `/reload` the teller is on the same branch at the same line. If the story changed and a saved pick no longer resolves, apply the Phase 2 D-19 fallback (`Story changed — starting from the beginning`), or remap if the planner finds a safe way.

### Import window and preview (IMP-01, IMP-03, IMP-04)
- **D-15:** The import window is a **side-by-side layout**: a multi-line paste box on the left and the parsed preview list on the right, with kind badges, byte warnings and per-line errors or warnings. It has a title field and a summary line (`1 error, 0 warnings`) with Cancel and Save. The window is movable and resizable, like the prompter.
- **D-16:** The **preview updates live, debounced** about 0.3 s after typing or pasting stops. A timer is fine here because nothing is sent.
- **D-17:** The **background sheet is supported via markup** for own stories. An `@background` section holds `## Heading` lines that each start a sheet section, and the text lines after a heading form its body. The result maps to the Phase 2 D-14 `background` shape and goes through the existing validator.
- **D-18:** **Save rules:** errors block Save and warnings are allowed (D-08). Title is required.
- **D-19:** **The raw source text is stored with each own story.** "Edit text" in the library reopens the import window pre-filled with it, and Save replaces the story. Resume uses the D-14/Phase 2 D-19 change handling. This is text re-import, not the line editor (EDIT-01 stays v1.x).
- **D-20:** **Saving under an existing own-story title** asks **Replace** or **Save as new**. Save as new suffixes the title, for example `Title (2)`. Own stories use their own id namespace (for example `u:<id>`) separate from bundled `b:` ids, so they never clash with bundled stories.

### Library browser (LIB-01)
- **D-21:** The library is **its own movable window**, opened from a **Library** button on the prompter and from `/lmtyas library`. It has a ScrollBox list with an **Import...** button and two groups: **Your stories** and **Bundled**. There is room for Phase 4 filters and search. Reference layout:
  ```
  +-- Story Library ------------------- x +
  | [Import...]                           |
  | -- Your stories --------------------- |
  | The Drowned Bell   34 lines  branch   |
  | Fox Tale           12 lines           |
  | -- Bundled ------------------------- |
  | Embers and Roads   12 lines  starter  |
  |              [Edit text] [Delete] [Tell]|
  +---------------------------------------+
  ```
- **D-22:** Each row shows **title, line count, a branching tag, and progress** (for example `line 12`, shown only if the story has been started). Phase 4 adds zone, faction and tone.
- **D-23:** **Tell** loads the story into the prompter. If another story is mid-telling, a confirmation appears first (`Switch story? You're on line 12 of Embers and Roads.`). **Positions are remembered per story, per character**, so returning to a story resumes it. This extends the single Phase 2 resume record into a per-story map.
- **D-24:** **Actions:** own stories offer **Tell, Edit text and Delete**. Delete is confirmed, and rename happens through Edit text. Bundled stories offer **Tell** only (duplicate is LIB-04, Phase 4). Deleting the story that is currently loaded falls back to the default starter story.
- **D-25:** **Own stories are account-wide** in `LMTYAS_DB`. Reading positions stay per character in `LMTYAS_CharDB` (Phase 2 D-18).

### Claude's Discretion
- The import size cap (for example a few hundred lines or about 50 KB per story), with a clear error when it is exceeded.
- Whether branching needs a schema bump or fits schema 1 (the node graph already exists). Any SavedVariables shape changes must load old data defensively.
- The exact choice and goto representation in node data (for example `node.choice = { prompt, options = { {label, target} } }`, `node.next = "section"`) and how the validator walks the graph (all nodes, not just start).
- How split rows, the walked path and the fingerprint interact. The fingerprint should cover all nodes.
- Library and import window sizes, sort order within groups (suggested: own stories by last modified, bundled by title), and the confirm-dialog mechanism. The style stays plain Blizzard-default per Phase 2 specifics.
- Whether Send next on an active choice shows a status message or a brief flash of the option rows.
- Parser edge cases: trailing whitespace, Windows line endings, `*` inside say text, empty `@section`, and a stray `->` outside a choice.

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Prior phase contracts
- `.planning/phases/02-full-teleprompter/02-CONTEXT.md` — D-01..D-21 (list, note auto-pass, edit overrides, background shape D-14, resume and fingerprint D-18/19, splitting D-21), still in force
- `.planning/phases/01-probe-first-campfire-line/01-CONTEXT.md` — emote storage and display (D-01..D-03), anim whitelist and friendly names (D-07/08), keybinds without defaults (D-22), build and zip rules (D-19/20)
- `.planning/phases/01-probe-first-campfire-line/01-PROBE-REPORT.md` §Send Design Contract — one press = one action, which choice picks must respect (they send nothing)
- `.planning/phases/01-probe-first-campfire-line/01-UI-SPEC.md` — visual and copy baseline for the new windows
- `.planning/phases/02-full-teleprompter/02-PATTERNS.md` — established code patterns from Phase 2

### Project-level
- `.planning/PROJECT.md`, `.planning/REQUIREMENTS.md` (IMP-01..04, LIB-01, BRANCH-01..03), `.planning/ROADMAP.md` §Phase 3
- `.planning/research/STACK.md`, `.planning/research/ARCHITECTURE.md`, `.planning/research/PITFALLS.md`
- `CLAUDE.md` — no libraries, ScrollBox/DataProvider, MenuUtil, SavedVariables only in ADDON_LOADED, no timers in the send path, 255-byte limit

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `Story.lua`: `Validate` (start node only, so it must walk all nodes and choices), `Sanitize`, `Split`, `Fingerprint` (start-node lines, so it must cover the graph), `validateBackground`, `ANIM_TOKENS`/`ANIM_NAMES` (the import anim whitelist), `Register` into `ns.Library`, and `LinearLines` (to be replaced by a walked-path builder).
- `Player.lua`: playlist cursor with `NextSendable`/`PrevSendable`, `JumpTo`, `Skip`, `Prev`, `Restart`, overrides, pending-echo rollback, `saveResume`/`Resume` with fingerprint remap, and `Load(storyId)`. It needs choice state, a pick path, a per-story resume map and branch-aware Prev.
- `UI.lua`: ScrollBox prompter list with row phases and badges. It needs choice-prompt and option row types and a Library button.
- `UI_Sheet.lua`: docked background panel. It works for own stories as is, once `background` is populated.
- `UI_Window.lua`: resizable and persisted window geometry helper, reusable for the Library and Import windows.
- `DB.lua`: per-feature subtables (`ui`, `minimap`) with defensive init. Add an own-stories table (for example `stories`) and a per-story positions map in `LMTYAS_CharDB`.
- `Entry.lua`: slash commands and global binding handlers. Add `library` and `import` subcommands and `LMTYAS_ChooseOption(n)` handlers.
- `tests/wowstub.lua`, `tests/*_spec.lua`, `tools/luatest.py`: offline test harness. The parser and graph validator are pure Lua and well suited to thorough unit tests.

### Established Patterns
- `local _, ns = ...`, the `ns.Events` bus, and `ns.RegisterEvent`.
- Sending happens synchronously in the binding or OnClick handler. Choice picks never send.
- SavedVariables are untrusted. Validate every own story on load with `Story.Validate`, and skip and report invalid ones without crashing.
- The UI layer is driven by events, so Phase 4.1 can restyle without touching the engine.

### Integration Points
- `Bindings.xml` (9 choose-option binds under the existing header), `lmtyas.toc` (new files such as `Import.lua`, `UI_Library.lua`, `UI_Import.lua`), `tools/build.py` (include new files), and `Stories/Starter.lua` (unchanged). `Dev/TestStories.lua` can gain a branching test story.

</code_context>

<specifics>
## Specific Ideas

- The import syntax should feel natural to WoW RP players: `*emote*`, `/e`, `/me` and `/bow` work the way they would in chat.
- A branching story should read like one linear story in the prompter. The teller sees only the path they actually told.
- The owner plans to bind the choose-option keys to numpad 1–9.
- Function first, look later: plain Blizzard-default style. Phase 4.1 restyles all windows.

</specifics>

<deferred>
## Deferred Ideas

- Hover tooltip previewing a branch's first lines before picking (considered and not chosen; could be a later polish).
- An option that sends a line when picked (a "say on pick" option, not chosen; picks stay pure navigation).
- A line-by-line in-game editor (EDIT-01/02, v1.x). Phase 3 only offers text re-import.
- Filters, search, "pick for me" and duplicate bundled to own (Phase 4, LIB-02..04).

</deferred>

---

*Phase: 03-own-stories-import-library-branching*
*Context gathered: 2026-11-20*
