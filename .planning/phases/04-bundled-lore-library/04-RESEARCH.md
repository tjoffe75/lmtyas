# Phase 4: Bundled Lore Library - Research

**Researched:** 2026-11-21
**Domain:** Lua addon (WoW Forever, Interface 16001): story data model extension (race variants + metadata), library UI (search/filter/group/pick/duplicate), Story-to-markup serializer, original lore content, verbatim-text review tooling.
**Confidence:** HIGH for code integration and UI APIs (read the real code, checked Gethe/wow-ui-source `forever` branch); MEDIUM for Forever race tokens (Skyborne token unknown); MEDIUM for lore facts (wiki extracts, facts only).

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- **D-01:** The narrator is a generic, faction-neutral wanderer speaking in first person to listeners at a fire. The wanderer learned these tales on the road. No named recurring persona and no per-story NPC narrator.
- **D-02:** Light race flavor: some lines in a bundled story have race-specific variants, so the teller's character can tell the tale as their own (dwarf: "my kin in Ironforge told me...", tauren: "the elders at Thunder Bluff say..."). Most lines are shared. Stories are not rewritten per race, and the narrator does not claim to have witnessed events.
- **D-03:** Resolution order per variant line: race -> faction (Alliance/Horde) -> neutral base text. Race comes from `UnitRace("player")`, or from the "Tell as" override (D-05). Every variant line must have a neutral base, so a story always resolves.
- **D-04:** The prompter shows and sends the resolved text. Walked path, fingerprint, resume and split rules from Phases 2-3 must behave consistently with the resolved lines. Planner decides whether the fingerprint covers base or resolved text. A "Tell as" change must not silently corrupt resume.
- **D-05:** The Library gets a "Tell as" setting: `Auto (my race)` / each playable race / `Neutral`. For RP characters whose lore race differs from game race, and for testing. Planner decides per character or account-wide (suggested: per character).
- **D-06:** Variants are bundled-only this phase. Import markup gets no variant syntax (deferred).
- **D-07:** Roster is the roadmap 8: Stalvan, Stonemasons/Defias, Hogger, Karazhan/Medivh, Hakkar, Mu'sha & An'she, Grom & Cenarius, Naralex. Each has 15-40 sendable lines and a background sheet (Names / Places / Facts / If asked... / Sources), following the starter-story shape.
- **D-08:** 2-3 stories branch (CONT-04). Good candidates: Stalvan (which version of the truth) and Hogger. Claude picks the final ones.
- **D-09:** Claude researches and drafts; the owner reviews, revises and approves each story before it ships. Owner is credited as author (`meta.author = "tjoffe75"`, CONT-03). Every draft cites Warcraft Wiki / Wowpedia pages and contains no verbatim Blizzard or wiki text (CC BY-SA). Needs an explicit content-review step (success criterion 5) with an owner approval checkpoint per story or per batch.
- **D-10:** Metadata: title, zones (display names, no uiMapIDs), faction (home side: Alliance / Horde / Neutral), tone, free tags, author, sources, a "suits" field (races and/or factions) for D-16. Length is computed, not authored.
- **D-11:** Tone from a short fixed list (e.g. eerie, tragic, heroic, humorous, mythic; Claude finalises) driving the Tone dropdown. Free tags are searchable. The import window offers the same tone list.
- **D-12:** Length shown as lines plus estimated minutes, e.g. `28 lines (~6 min)`. Branching stories show the range shortest to longest path.
- **D-13:** Own stories get metadata too: import window gets fields next to the title: Zone, Tone (fixed list), Faction/suits, Tags. Stored with the own story; Edit text reopens them. Old own stories without metadata load fine and show as "Unspecified" / "Any".
- **D-14:** Library top: search box (title and tags) + three dropdowns Zone / Tone / Faction (MenuUtil) + Clear button. Apply to all stories, own and bundled.
- **D-15:** "Group by" selector: Source (Your stories / Bundled, default = Phase 3 behaviour), Zone, Tone, Faction.
- **D-16:** "Suits my character": checkbox `Only stories for my race/faction` and a top group "For you (<Race>)". Both use the race from D-03/D-05. A story suits the teller if its `suits` lists their race or faction. No `suits` or Neutral = suits everyone; planner confirms the exact rule. Stories in For-you need not repeat below (discretion).
- **D-17:** "Pick for me" picks a random story from the currently filtered set, selects it and scrolls to it. Press again picks another, avoiding an immediate repeat where possible.
- **D-18:** Filter/search/grouping state lasts for the session only. "Tell as" persists.
- **D-19:** Rows stay short: title, length, zone, tags (branch, progress). Detail panel below the list shows the selected story and holds the action buttons (Duplicate, Background, plus Edit text / Delete / Tell where they apply).
- **D-20:** Sources live in the background sheet's "Sources" section (page names + URLs). Detail panel shows only a count (`Sources: 3`). The Background button in the detail panel must not disturb a story in progress.
- **D-21:** Bundled stories read-only. Duplicate converts to Phase 3 import markup, saves as new own story `Title (copy)` (Phase 3 D-20 suffix rules on a clash), and opens the import window with it.
- **D-22:** Race variants frozen to the current race / "Tell as" resolution in the copy.
- **D-23:** Everything carries over: lines, branches, background, metadata (into D-13 fields). Serializer must round-trip; unit-tested.

### Claude's Discretion
- Bundled-story data shape for variant lines and the race token set (client race file names vs localized). Must load through `Story.Validate` defensively; stay on schema 1 if possible.
- Final tone list, minutes-per-line estimate, summary field (`meta.summary`) wording.
- Which 2-3 stories branch, titles, batching of drafts for owner review.
- Exact "suits" rule for no-field stories, de-dup between For-you and others, empty-state copy.
- Library window size growth for the filter bar and detail panel.
- Whether "Tell as" also lives in the prompter or only in the library.

### Deferred Ideas (OUT OF SCOPE)
- Race/faction variant markup in the import syntax.
- Eyewitness versions per race.
- Extra roster topics beyond the 8.
- Persisting filter/search state across sessions.
- Zone-aware suggestions with Forever uiMapIDs (ZONE-01, v1.x).
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| VOICE-02 | Bundled stories adapt to the teller's race/faction | Section "Variant lines + Voice module"; race tokens table; resolution via `Story.Walk(story, picks, ctx)` |
| CONT-01 | >=8 bundled original retellings, 15-40 lines | Roster fact sheets; length validation test (per-path sendable count) |
| CONT-02 | Metadata: title, zones, faction, tone, length, author, sources, background | `meta` schema; `Story.ValidateMeta`; `Story.PathRange`; Sources section convention |
| CONT-03 | Author credit (human editor) + wiki sources | `meta.author = "tjoffe75"`; Sources section test |
| CONT-04 | At least one branching story | Branch candidates per topic; existing graph engine already supports it |
| LIB-02 | Filter/search by title, zone, tone/tag, faction; pick for me | Pure `Catalog` module + MenuUtil dropdowns + SearchBoxTemplate |
| LIB-03 | (suits/for-you and grouping per D-14..D-18) | `Catalog.Group`, `Catalog.Suits` |
| LIB-04 | Bundled read-only; duplicate to customize | `Parse.Serialize` + `Own.Save(..., meta)` + `Import:Open(newId)` |
</phase_requirements>

## Summary

The engine from Phases 1-3 already supports everything this phase needs structurally: a node graph with choices, a background sheet, the `Register`/`Validate` pipeline, a ScrollBox library and an import window. Phase 4 is therefore mostly (a) three small, pure-Lua extensions (variant resolution, metadata validation/catalog logic, a story-to-markup serializer), (b) UI growth in two existing windows, and (c) eight pieces of original writing with a review pipeline. Code was read directly: `Story.lua` (477 lines), `Parse.lua`, `Own.lua`, `UI_Library.lua`, `UI_Import.lua`, `UI_Sheet.lua`, `Player.lua`, `DB.lua`, `tools/build.py`, `tools/luatest.py`. The test baseline is 21 specs, 0 failures (run with `.venv/Scripts/python tools/luatest.py`).

