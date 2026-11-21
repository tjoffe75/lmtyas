# Phase 4: Bundled Lore Library - Context

**Gathered:** 2026-11-21
**Status:** Ready for planning

<domain>
## Phase Boundary

lmtyas ships at least 8 original, sourced Warcraft lore retellings, told in first person by a storyteller at the fire. Bundled stories adapt lightly to the teller's race, or faction as a fallback. The Library window gains metadata, search, dropdown filters, "Group by" grouping, a "suits my character" filter and group, "pick for me", and Duplicate (a bundled story becomes an editable own story). Own stories get the same metadata through new fields in the import window, so filtering and grouping work for them as well.

Requirements: VOICE-02, CONT-01, CONT-02, CONT-03, CONT-04, LIB-02, LIB-03, LIB-04.

Not in this phase: race/faction variant markup in the import syntax (deferred), zone-aware suggestions and Forever uiMapIDs (ZONE-01, v1.x), the in-game line editor (EDIT-01/02), sharing, and the custom look (Phase 4.1; the style stays plain Blizzard-default).

</domain>

<decisions>
## Implementation Decisions

### Storyteller voice and race adaptation (VOICE-02)
- **D-01:** The narrator is a **generic, faction-neutral wanderer** speaking in first person to listeners at a fire. The wanderer learned these tales on the road. There is no named recurring persona and no per-story NPC narrator.
- **D-02:** **Light race flavor:** some lines in a bundled story have **race-specific variants**, so the teller's character can tell the tale as their own (for example a dwarf: "my kin in Ironforge told me...", a tauren: "the elders at Thunder Bluff say..."). Most lines are shared. Stories are not rewritten per race, and the narrator does not claim to have witnessed events.
- **D-03:** **Resolution order per variant line: race → faction (Alliance/Horde) → neutral base text.** The race comes from `UnitRace("player")`, or from the "Tell as" override (D-05). Every variant line must have a neutral base, so a story always resolves.
- **D-04:** The prompter shows and sends the **resolved** text. The walked path, fingerprint, resume and split rules from Phases 2–3 must behave consistently with the resolved lines. The planner decides whether the fingerprint covers the base text or the resolved text. A "Tell as" change must not silently corrupt resume.
- **D-05:** The Library gets a **"Tell as" setting**: `Auto (my race)` / each playable race / `Neutral`. It is used for RP characters whose lore race differs from their game race, and for testing without switching characters. The planner decides whether it is per character or account-wide (suggested: per character).
- **D-06:** Variants are **bundled-only** in this phase. The import markup gets no variant syntax (deferred).

### Roster and writing (CONT-01..04)
- **D-07:** The roster is the **roadmap 8**: Stalvan, Stonemasons/Defias, Hogger, Karazhan/Medivh, Hakkar, Mu'sha & An'she, Grom & Cenarius, Naralex. Each has 15–40 sendable lines and a background sheet (Names / Places / Facts / If asked... / Sources), following the starter-story shape.
- **D-08:** **2–3 stories branch** (CONT-04). Good candidates are Stalvan (which version of the truth) and Hogger. Claude picks the final ones.
- **D-09:** **Claude researches and drafts; the owner reviews, revises and approves each story** before it ships. The owner is credited as the author (`meta.author = "tjoffe75"`, CONT-03). Every draft cites Warcraft Wiki / Wowpedia pages and contains **no verbatim Blizzard or wiki text** (wiki text is CC BY-SA). The phase needs an explicit content-review step that confirms this (success criterion 5), with an owner approval checkpoint per story or per batch.

### Metadata model (CONT-02)
- **D-10:** Each story's metadata includes: title, zones (display names; no uiMapIDs this phase), faction (the story's **home side**: Alliance / Horde / Neutral), tone, free tags, author, sources, and a "suits" field (races and/or factions the tale fits) for D-17. Length is computed, not authored.
- **D-11:** **Tone comes from a short fixed list** (for example eerie, tragic, heroic, humorous, mythic; Claude finalises it) and drives the Tone dropdown. **Free tags** (ghost, love, dragon...) are searchable. The import window offers the same tone list.
- **D-12:** **Length is shown as lines plus estimated minutes**, for example `28 lines (~6 min)`, estimated from the line count. Branching stories show the range from the shortest to the longest path.
- **D-13:** **Own stories get metadata too.** The import window gets **fields next to the title**: Zone, Tone (from the fixed list), Faction/suits, and Tags. The values are stored with the own story, and Edit text reopens them. Old own stories without metadata load fine and appear as "Unspecified" or "Any".