The one structural risk is resume consistency (D-04). It is solved cheaply by one invariant: **a variant line may never change the number of playlist rows.** Enforce `#variant <= 255` bytes (and base `<= 255`), same `kind`, say/emote only. Then every resolution of a story produces an identical row structure, the fingerprint can stay on base text, and a "Tell as" change cannot move or invalidate a saved index.

Content is the long pole, not code. The eight topics all have usable Warcraft Wiki pages (verified to exist), all but Karazhan's raid are Classic-era relevant, and Forever is Classic-era content with 9 playable races (verified: Human, Dwarf, Night Elf, Gnome, Orc, Undead, Tauren, Troll, plus the new neutral Skyborne). Plan the work as: infrastructure -> UI -> content batches, each batch gated by a verbatim check and an owner approval checkpoint.

**Primary recommendation:** Add `Voice.lua` (race/faction context + resolve), `Catalog.lua` (pure metadata/filter/group/suits/pick, no frames), `Parse.Serialize`, extend `Story.Validate` for `variants` and `meta`, add one file per story under `Stories/`, then grow `UI_Library.lua`/`UI_Import.lua`; add `tools/check_verbatim.py` and `tools/export_stories.py` for review.

## Architectural Responsibility Map

(WoW addon: tiers mapped to the addon's layers.)

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Variant resolution (race -> faction -> base) | Data/engine (`Voice.lua`, `Story.Walk`) | Player (`loadStory`) | Must produce resolved rows before the cursor exists, so resume/split see final text |
| Metadata validation | Data (`Story.Validate` / `ValidateMeta`) | Own.lua (record shape) | SavedVariables are untrusted; one validator for bundled and own |
| Search / filter / group / suits / pick | Pure logic (`Catalog.lua`) | UI_Library (rendering only) | Testable offline under lupa with no frames |
| Filter bar, dropdowns, detail panel | UI (`UI_Library.lua`) | - | Only place that touches MenuUtil/frames |
| Tell-as setting storage | DB (`LMTYAS_CharDB.tellAs`) | Voice (validate on read) | Per-character, validated in `DB:Init` |
| Duplicate / serializer | Data (`Parse.Serialize`) | Own.Save, Import:Open | Inverse of `Parse.Run`; round-trip tested |
| Own-story metadata fields | UI_Import (fields) | Own.lua (store), Parse.ToStory (attach) | Record gains `meta`; source text unchanged |
| Content review | Dev tooling (`tools/*.py`) | Owner checkpoint | Offline script, never shipped |

## Standard Stack

No new runtime dependencies. This phase is plain Lua 5.1 + FrameXML, per CLAUDE.md. [VERIFIED: CLAUDE.md]

### Core
| Library / API | Version | Purpose | Why |
|---|---|---|---|
| `MenuUtil` / `DropdownButton` + `WowStyle1DropdownTemplate` | Forever 1.60.1 | Zone/Tone/Faction/Group-by/Tell-as dropdowns | Present on the `forever` branch of wow-ui-source [VERIFIED: github.com/Gethe/wow-ui-source `Blizzard_Menu/Classic/MenuTemplates.xml` line 3 defines `WowStyle1DropdownTemplate`; `MenuUtil.lua` defines `CreateRadio`, `CreateCheckbox`, `CreateButton`, `CreateTitle`, `CreateDivider`, `CreateSearchEntry`; `DropdownButton.lua` defines `SetupMenu`, `GenerateMenu`] |
| `SearchBoxTemplate` | Forever 1.60.1 | Search box | Defined in `Blizzard_SharedXML/Shared/InputBox/InputBoxTemplates.xml` on the `forever` branch [VERIFIED: same repo/branch] |
| `ScrollBox` (`ScrollToElementDataIndex`) | Forever | Scroll to picked story | Already used by `UI.lua` and stubbed in `tests/wowstub.lua` |
| Lupa 5.1 + `tests/wowstub.lua` | existing `.venv` | Offline tests | 21 specs green today [VERIFIED: ran `tools/luatest.py`] |

### Supporting (dev tooling, not shipped)
| Tool | Purpose | Note |
|---|---|---|
| Python 3.11 stdlib (`urllib`, `json`, `re`) | `tools/check_verbatim.py`, `tools/export_stories.py` | `build.py` is already stdlib-only; keep that rule |
| MediaWiki API on warcraft.wiki.gg (`api.php?action=query&prop=extracts&explaintext=1` and `index.php?title=X&action=raw`) | Fetch source text for the n-gram check | [VERIFIED: both returned content in this session with a plain User-Agent] |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|---|---|---|
| `WowStyle1DropdownTemplate` (DropdownButton) | `MenuUtil.CreateContextMenu` from a plain button | Context menu has no "current value" text on the button; the dropdown template shows the selection (`SetDefaultText`, `SetSelectionText`). Use the dropdown. Fallback if the template is missing at runtime: plain `UIPanelButtonTemplate` + `MenuUtil.CreateContextMenu` |
| New `Catalog.lua` | Logic inside `UI_Library.lua` | The current UI file mixes data and frames; Catalog keeps filter/group/pick unit-testable |

**Installation:** none.

## Package Legitimacy Audit

No external packages are installed by this phase (plain Lua, Python stdlib). **Packages removed / flagged:** none. slopcheck not needed.

## Architecture Patterns

### System Architecture Diagram

```
Stories/*.lua (one per tale) --Story.Register--> Story.Validate (+variants, +meta)
                                                      |
                                                      v
                                              ns.Library[id]  <--- Own.RegisterAll (record.source + record.meta -> Parse.ToStory)
                                                      |
        LMTYAS_CharDB.tellAs --> Voice.Context() -----+--------------------------+
        UnitRace/UnitFactionGroup                     |                          |
                                                      v                          v
                          Catalog (pure): Entries -> Filter -> Group -> Pick     Player.loadStory(story)
                                      ^                  |                         |
          session state {q,zone,tone,faction,group,mine} |                         v
                                                         v                 Story.Walk(story, picks, ctx)  -> rows (resolved text)
                                                 UI_Library (rows, dropdowns,       |
                                                 detail panel, buttons)             v
                                                         |                 prompter sends row.text (unchanged path)
              Duplicate -> Parse.Serialize(story, ctx) -> Own.Save(UniqueTitle(t.." (copy)"), src, nil, meta)
                                                         -> Import:Open(newId) (pre-fills title/body/meta fields)
Review (dev only): export_stories.py -> JSON/MD -> check_verbatim.py (fetch wiki text, n-gram overlap) -> owner approves batch
```

### Recommended Project Structure
```
Voice.lua              # race/faction tables, Voice.Context(), Voice.Resolve(line, ctx), SetTellAs/GetTellAs
Catalog.lua            # pure: Entry(story), Zones(), Filter(), Group(), Suits(), Pick(), LengthText()
Story.lua              # + variants validation, + ValidateMeta, + PathRange, Walk(story, picks, ctx)
Parse.lua              # + Parse.Serialize(story, ctx)
Own.lua                # + record.meta, Save(title, source, replaceId, meta)
UI_Library.lua         # filter bar, detail panel, Pick, Duplicate, Tell as
UI_Import.lua          # metadata fields + prefill
Stories/Starter.lua    # unchanged
Stories/Stalvan.lua ... # 8 files (b:stalvan etc.)
tools/export_stories.py, tools/check_verbatim.py, tools/verbatim_sources.json
tests/voice_spec.lua, catalog_spec.lua, serialize_spec.lua, bundled_spec.lua
```
TOC order: `Core, DB, Story, Parse, Voice, Catalog, Stories\*.lua, Own, ...` (Voice/Catalog before stories and UI; `Voice` must not read SavedVariables at file scope). `tools/build.py` and `luatest.py` both read the TOC, so adding TOC lines is the only build change. [VERIFIED: read both files]

### Pattern 1: Variant lines (data shape) and Voice resolution
**What:** Keep `text` as the neutral base (so every existing consumer, `Stats`, `Fingerprint`, `DisplayText`, old `Validate`, still works) and add an optional `variants` map on say/emote lines.
```lua
{ kind = "say", text = "My grandmother in Thunder Bluff never told it twice.",   -- neutral base
  variants = { Tauren = "...", Horde = "...", Dwarf = "...", Alliance = "..." } }
```
- Keys are client race tokens (`UnitRace` second return) or `"Alliance"`/`"Horde"`. They cannot collide.
- Resolution (D-03): `variants[raceToken] or variants[factionGroup] or line.text`.
- `Voice.Context()` returns `{ race = token|nil, faction = "Alliance"|"Horde"|nil }`:
  - Setting `auto`: `select(2, UnitRace("player"))`, `UnitFactionGroup("player")` (Neutral/nil -> no faction).
  - Setting a race token: race = token; faction = `RACE_FACTION[token]`, and for Skyborne (both factions) the player's own `UnitFactionGroup`.
  - Setting `neutral`: `{}` (base text only).
- Apply it in one place: `Story.Walk(story, picks, ctx)` and `Story.BuildPlaylist(story, ctx)` pass `ctx` into `appendLineRows`, which picks the text via `Voice.Resolve`. `Player.loadStory` passes `ns.Voice.Context()`. Nothing downstream (Sender, UI, echo matching) changes, because they consume `rows`.
- Context is read at **load** time, not per press, so a story never changes voice mid-telling.

**Fingerprint decision (D-04):** keep `Story.Fingerprint`/`GraphFingerprint` on **base** text and ignore `variants`. Existing saved fingerprints and the "linear one-node keeps Phase 2 value" rule stay valid. Safety rests on the row-count invariant: validation forces every variant (and every bundled base) to be `<= 255` bytes, say/emote only, so `Split` never fires and every resolution yields the same row count and kinds. Then `restore()` takes the `r.fp == storyFp and isStop(rows[i])` branch and the saved index is correct whichever voice is active. (`Player.lua` lines 216-219.) Edge: only when an addon update changes a story *and* the Tell-as setting differs does the content remap in `restore` (it compares `row.text`) fall through; the result is the existing "updated/changed" notice, not corruption. Accept it.

**Tell-as change at runtime:** write `LMTYAS_CharDB.tellAs`, then `Player.Reload()` **only if** `not Player.IsMidStory()` (Reload resets session overrides and pending echo bookkeeping via `loadStory`). Mid-story, defer to the next `Load`, and say so in the setting's tooltip. `L:Tell` for the already-loaded story id just shows the prompter today; that is fine because mid-story is deliberately not re-resolved.

**Race token set [VERIFIED: warcraft.wiki.gg API_UnitRace table]:** `Human, Orc, Dwarf, NightElf, Scourge (Undead), Tauren, Gnome, Troll`. Forever races [VERIFIED: warcraft.wiki.gg/wiki/WoW_Forever; method.gg]: Alliance: Dwarf, Gnome, Human, Night Elf; Horde: Orc, Tauren, Troll, Undead; both: **Skyborne**. The Skyborne clientFileName is **not documented** anywhere I could reach (UnitRace page lists race IDs 95/96 as `Skyborne`, "current as of 11.0.2" so possibly a placeholder). Treat `"Skyborne"` as `[ASSUMED]`; the owner must confirm in-game with `/dump UnitRace("player")` and the table must degrade gracefully: unknown token -> faction -> base. Do not hard-fail on unknown tokens; store the "Tell as" setting as one of `auto | neutral | <token in Voice.RACES>` and fall back to `auto` when invalid. Use a static English display-name table (Scourge -> "Undead", NightElf -> "Night Elf"); for `auto` show the localized first return of `UnitRace` in the "For you (<Race>)" header.

### Pattern 2: Metadata model
```lua
meta = {
  author = "tjoffe75", lang = "en",
  summary = "One or two sentences (<=200 bytes).",
  zones = { "Duskwood" },            -- display names; zones[1] is the grouping zone
  faction = "Alliance",              -- Alliance | Horde | Neutral
  tone = "eerie",                    -- one of Story.TONES
  tags = { "ghost", "murder" },      -- free, lowercased on compare
  suits = { "Human", "Alliance" },   -- race tokens and/or faction names; absent/empty = everyone
}
```
- Add `Story.TONES = { "eerie", "tragic", "heroic", "humorous", "mythic" }` (recommended final list) and `Story.FACTIONS = { "Alliance", "Horde", "Neutral" }`.
- `Story.ValidateMeta(meta, errors)` called from `Validate` when `story.meta` is a table: type checks, `tone` in list (or nil), `faction` in list (or nil), arrays <= 8 items (zones 4, tags 8, suits 6), each string 1..40 bytes with no `|` or control bytes, `summary` <= 200 bytes; **suits entries must be a known race token or Alliance/Horde**. Failures are errors (a bundled story with bad meta must not register; own-story meta is sanitized on load, see below).
- Existing `meta` users: `starter = true`, `own = true`, `lang = "sv"` in Dev stories. Unknown keys are ignored, so nothing breaks. Dev stories and the starter have no zones/tone: they appear as "Unspecified". Give the starter `tone = "mythic"`/no zones? Recommended: leave it unspecified so it demonstrates the empty state.
- **Length (D-12), computed:** `Story.Stats(story).sendable` (says + emotes + anims, which is exactly what the row already shows as "lines" and what costs one press). Minutes: `max(1, floor(lines * 13 / 60 + 0.5))` reproduces the CONTEXT example (28 lines -> ~6 min). Add `Story.PathRange(story)` returning `min, max` sendable counts over start-to-terminal walks: iterative DFS with an on-stack set (choice loops are legal, cycle edges skipped) and an expansion cap of about 5000, falling back to `Stats.sendable` for both bounds when the cap trips (own stories can have 100 nodes). Display `"%d-%d lines (~%d-%d min)"` when min ~= max.
- **CONT-01 definition for the test:** for every bundled lore story, `15 <= pathMin` and `pathMax <= 40` sendable lines. For branching stories the total across all nodes can exceed 40; the per-path rule is the meaningful one. (Planner: confirm with owner that "15-40 lines" means per telling.)

### Pattern 3: Own-story metadata
- `Own.Save(title, source, replaceId, meta)`; the record gets `meta = { zone=, tone=, faction=, tags= }` (flat, from the import fields; keep `zones`/`suits` derived). `validShape` stays strict on old fields; a new `sanitizeMeta(record.meta)` returns a clean table or nil, never an error, so old and tampered records load. `Parse.ToStory(record)` attaches `story.meta = { own = true, zones = {zone}, tone, faction, tags, suits = faction-based }` after sanitizing; `buildStory` currently hardcodes `meta = { own = true }` (Parse.lua line 18).
- Suggested simplification for D-13 "Faction/suits": a single Faction dropdown in the import window (Any / Alliance / Horde / Neutral) sets `faction` and `suits = { faction }` for Alliance/Horde; races are not offered in the import UI. State this to the owner as a planner decision.
- `Own.List()` currently returns `{id, title, modified, broken}`; `Catalog` should read from `ns.Library[id].meta`, so no change there.

### Pattern 4: Catalog (pure functions)
```lua
Catalog.Entry(id, story, ctx)         -> { id, title, own, zones, zone1, tone, faction, tags, suits, stats, range, position, broken, branching }
Catalog.Filter(entries, state, ctx)   -- state = { q, zone, tone, faction, mine }
Catalog.Group(entries, groupBy, ctx)  -- -> ordered list of { header=, items={...} }
Catalog.Suits(entry, ctx)             -> boolean
Catalog.Pick(entries, lastId, rng)    -> id | nil   (rng injectable for tests)
Catalog.Zones(entries)                -> sorted unique zone list for the dropdown
```
Rules to adopt (planner may adjust, but these are consistent with D-14..D-17):
- **Search:** case-insensitive plain-find (`string.find(hay, q, 1, true)`; never pattern) over `title .. " " .. table.concat(tags, " ")`. Trim the query; empty = no filter. Cap query length (e.g. 60 bytes).
- **Zone filter:** matches if the story's zones contain it (any). **Grouping by Zone** uses `zones[1]` only, so a story never shows twice (note this in Copy).
- **Faction filter:** exact `meta.faction`; stories without it count as "Unspecified" (an extra dropdown entry), Neutral is its own value.
- **Suits(entry):** explicit non-empty `suits` -> true iff it contains the context race token or faction. Empty/absent `suits` -> true (suits everyone). Faction == Neutral with no `suits` -> true.
- **"Only stories for my race/faction"** checkbox -> `Suits`. **"For you (<Race>)" group** -> only stories whose `suits` is **explicit** and matches (otherwise every unspecified story would land there); those stories are removed from the normal groups below it. Under "Tell as: Neutral" the For-you group is hidden and the checkbox keeps only suits-everyone stories.
- **Pick:** candidates = filtered entries excluding broken stories; if more than one, exclude `lastId`; `math.random(#c)`. After picking set `L.selectedId`, then `Refresh()` and `L.list:ScrollToElementDataIndex(index)` (guarded, since the element list contains headers). **Pitfall:** headers are elements too, so look up the index of the element whose `id` matches.
- **Empty state:** when the filter result is empty show one hint element, e.g. "No stories match. Press Clear."; Pick is disabled.
- Filter/group state lives in `L.state` (module table), reset only by `/reload`; do not touch SavedVariables (D-18). `Group by Source` must reproduce today's output exactly (Your stories, hint when none, Bundled) so the existing `library_spec` keeps meaning.

### Pattern 5: UI wiring (verified APIs)
```lua
-- Dropdown (Source: Blizzard_Menu/11_0_0_MenuImplementationGuide.lua on the forever branch)
local dd = CreateFrame("DropdownButton", nil, frame, "WowStyle1DropdownTemplate")
dd:SetDefaultText("Zone")
dd:SetupMenu(function(_, root)
  root:CreateRadio("Any zone", function() return L.state.zone == nil end, function() L.state.zone = nil; L:Refresh() end)
  for _, z in ipairs(Catalog.Zones(L.entries)) do
    root:CreateRadio(z, function() return L.state.zone == z end, function() L.state.zone = z; L:Refresh() end)
  end
end)
-- after state changes from outside the menu (Clear button): dd:GenerateMenu()
```
- "My race/faction" checkbox: a plain `UICheckButtonTemplate` (or `root:CreateCheckbox` inside a "Filters" dropdown). The reference layout puts a standalone checkbox row; use `UICheckButtonTemplate`.
- Search box: `CreateFrame("EditBox", nil, frame, "SearchBoxTemplate")`, `SetAutoFocus(false)`, `OnTextChanged` -> set `L.state.q`, **debounce not needed** (the list is tiny; do not use C_Timer here).
- The menu generator must rebuild the Zone list each time it opens (zones come from own stories too). `SetupMenu` re-runs the generator on open, so just read the current catalog inside it.
- The window grows: `defaultW 560, defaultH 560, minW 480, minH 420`. `Window.Setup`/`restoreGeometry` clamp saved sizes to min, so users with a saved 440x460 size get bumped to the new minimum (verify `clampSize` handles `store.w < minW`; line 60 shows it clamps with `d.minW`).
- List region: anchor below the filter rows (3 rows of 24px + 8px gaps = about 100px) and above a detail panel of about 110px; the existing Tell/Delete/Edit buttons move into the detail panel's button row. Row extents stay `ROW_H = 20`; add a `groupBy`-aware header and keep headers non-selectable (existing `row.storyId == nil` for headers).
- **Tell as** dropdown lives in the Library (recommended: Library only; it is a setting, not a per-press control). Items: `Auto (my race: <localized>)`, each race in `Voice.RACES` order, `Neutral`.
- **Detail panel text** is FontStrings fed only sanitized strings (`Story.Sanitize`); never use the text as a format string (existing convention: `Copy.xxx:format(sanitized)`).
- **Background from the detail panel (D-20):** do not call `Player:Load` (that would disturb a story in progress). Options for the planner, recommended: a second read-only presentation of the existing selectable text, i.e. reuse `Sheet.Format(story.background)` in a small popup/EditBox window owned by the library (or a `Sheet:ShowFor(storyId)` that renders a story without loading it and docks to the Library frame). `UI_Sheet.lua` is currently coupled to the prompter frame (`parent = ns.UI.frame`, `CURSOR_CHANGED` re-render), so the simplest safe design is a second sheet instance docked to the Library. Whichever is chosen, `Sheet.renderedId` must not be clobbered for the prompter's story.

### Pattern 6: Serializer (`Parse.Serialize(story, ctx) -> source text`)
Inverse of `Parse.Run`. Grammar facts verified from `Parse.lua`:
- `main` is the implicit start section: emit its lines first with **no** header; then `@name` sections in `SortedNodeNames` order, skipping `main`.
- say: `say: <text>` is always safe (handled before every other prefix, case-insensitive `^say:`). To keep copies readable emit the bare text when the first byte is not one of `/ * # @ ? -` and the text does not match `^[Ss][Aa][Yy]:`; otherwise prefix `say: `.
- emote: `/e <text>` (text is stored without the character name; matched before plain say). note: `# <text>`. anim: `/<token:lower()>` (e.g. `/bow`).
- choice: `? <prompt>` then one `-> <label> @<target>` per option. goto: `-> @<target>`. A node has either, never both; lines must come before them.
- background: `@background`, then for each section `## <heading>` and the body lines. **Round-trip hazards (must be validated at test time for bundled stories, and handled in the serializer):** (1) a body line starting with `@` would be parsed as a section header; (2) a body line starting with `##` becomes a heading; (3) `Parse` drops blank lines, so bodies must not rely on blank lines; (4) each body line is trimmed. Bundled-story test: no background line starts with `@` or `##`, none blank, none with leading/trailing space.
- Section names: Parse lowercases and accepts `[%w_%-]+`; bundled node names must already be lowercase in that class (test). Labels and prompts must not contain `@` (the option pattern is `^%->%s*(.-)%s*@([%w_%-]+)$`); test it.
- Resolved text: call `Voice.Resolve(line, ctx)` per say/emote line (D-22).
- Size: serialized bundled stories are far below `MAX_SOURCE_BYTES = 32768`; `Own.Save` re-runs `Parse.Run` and rejects errors, so a serializer bug fails loudly, not silently.
- **Round-trip test (D-23):** for every bundled story and every context in `{neutral, Alliance-only, Horde-only, each race}`: `src = Serialize(story, ctx)`; `res = Parse.Run(src)` has 0 errors; `rebuilt = Parse.ToStory({id=..., title=..., source=src, modified=0})`; deep-compare `rebuilt.nodes`/`background` with `Resolve(story, ctx)`'s nodes (kind, text, token, choice prompt/labels/targets, next) and compare `Story.Walk` row text lists for every pick sequence of a branching story. Add a hand-built adversarial story: says that start with `/`, `*`, `#`, `@`, `?`, `->`, `say:`; emote with leading punctuation; choice loop; goto chain.
- `Duplicate` flow: `Own.Save(Own.UniqueTitle(title .. " (copy)"), src, nil, metaFromStory)`; on failure show the first error in the status/print (e.g. the 100-story cap message); on success `Import:Open(newId)`. `UniqueTitle` already trims to `TITLE_MAX` and appends ` (2)`. Bundled titles must be <= 52 bytes so `" (copy)"` fits. Fire `LIBRARY_CHANGED` is already done by `Own.Save`.
- Metadata -> import fields: story.meta.zones[1], tone, faction, tags joined by `, `. The copied source already contains Sources inside `@background`.

### Anti-Patterns to Avoid
- **Per-press race resolution or `C_Timer` anywhere on the send path.** Resolve at load only; nothing in this phase touches `Sender`.
- **Variants longer than 255 bytes or on non-say/emote lines.** Breaks the row-count invariant and the resume guarantee.
- **Using `pairs()` order for output** (groups, zones, serializer sections). Always sort; `Story.SortedNodeNames` exists.
- **Reading `LMTYAS_CharDB.tellAs` at file scope.** Read in `Voice.Context()` through `ns.DB.charDb` (set in `DB:Init`), validate there.
- **Putting `|` in any bundled text** (FontString escape). `Validate` already rejects it; wiki titles with apostrophes are fine.
- **Treating `WOW_PROJECT_ID` as a Forever check** (CLAUDE.md). Not needed here.
- **Copying wiki sentences into the background "Facts" section.** The Facts/Names/Places sections are the highest verbatim-risk area because they are terse and fact-like; they are covered by the n-gram check.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---|---|---|---|
| Dropdowns | Custom frame popup menus | `DropdownButton` + `WowStyle1DropdownTemplate` + `SetupMenu` | Verified present on the forever branch; handles keyboard/focus/close-on-click-away |
| Search box clear "x" / placeholder | Custom EditBox art | `SearchBoxTemplate` (`InputBoxInstructionsTemplate` base) | Standard behavior |
| Virtual list | Manual row frames | Existing ScrollBox + `CreateDataProvider` | Already in `UI_Library` |
| Story import grammar | A second markup | `Parse.Run` as the single source of truth; the serializer targets it | Round-trip test keeps them aligned |
| Variant fallback chain | Per-call-site `if race ... elseif` | One `Voice.Resolve` | One tested rule (D-03) |
| Text sanitizing | Ad-hoc gsubs | `Story.Sanitize` | Existing, used everywhere |
| Fetching wiki text for review | Scraping HTML | MediaWiki `api.php` plaintext / `action=raw` | Verified working, stable, no HTML parsing |

**Key insight:** every hard behavior already exists as a tested primitive (`Walk`, `Validate`, `Parse.Run`, `Own.Save`, `UniqueTitle`, the ScrollBox list). Phase 4 should add thin, pure layers and reuse them; the only new engine concept is `variants`, and it is neutralized by the row-count invariant.

## Runtime State Inventory

Not a rename/refactor phase. For completeness of data migration: **Stored data:** existing `LMTYAS_DB.stories` records have no `meta`; they must load unchanged ("Unspecified"/"Any") because `validShape` does not require it. `LMTYAS_CharDB.positions/resume` records are keyed by story id and fingerprint; the starter and Dev stories are untouched, new bundled ids are new keys. No live services, OS registrations or secrets are involved. **Build artifacts:** `dist/*.zip` is stale after adding TOC lines; rebuild with `python tools/build.py --dev` for UAT (owner installs the `-dev` zip; give the exact path, per memory).

## Common Pitfalls

### Pitfall 1: A variant changes the row count
**What goes wrong:** a long variant splits into two rows; saved `index` points one row off for the other race, resume lands on the wrong line.
**Why:** `Split` only triggers over 255 bytes; variants are authored independently of the base.
**Avoid:** Validate every variant `#<=255` and every bundled base `#<=255`; test that `#Walk(story, {}, ctx).rows` is equal for all contexts.
**Warning sign:** `bundled_spec` row-count-per-context assertion fails.

### Pitfall 2: Background body lines starting with `@` or `##`
**What goes wrong:** the duplicate (or any re-import) turns a URL/heading line into a section header and fails to parse.
**Avoid:** author rule + test (see Pattern 6). Sources lines start with the page title, not `@`.

### Pitfall 3: Duplicate loses blank lines / structure in the background
**Avoid:** no blank lines in bundled background text; separate sections with headings only.

### Pitfall 4: Group-by-Zone duplicates or drops stories
**Avoid:** group on `zones[1]`; stories with no zone go to "Unspecified"; assert in `catalog_spec` that the union of all groups equals the filtered set with no repeats (including with For-you de-dup).

### Pitfall 5: Pick selects a header or a hidden row
**Avoid:** pick from entries, then map to an element index by `id`; refresh before scrolling; guard `ScrollToElementDataIndex`.

### Pitfall 6: Tell-as change mid-story resets session overrides
**Why:** `Player.Reload` -> `loadStory` clears overrides/pending.
**Avoid:** reload only when not mid-story; otherwise defer (Pattern 1).

### Pitfall 7: Bundled stories mutate or edit-through
**Avoid:** Edit/Delete are already gated on `Own.IsOwnId`; keep it. Add a test: Edit/Delete buttons disabled for `b:*` ids, and Duplicate enabled only for registered stories. Do not hand out the `ns.Library` table to edit.

### Pitfall 8: Sensitive source material in Stalvan
The wiki backstory has a tutor's unwanted fixation on a young student ending in a massacre. For a roleplay campfire audience, retell the mystery (letters, rumours, a ring, the manor) and the tragedy of a lonely man consumed by grudge, not the fixation itself. Recommend the owner confirm the tone limits at the first checkpoint. (Assumed to be the owner's call.)

### Pitfall 9: Stubs missing for new API
`tests/wowstub.lua` has no `UnitRace`, `UnitFactionGroup`, `MenuUtil`. Add `UnitRace` returning `(localized, token, id)` and `UnitFactionGroup` (both settable through `WowStub.state`) and keep UI dropdown code thin enough that tests exercise `Catalog`/`Voice`, not menus. `CreateFrame("DropdownButton"...)` already works against the generic frame mock (unknown methods are no-ops).

### Pitfall 10: Existing tests encode the old Library shape
`tests/library_spec.lua` (287 lines) asserts `els[1].header == groupOwn`, `els[3].header == groupBundled`, and the starter in the bundled group; adding 8 bundled stories and changing `BuildElements` will touch it. Keep `BuildElements()` returning the same shape for `groupBy = "source"` with no filters, and extend rather than rewrite.

## Code Examples

### Variant-aware row text (Story.lua)
```lua
-- in appendLineRows(rows, node, name, ctx): replace `line.text or ""`
local text = ns.Voice and ns.Voice.Resolve(line, ctx) or line.text
local parts = Story.Split(text or "", Story.MAX_BYTES)
```

### Validate variants (Story.lua, inside validateLines)
```lua
if line.variants ~= nil then
  if line.kind ~= "say" and line.kind ~= "emote" then
    errors[#errors + 1] = where .. "variants only allowed on say/emote lines"
  elseif type(line.variants) ~= "table" then
    errors[#errors + 1] = where .. "variants must be a table"
  else
    for key, v in pairs(line.variants) do
      if not ns.Voice.IsVariantKey(key) then
        errors[#errors + 1] = where .. "unknown variant key " .. Story.Sanitize(tostring(key))
      elseif badText(v, Story.MAX_BYTES) then   -- 1..255 bytes, no '|' or control bytes
        errors[#errors + 1] = where .. "variant " .. key .. " must be 1-255 bytes without '|' or control bytes"
      end
    end
  end
end
```
(`Voice` must load before `Story.Validate` runs; `Story.lua` loads before `Voice.lua` in the TOC, so reference `ns.Voice` lazily inside the function, which is already true at Register time because stories load after Voice. Put `Voice.lua` before the `Stories\` lines.)

### Serializer core (Parse.lua)
```lua
function Parse.Serialize(story, ctx)
  local out, S = {}, ns.Story
  local function emitNode(name, node)
    for _, line in ipairs(node.lines) do
      local text = line.kind ~= "anim" and ns.Voice.Resolve(line, ctx) or nil
      if line.kind == "say" then
        local needsPrefix = text:find("^[/*#@?%-]") or text:lower():find("^say:")
        out[#out + 1] = (needsPrefix and "say: " or "") .. text
      elseif line.kind == "emote" then out[#out + 1] = "/e " .. text
      elseif line.kind == "note" then out[#out + 1] = "# " .. line.text
      else out[#out + 1] = "/" .. line.token:lower() end
    end
    if node.choice then
      out[#out + 1] = "? " .. node.choice.prompt
      for _, o in ipairs(node.choice.options) do out[#out + 1] = "-> " .. o.label .. " @" .. o.target end
    elseif node.next then out[#out + 1] = "-> @" .. node.next end
  end
  emitNode("main", story.nodes[story.start])   -- bundled stories use start = "main"
  for _, name in ipairs(S.SortedNodeNames(story)) do
    if name ~= story.start then out[#out + 1] = "@" .. name; emitNode(name, story.nodes[name]) end
  end
  if story.background then
    out[#out + 1] = "@background"
    for _, sec in ipairs(story.background) do
      out[#out + 1] = "## " .. sec.heading
      out[#out + 1] = sec.text   -- multi-line text joins with \n; Parse re-splits and trims
    end
  end
  return table.concat(out, "\n")
end
```
Note: `story.start` is always `"main"` for both bundled and parsed stories (`buildStory` hardcodes it); assert it in the bundled test. A `main` node that is empty but has a choice is legal.

### Voice
```lua
Voice.RACES = { "Human", "Dwarf", "NightElf", "Gnome", "Orc", "Scourge", "Tauren", "Troll", "Skyborne" }  -- Skyborne token ASSUMED
Voice.RACE_FACTION = { Human="Alliance", Dwarf="Alliance", NightElf="Alliance", Gnome="Alliance",
                       Orc="Horde", Scourge="Horde", Tauren="Horde", Troll="Horde" }  -- Skyborne: player's faction
function Voice.IsVariantKey(k) return Voice.RACE_SET[k] or k == "Alliance" or k == "Horde" end
function Voice.Resolve(line, ctx)
  local v = line.variants
  if type(v) == "table" and ctx then
    return v[ctx.race or false] or v[ctx.faction or false] or line.text
  end
  return line.text
end
```

### Estimated minutes
```lua
function Catalog.Minutes(lines) return math.max(1, math.floor(lines * 13 / 60 + 0.5)) end  -- 28 -> 6
```

### Verbatim check core (tools/check_verbatim.py, stdlib)
```python
def grams(text, n=6):
    w = re.findall(r"[a-z0-9']+", text.lower())
    return {" ".join(w[i:i+n]) for i in range(len(w) - n + 1)}
# FAIL if any 6-gram of a story text (base, every variant, background Facts/If asked) appears in any source;
# also report the longest shared word run. Sources: pages listed in each story's Sources section plus
# tools/verbatim_sources.json extras (quest pages, parent pages). Fetch via
#   https://warcraft.wiki.gg/api.php?action=query&prop=extracts&explaintext=1&redirects=1&format=json&titles=<T>
# with a generic User-Agent; cache under tools/.cache/ (add to .gitignore); never commit fetched text.
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|---|---|---|---|
| `UIDropDownMenu` / LibUIDropDownMenu | `DropdownButton` + `MenuUtil` generators | 11.0.0 | Use `WowStyle1DropdownTemplate`; per CLAUDE.md |
| `FauxScrollFrame` | ScrollBox + DataProvider | 10.0 | Already used |
| Localized race name checks | `clientFileName` tokens | long-standing | Use tokens; never compare localized names |

**Deprecated/outdated:** `DoEmote`, global `SendChatMessage`, `InterfaceOptions_AddCategory` (CLAUDE.md); none are needed here.

## Lore Fact Sheets (facts only; paraphrase, never copy wiki prose)

Source base: `https://warcraft.wiki.gg/wiki/<Page>` (Wowpedia's content now lives at warcraft.wiki.gg, `[ASSUMED]` from the wiki's own search results; cite warcraft.wiki.gg URLs and, if the owner wants "Wowpedia", name it in text only). All pages below were confirmed to exist via the wiki API; fact bullets are my own summaries of the fetched extracts. All Forever display zones are plain names (no map IDs).

Suggested tones are proposals. Per-story Forever relevance: Forever is Classic-era content, so retellings should lean on Classic-era places and quests, not later-expansion events. Each draft should keep to 24-32 sendable lines and include 3-6 variant lines.

### 1. Stalvan (Duskwood) — suggested tone: eerie; faction Alliance; zones: Duskwood (also Westfall, Elwynn Forest, Stormwind); suits: Human, Alliance. BRANCH (recommended).
- Pages: `Stalvan_Mistmantle`, `Madame_Eva`, `Manor_Mistmantle`, `The_Legend_of_Stalvan`, `Gryan_Stoutmantle` (extra context optional).
- Facts: undead human at Manor Mistmantle northeast of Darkshire. Came from Silverpine Forest (studied under Crillian), lived in Stormwind, became headmaster of the Moonbrook schoolhouse and tutor for the Flintridge family. A pupil named Tilloa and her intended husband were killed with an axe, probably her family too; the wiki says the exact events are unclear. He withdrew to the manor, was consumed by grief and rage, and became undead by unknown means. Madame Eva (Darkshire) sensed danger to her granddaughter and sent adventurers; clues are scattered over Moonbrook, Goldshire (Lion's Pride Inn), Stormwind, Eastvale Logging Camp (Marshal Haggard), ending at the manor. Classic: 13-part quest thread, levels around 28-35, ends by killing him and returning the Mistmantle Family Ring to Madame Eva. Reaper axe item may be his weapon (speculative).
- Branch idea (fits the "unclear" gap in the lore): the teller asks listeners which version of the night they want: the one told in Moonbrook, or the one found in the letters; two to three short paths that converge on the manor. Keep both versions marked as the wanderer's rumours.
- Care: see Pitfall 8 (avoid the fixation detail; focus on the mystery and the grudge).

### 2. The Stonemasons and the Defias Brotherhood — tone: tragic; faction Alliance; zones: Westfall, Stormwind City, Elwynn Forest; suits: Human, Dwarf, Alliance. (Dwarf variants fit: stonecutter kinship.)
- Pages: `Defias_Brotherhood`, `Stonemasons_Guild`, `Edwin_VanCleef`, `Deadmines`, `Gryan_Stoutmantle`.
- Facts: the Stonemasons Guild (Guildmaster Edwin VanCleef) rebuilt Stormwind after the Second War (also built Nethergarde Keep in the Blasted Lands); Stormwind's nobles refused to pay, citing debts; a riot, the accidental death of Queen Tiffin Wrynn, and exile of the workers by King Varian [per wiki]; the exiles settled in Westfall and turned to banditry as the Defias Brotherhood, based in the Deadmines beneath Moonbrook; they built the Juggernaut warship; Gryan Stoutmantle (Sentinel Hill) sent adventurers; VanCleef was killed in the Deadmines; red bandanas are their mark. Later: daughter Vanessa. Keep to Classic-era events.
- Branch candidate: none required.

### 3. Hogger — tone: humorous; faction Alliance; zones: Elwynn Forest; suits: Human, Alliance (or Neutral). BRANCH (recommended; playful choices).
- Pages: `Hogger`, `Marshal_Dughan`, `Defias_Brotherhood` (they armed the gnolls per the wiki).
- Facts: gnoll chieftain of the Riverpaw pack on Hogger Hill, southwestern Elwynn Forest; a classic first elite for new Alliance players, level 11 elite in Classic; Stormwind marshals post a bounty (proof is a Huge Gnoll Claw, turned in to Marshal Dughan in Goldshire); the Riverpaw raid farms and villages; players who underestimated him died quickly; community "unbeatable boss"/"Hogger raid" memes (this is out-of-world humor; keep the wanderer in-voice: "they say he has never been beaten the same way twice").
- Branch idea: the audience votes how the farmers' lad meets the gnoll: brave, clever, or runs; all converge on Marshal Dughan.

### 4. Medivh and Karazhan — tone: tragic (or eerie); faction Neutral; zones: Deadwind Pass (Karazhan tower), Stormwind (court); suits: Human, Alliance, Scourge (Undead; the tower is haunted). Forever caveat: the Karazhan raid is Burning Crusade content; the tower and Deadwind Pass are Classic-era landmarks. `[ASSUMED]` that the tower stands visible in Forever's Deadwind Pass; tell the story as a legend about "the tower on the hill", and have the owner confirm in-game.
- Pages: `Medivh`, `Karazhan`, `Deadwind_Pass`, `Khadgar`, `Anduin_Lothar`.
- Facts: Medivh, last Guardian of Tirisfal, son of Aegwynn and Nielas Aran, possessed by Sargeras's spirit from before birth; helped open the Dark Portal for Gul'dan's Horde; killed in the First War (Khadgar ran him through with Lothar's blade, per wiki; the Karazhan page also names Garona); buried in Deadwind Pass; his tower Karazhan sealed itself after his death and is haunted; Moroes was his steward. Medivh's later return belongs to Warcraft III era events: leave out or treat as legend.
- Branch candidate: none required.

### 5. Hakkar the Soulflayer — tone: eerie; faction Neutral; zones: Stranglethorn Vale (Zul'Gurub), Swamp of Sorrows (Temple of Atal'Hakkar); suits: Troll, Horde, Alliance (any). Troll race variants fit strongly.
- Pages: `Hakkar_the_Soulflayer`, `Zul'Gurub`, `Temple_of_Atal'Hakkar`, `Atal'ai_tribe`, `Gurubashi_Empire`.
- Facts: Hakkar is the blood loa of the Gurubashi; they bargained with him then rebelled when his demand for sacrifice grew; the Gurubashi and Zandalari defeated him long ago; Zul'Gurub was his stronghold; exiled Atal'ai priests built the temple in the Swamp of Sorrows to bring him back; Ysera destroyed the temple, and the Atal'ai (and Emerald Nightmare-corrupted green dragons) returned to it; Jammal'an the Prophet led the Atal'ai belief that Hakkar would grant immortality; the "Corrupted Blood" plague is a famous Classic-era moment (an out-of-world incident, handle only as folk legend "a sickness that walked out of the jungle"). Classic keeps the original storyline.
- Branch candidate: none required.

### 6. Mu'sha and An'she — tone: mythic; faction Horde; zones: Mulgore (tauren homeland); suits: Tauren, Horde.
- Pages: `An'she` (page exists), `Elune` (the title `Mu'sha` redirects here), `Earth_Mother`, `Mulgore`.
- Facts: in tauren myth An'she is the sun (right eye of the Earth Mother) and Mu'sha the moon (twin sister; Mu'sha is Elune under another name per the wiki); the Earth Mother shaped the world as a sanctuary to bear her children away from the Old Ones' corruption; the twins grew close to the elements (An'she with fire and mountains, Mu'sha with water and wind) and made weapons to spar; later, corruption spread among the tauren, the twins went to its source, An'she was gravely wounded and kept alive by Mu'sha's light, the Earth Mother sacrificed herself to hold the shadows, and the twins took their stations in the sky. Keep this a myth told by a wanderer who heard it from Tauren elders; the Tauren variant lines are the natural showcase.
- Branch candidate: none required.

### 7. Grom and Cenarius (Ashenvale) — tone: tragic or heroic; faction Neutral; zones: Ashenvale; suits: Orc, Horde, NightElf, Alliance (both sides' views).
- Pages: `Cenarius`, `Grommash_Hellscream` (`Grom_Hellscream` redirects), `Mannoroth`, `Ashenvale`, `Warsong_clan`.
- Facts: after Thrall's orcs reached Kalimdor, Grom Hellscream and the Warsong clan felled Ashenvale timber and killed night elves who objected; Cenarius, believing them Legion scouts, attacked with night elves and treants; he overpowered them until trolls found a fountain tainted with Mannoroth's blood and the clan drank despite Thrall's warnings; the fel blood restored their old connection and they killed Cenarius; Mannoroth then enslaved Grom's clan and the night elves hardened against the Horde. (Grom later redeems himself in Warcraft III; keep Classic-era framing, optional one-line coda.) The wiki says the fountain's exact location is not named: do not invent one.
- Branch idea (optional third branch): the listeners choose whose account to hear first, the orcs' or the night elves'.

### 8. Naralex and the Wailing Caverns — tone: tragic or eerie; faction Neutral; zones: The Barrens (Northern/Southern, Wailing Caverns); suits: NightElf, Tauren, any. 
- Pages: `Naralex`, `Wailing_Caverns`, `Druids_of_the_Fang`, `Emerald_Nightmare`, `Barrens`.
- Facts: Naralex, a night elf druid, found the caverns (named for the wind and steam howls); he wanted to link the underground waters to the Emerald Dream and make the Barrens green again; he and loyal disciples settled to meditate and the Emerald Nightmare overwhelmed him; asleep and unable to wake he channeled the Nightmare into the caverns, corrupting water, animals (deviate forms) and most disciples, who became the Druids of the Fang; named figures include Anacondra, Pythas, Cobrahn and Serpentis, Verdan the Everliving and Mutanus the Devourer; quest content is open to both factions; added in patch 1.1.0 (2004).
- Branch candidate: none required.

**Branching plan:** Stalvan, Hogger, plus optionally Grom & Cenarius (three branching stories gives margin against "2-3"). Choices use the existing grammar (`? prompt`, `-> label @section`, rejoin via `-> @section`); `Validate` warns when terminals do not rejoin, so converge or accept the warning (warnings do not block Register).

**Race variant authoring guide:** use race tokens where the lore fits (Tauren/Mu'sha, Troll/Hakkar, Dwarf/Stonemasons, NightElf/Cenarius and Naralex, Human/Stalvan, Scourge/Karazhan), and `Alliance`/`Horde` faction lines for broad coverage (the Gnome, Orc and Skyborne cases fall to faction or base). 3-6 variant lines per story, each a single line with a neutral base that still reads well alone. The narrator never claims to have witnessed events (D-02); lines are "my kin told me", "the elders say".

**Estimated narrative sizes:** 24-32 sendable lines x about 80-140 bytes: about 3 KB per story, about 25 KB for eight plus background; negligible for load time.

## Content Review Approach (success criterion 5)

1. **Export for humans:** `python tools/export_stories.py --md` loads the TOC Lua files under lupa (reuse `toc_lua_files` from `luatest.py`), then writes `.planning/phases/04-bundled-lore-library/drafts/<id>.md` listing every line (kind, base text, variants), background, meta, and path lengths. This is what the owner reads and edits against.
2. **Automated n-gram check:** `python tools/check_verbatim.py [--story b:stalvan]` for each story fetches the pages named in its Sources section plus extras from `tools/verbatim_sources.json` (quest pages, sibling pages), strips to words, builds 6-grams, and reports: (a) FAIL for any shared 6-gram in any base text, variant or background line other than the Sources section; (b) WARN for shared 4-grams that are not just proper nouns (list for manual look); (c) the longest common word run. Exit non-zero on FAIL. Keep a small allowlist for unavoidable proper-noun runs (e.g. "Manor Mistmantle northeast of Darkshire" style names). It needs network, so it is a dev/review gate, **not** part of `luatest.py`.
3. **Static always-on tests (offline, in `bundled_spec.lua`):** for every bundled lore story: schema ok; start == "main"; 15-40 sendable per path; every say/emote <= 255 bytes and every variant too; has `background` with headings in the order Names, Places, Facts, If asked..., Sources; Sources section has at least one `warcraft.wiki.gg/wiki/` URL; `meta.author == "tjoffe75"`, tone in `Story.TONES`, zones non-empty, faction set, `summary` present, `suits` valid; no `@`/`##`/blank background lines; node names lowercase; every variant has a base; each story has at least one variant line (VOICE-02); at least one bundled story has `choice` (CONT-04); at least 8 `b:` lore stories plus starter.
4. **Manual checklist (owner, per batch):** facts match the sources; no sentence lifted; no invented canon stated as fact (rumour framing used); first person, fire-side voice; variants read well alone; tone fits; remove anything sensitive (Pitfall 8). Record the owner decision in a per-batch `04-REVIEW-batchN.md` or in the plan SUMMARY.
5. **Checkpoint design:** content plans end with `checkpoint:human-verify`. Recommended batching: Batch A = Stalvan + Hogger (both branch; validates the pipeline and the owner's voice early), Batch B = Defias, Medivh/Karazhan, Naralex, Batch C = Hakkar, Mu'sha & An'she, Grom & Cenarius. Each batch's gate: tests green, `check_verbatim.py` clean, owner approval. Stories ship only after approval; an unapproved draft stays out of the TOC (or the batch plan does not merge it).

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|---|---|---|---|---|
| Python 3 | build, review tools | yes | 3.11.0 | - |
| `.venv` with lupa (Lua 5.1) | tests | yes | 21 specs green | - |
| Network to warcraft.wiki.gg (MediaWiki API) | `check_verbatim.py` | yes (checked) | - | Manual checklist if offline |
| `gh` CLI | reference lookups of wow-ui-source | yes | - | Browser |
| WoW Forever client | UAT (Skyborne token, dropdown look, Tell-as) | owner machine | 1.60.1 | - |

**Missing dependencies with no fallback:** none.
**Missing with fallback:** the Skyborne `clientFileName` (confirm in-game with `/dump UnitRace("player")`).

## Validation Architecture

`workflow.nyquist_validation` is `false` in `.planning/config.json`: section intentionally omitted. (Test guidance is in "Content Review Approach" and Pattern sections: new specs `voice_spec`, `catalog_spec`, `serialize_spec`, `bundled_spec`; run with `.venv/Scripts/python tools/luatest.py`; also `--release` and `python -m pytest tests/test_build.py` if used.)

## Security Domain

Applicable ASVS categories for a client-side addon: input validation (V5) and data integrity; no auth/session/crypto.

| ASVS Category | Applies | Standard Control |
|---|---|---|
| V5 Input Validation | yes | `Story.Sanitize`, `badText`-style checks for all meta/variant strings; `sanitizeMeta` on every saved record field |
| V2/V3/V4/V6 | no | n/a (no accounts, sessions, access control, or crypto) |

| Threat | STRIDE | Mitigation |
|---|---|---|
| Tampered SavedVariables (`record.meta`, `tellAs`) | Tampering | Validate shape/length/enum on read; unknown values fall back to defaults; never error out the login |
| `|` escape / hyperlink injection through titles, tags, zones, summary | Spoofing/Tampering | Sanitize at every display site; reject `|` in bundled data; `Copy` strings formatted with sanitized args only |
| Search query used as a Lua pattern (DoS / errors) | DoS | Plain `find(..., 1, true)`; cap query length |
| Oversized meta arrays | DoS | Count and byte caps in `ValidateMeta`/`sanitizeMeta` |
| Serializer producing source that re-parses to something else | Tampering | Round-trip test; `Own.Save` re-parses and rejects on error |
| Chat send path touched by new code | Policy (hardware-event rule) | None of the new code calls `Sender`/`C_ChatInfo`; no timers on send path (existing guard tests `probe_spec`, `sender_player_spec` stay green) |
| Licensing (CC BY-SA text copied) | Legal | n-gram gate + owner approval; facts only; Sources section credits pages |

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|---|---|---|
| A1 | Skyborne `UnitRace` clientFileName is `"Skyborne"` | Voice / race tokens | Skyborne tellers fall to faction variants (graceful) and "Tell as: Skyborne" is a no-op until fixed; owner verifies in-game |
| A2 | Wowpedia content lives at warcraft.wiki.gg, so citing warcraft.wiki.gg satisfies "Warcraft Wiki / Wowpedia" | Lore | Owner may want Wowpedia named explicitly in Sources text |
| A3 | Karazhan tower / Deadwind Pass is visible and acceptable as a legend in Forever (Classic-era) | Fact sheet 4 | Story may need reframing as pure legend |
| A4 | 13 seconds per line is an acceptable reading pace for the minutes estimate | Metadata | Cosmetic; tune the constant |
| A5 | "15-40 lines" means sendable lines per walked path | Metadata/tests | If the owner means total authored lines, branching stories need a different test |
| A6 | The tone list (eerie, tragic, heroic, humorous, mythic) and tone assignments | Metadata, sheets | Owner can change; list is one table |
| A7 | `ScrollToElementDataIndex` exists on `WowScrollBoxList` in Forever | Pick | Guarded call; falls back to selection only (already used by UI.lua in earlier phases) |
| A8 | Library-only placement for "Tell as" is acceptable | UI | Owner may want it in the prompter too |
| A9 | Stalvan sensitivity handling (omit the fixation) | Pitfall 8 | Owner's call |

## Open Questions

1. **Skyborne token and faction behavior**
   - Known: Skyborne is a playable neutral race with Alliance and Horde variants; token undocumented.
   - Unclear: exact `UnitRace` return on a Skyborne character.
   - Recommendation: ship with `"Skyborne"` assumed, resolve via faction when unknown, and verify in UAT.
2. **Which exact "Background" presentation (D-20)?** Recommendation: a second sheet instance docked to the Library, never `Player:Load`.
3. **Per-character vs account-wide Tell-as.** Recommendation: per character (`LMTYAS_CharDB.tellAs`), as suggested in D-05.
4. **Should the starter story show up under "For you"/filters?** Recommendation: leave it unspecified (shows in unfiltered lists, hidden by any zone/tone/faction filter except "Unspecified").

## Project Constraints (from CLAUDE.md)

- Plain Lua 5.1 + FrameXML; **no embedded libraries**; single `lmtyas.toc` with `Interface: 16001`.
- Use `MenuUtil` for menus, ScrollBox/DataProvider for lists, Settings API not needed here; no `UIDropDownMenu`, `FauxScrollFrame`.
- SavedVariables only touched after `ADDON_LOADED` (via `ns.DB`); never at file scope; validate untrusted data.
- Chat: 255-byte message limit; one message per hardware event; **no `C_Timer`/queued sends** on the send path; `C_ChatInfo` APIs only (not touched this phase).
- Bundled stories must be **original text**; Blizzard add-on policy: free, readable code.
- Do not anchor to Blizzard unit/minimap frames; standalone movable windows with saved geometry.
- Workflow: file edits go through a GSD command (`/gsd-execute-phase` etc.); tests via the lupa runner; the owner installs from the fresh `-dev` zip and uses NUMPAD1..9 for test keys (memory) so UAT notes must give the exact zip path.
- Mode: Phase is `mvp`; Phase 4.1 owns the custom look, so keep the style plain Blizzard-default.

## Sources

### Primary (HIGH confidence)
- Local code read in full or in part: `Story.lua`, `Parse.lua`, `Own.lua`, `UI_Library.lua`, `UI_Import.lua`, `UI_Sheet.lua`, `UI_Window.lua`, `Player.lua` (lines 1-330), `DB.lua`, `Entry.lua` (Copy), `tools/build.py`, `tools/luatest.py`, `tests/wowstub.lua`, `tests/library_spec.lua`, `Stories/Starter.lua`, `Dev/TestStories.lua`, `lmtyas.toc`; ran the test suite (21 specs, 0 failures).
- github.com/Gethe/wow-ui-source, branch `forever`: `Interface/AddOns/Blizzard_Menu/MenuUtil.lua` (CreateRadio/Checkbox/Button/Title/Divider/SearchEntry), `DropdownButton.lua` (SetupMenu, GenerateMenu), `Classic/MenuTemplates.xml` (WowStyle1DropdownTemplate, WowStyle1FilterDropdownTemplate), `11_0_0_MenuImplementationGuide.lua` (SetDefaultText, SetSelectionText, CreateRadio usage), `Blizzard_SharedXML/Shared/InputBox/InputBoxTemplates.xml` (SearchBoxTemplate).
- https://warcraft.wiki.gg/wiki/API_UnitRace (race tokens table, current as of 11.0.2)
- https://warcraft.wiki.gg/wiki/WoW_Forever (Forever race roster: Dwarf, Gnome, Human, Night Elf, Orc, Tauren, Troll, Undead, Skyborne)
- warcraft.wiki.gg MediaWiki API (`api.php`, `action=raw`) responses for the page-existence check and extracts used for the fact sheets: Stalvan_Mistmantle, Defias_Brotherhood, Stonemasons_Guild, Hogger, Medivh, Karazhan, Hakkar_the_Soulflayer, An'she, Elune (Mu'sha), Cenarius, Naralex, Wailing_Caverns.

### Secondary (MEDIUM confidence)
- https://www.method.gg/wow-forever/all-class-and-race-combinations-in-world-of-warcraft-forever (Skyborne on both sides)
- https://www.icy-veins.com/wow-forever/wow-forever-overview (10 races claim; conflicts with the wiki's 9 listed; used the wiki list)
- https://warcraft.wiki.gg/wiki/Skyborne (lore summary; no API token given)

### Tertiary (LOW confidence)
- Fact sheet details that rest on a single wiki extract (e.g. who killed Medivh differs between the Medivh page and the Karazhan page: Khadgar+Lothar vs Khadgar+Lothar+Garona; paraphrase loosely).

## Metadata

**Confidence breakdown:**
- Standard stack / UI APIs: HIGH (verified against forever branch).
- Architecture (variants, row-count invariant, serializer): HIGH (derived from the real parser/player code).
- Race tokens: MEDIUM (Skyborne unknown).
- Lore facts: MEDIUM (single wiki extract each; owner review mandatory).
- Pitfalls: HIGH for code-derived ones, MEDIUM for content/sensitivity.

**Research date:** 2026-11-21
**Valid until:** about 30 days (Forever patches may change race tokens or templates; recheck after 1.60.2).