### Library: search, filters, grouping, pick (LIB-02, LIB-03)
- **D-14:** The top of the Library window has a **search box** (matching title and tags) plus **three dropdowns: Zone ▾, Tone ▾, Faction ▾** (MenuUtil), and a **Clear** button. These apply to **all stories, own and bundled**. This replaces the earlier bundled-only idea, now that own stories have metadata (D-13). Reference layout:
  ```
  +-- Story Library -------------------------- x +
  | [Search........] [Zone▾][Tone▾][Faction▾]    |
  | [Import...] [Pick for me] [Group by▾] [Clear]|
  | [x] Only stories for my race/faction         |
  | -- For you (Dwarf) ------------------------- |
  | ...                                          |
  | -- Your stories / Bundled / <zone> ... ----- |
  | The Widow's Lament  28  Duskwood  branch     |
  |----------------------------------------------|
  | The Widow's Lament                           |
  | Duskwood · Alliance · tragic, ghost          |
  | 28 lines (~6 min) · by tjoffe75              |
  | Suits: Human, Alliance                       |
  |   [Duplicate] [Background]   [Edit][Del][Tell]|
  +----------------------------------------------+
  ```
- **D-15:** A **"Group by" selector** offers Source (Your stories / Bundled, the default and the Phase 3 behaviour), Zone, Tone and Faction.
- **D-16:** **"Suits my character" has two parts:** a checkbox `Only stories for my race/faction` and a **top group "For you (<Race>)"** above the normal groups. Both use the race from D-03/D-05 ("Tell as" applies). A story suits the teller if its `suits` field lists their race or faction. A story with no `suits` field, or a Neutral one, is treated as suiting everyone; the planner confirms the exact rule. In the For-you group, stories that suit the teller do not also appear again further down (Claude's discretion).
- **D-17:** **"Pick for me"** picks a random story from the **currently filtered** set, **selects it and scrolls to it**. The teller reads the details and presses Tell. Pressing Pick again picks another story, avoiding an immediate repeat where possible.
- **D-18:** **Filter, search and grouping state lasts for the session only.** It resets on `/reload`. "Tell as" is a setting and does persist.

### Metadata display (CONT-02)
- **D-19:** Each row stays short: title, length, zone, and tags (branch, started/progress, from Phase 3 D-22). Below the list, a **detail panel** shows the selected story: zones · faction · tone/tags, length (~min) · author, Suits, and a short summary. It also holds the action buttons (Duplicate, Background, plus Phase 3's Edit text / Delete / Tell where they apply).
- **D-20:** **Sources live in the background sheet's "Sources" section**: page names plus URLs, copyable through the existing selectable sheet. The detail panel only shows a count (`Sources: 3`). The Background button in the detail panel opens the sheet for the selected story without loading it, or loads it, as the planner decides. It must not disturb a story in progress.

### Duplicate to customize (LIB-04)
- **D-21:** Bundled stories stay **read-only** (no Edit text or Delete). **Duplicate** converts the bundled story into **Phase 3 import markup** (sections, `?`/`->` choices, `@background`), saves it as a new own story titled `Title (copy)` (with the Phase 3 D-20 suffix rules on a clash), and **opens the import window with it** right away.
- **D-22:** Race variants are **frozen to the current race/"Tell as" resolution** in the copy, so the text is exactly what this teller would have said.
- **D-23:** **Everything carries over:** lines, branches, background sheet and metadata (filled into the D-13 fields). Sources stay inside the copied background sheet. The serializer must round-trip: duplicate, then parse, must give an equivalent story, and this should be unit-tested.

### Claude's Discretion
- The bundled-story data shape for variant lines (for example `{ kind="say", text="...", variants = { Dwarf="...", Horde="..." } }`), and the race token set (client race file names vs localized names). It must load through `Story.Validate` defensively and stay on schema 1 if possible.
- The final tone list, the minutes-per-line estimate, and the summary field (`meta.summary`) wording.
- Which 2–3 stories branch, the story titles, and the batching of drafts for owner review.
- The exact "suits" rule for stories with no field, de-duplication between the For-you group and the others, and the empty-state copy when filters match nothing.
- Library window size growth to fit the filter bar and detail panel (the Phase 3 window is resizable).
- Whether "Tell as" also lives in the prompter or only in the library.

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Prior phase contracts
- `.planning/phases/03-own-stories-import-library-branching/03-CONTEXT.md`: import markup D-01..D-08 (the serializer target for Duplicate), choice UI D-09..D-14, import window D-15..D-20, library D-21..D-25
- `.planning/phases/02-full-teleprompter/02-CONTEXT.md`: background shape D-14, selectable sheet D-15, resume/fingerprint D-18/D-19, splitting D-21
- `.planning/phases/01-probe-first-campfire-line/01-CONTEXT.md`: emote storage (D-01..D-03), anim whitelist (D-07/D-08)
- `.planning/phases/01-probe-first-campfire-line/01-UI-SPEC.md`: visual and copy baseline
- `.planning/phases/03-own-stories-import-library-branching/03-PATTERNS.md`, `.planning/phases/02-full-teleprompter/02-PATTERNS.md`: established code patterns

### Project-level
- `.planning/PROJECT.md`, `.planning/REQUIREMENTS.md` (VOICE-02, CONT-01..04, LIB-02..04), `.planning/ROADMAP.md` §Phase 4 (candidate topics, success criteria)
- `.planning/research/PITFALLS.md` (licensing / verbatim text), `.planning/research/STACK.md`, `.planning/research/ARCHITECTURE.md`
- `CLAUDE.md`: no libraries, MenuUtil for dropdowns, ScrollBox/DataProvider, SavedVariables only in ADDON_LOADED, 255-byte limit, bundled text must be original

### Lore sources (research)
- Warcraft Wiki (warcraft.wiki.gg) and Wowpedia pages for each roster topic. Use them for facts only; never copy their text (CC BY-SA).

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `Stories/Starter.lua`: the bundled-story shape (`ns.Story.Register`, `b:` id, `meta`, `background`, `nodes`). New stories follow it, likely one file per story under `Stories/`.
- `Story.lua`: `Validate` (whole-graph walk), `Fingerprint`, `LinearLines`/walked-path builder, `ANIM_TOKENS`. Extend it for variant lines and metadata validation.
- `Parse.lua`: the Phase 3 markup parser, which is the round-trip partner for the Duplicate serializer (a new `Serialize` / to-markup function).
- `Own.lua`: the own-story store (`u:` ids, source text, title-clash rules). Add metadata fields.
- `UI_Library.lua`: `BuildElements` (grouped elements), row text, Tell/Edit/Delete, StaticPopups. Extend it with the filter bar, Group by, For-you group, detail panel, Pick, Duplicate and Tell as.
- `UI_Import.lua`: the import window. Add the metadata fields and the pre-fill path for Duplicate.
- `UI_Sheet.lua`: the background panel, which shows the Sources section.
- `DB.lua`: add the "Tell as" setting (per character, in `LMTYAS_CharDB`).
- `tests/*_spec.lua` + `tests/wowstub.lua`: unit tests for variant resolution, filtering/grouping, the serializer round-trip, and validation of every bundled story.

### Established Patterns
- `local _, ns = ...`, the `ns.Events` bus, and a UI layer driven by events (keep the engine untouched by 4.1 restyling).
- SavedVariables are untrusted: validate on load, skip and report.
- Copy strings live in `ns.Copy`.

### Integration Points
- `lmtyas.toc` and `tools/build.py` need the new `Stories/*.lua` files. A test should check that every bundled story validates and has 15–40 sendable lines, a background, and sources.

</code_context>

<specifics>
## Specific Ideas

- The owner's core wish: "the addon should see what race I am and let me tell stories from that". Race awareness drives both the text (D-02) and the library (D-16).
- Imported stories should be **sorted and grouped, not just a list** (D-13..D-15).
- The owner uses numpad keys for test binds (memory) and installs from a fresh dev zip, so give the exact zip path at UAT.

</specifics>

<deferred>
## Deferred Ideas

- Race/faction variant markup in the import syntax (for example `[dwarf] ...`), so own stories can adapt too.
- Eyewitness versions per race ("I was there"), which were considered and rejected as too much text for v1.
- Extra roster topics beyond the 8 (Morgan's Plot, Uldum/Titans, Theradras...).
- Persisting filter and search state across sessions.
- Zone-aware suggestions with Forever uiMapIDs (ZONE-01, v1.x).

</deferred>

---

*Phase: 04-bundled-lore-library*
*Context gathered: 2026-11-21*
