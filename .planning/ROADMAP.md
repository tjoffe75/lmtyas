# Roadmap: Let Me Tell You A Story (lmtyas)

## Overview

lmtyas goes from an empty folder to a public CurseForge release for WoW: Forever in five vertical slices. Phase 1 starts with an in-game probe of the hardware-event rules, because those rules decide how sending works. In the same phase, one placeholder story is sent line by line by keybind or button, using a node-graph story model. Phase 2 grows that slice into the full teleprompter, with notes, navigation, resume and the safety rules for sending. Phase 3 lets tellers bring in their own stories through paste-import and play branching stories. Phase 4 fills the library with at least 8 original, sourced lore retellings told in the storyteller's voice, plus filters and "pick for me". Writing these stories takes a long time, so it can start in parallel once the schema is fixed in Phase 1. Phase 5 packages, licenses and verifies the addon for release.

## Phases

**Phase Numbering:**

- Integer phases (1, 2, 3): Planned milestone work
- Decimal phases (2.1, 2.2): Urgent insertions (marked with INSERTED)

Decimal phases appear between their surrounding integers in numeric order.

- [x] **Phase 1: Probe & First Campfire Line** - Addon loads on Forever, the in-game probe settles how sending works, and one placeholder story is sent line by line in character (completed 2026-11-20)
- [x] **Phase 2: Full Teleprompter** - Scrolling prompter with badges, teller notes, background sheet, navigation, edit-before-send, safe splitting, failure feedback and resume (completed 2026-11-20)
- [x] **Phase 3: Own Stories: Import, Library & Branching** - Teller pastes text into a saved story, browses the library, and tells branching stories by picking options live (completed 2026-11-21)
- [x] **Phase 4: Bundled Lore Library** - At least 8 original, sourced, in-character lore retellings with metadata, filters, "pick for me" and duplicate-to-customize
 (completed 2026-11-21)
- [x] **Phase 4.1: GUI Design** (INSERTED) - Custom look for all lmtyas windows, chosen via sketches after the features work; UI layer only
 (completed 2026-11-23)
- [x] **Phase 4.2: UX Polish** (INSERTED) - Fixes all 14 usability findings from the pre-release UI review (keybind discoverability, tooltips, import help, consistent switching, a calmer Library, text cues next to colors) (completed 2026-11-24)
- [x] **Phase 4.3: First-Time Experience** (INSERTED) - The first telling works without help: visible Send after Tell, safe drafts, a welcome window, rehearsal mode, the key on the Send button, Back/Skip in words
- [x] **Phase 4.4: Everyday Clarity** (INSERTED) - Less to figure out afterwards: row-click hints, a next step at the end of a story, a calmer Library action row, clearer Import modes, Settings from the prompter
- [x] **Phase 4.5: Solid Foundation** (INSERTED) - Fix the defects and tidy the structure found in the project review, with no visible change for players
- [x] **Phase 4.6: Closer to the Audience** (INSERTED) - Audience replies in the prompter, stories for the zone, favourites and Tonight, reading-time hint
- [ ] **Phase 4.7: At the Fire** (INSERTED) - Offer a story at the campfire, the listener's name in stories, export as text
- [ ] **Phase 5: Release** - Automated packaging, licenses, policy compliance and a passed release checklist on CurseForge for WoW: Forever

## Phase Details

### Phase 1: Probe & First Campfire Line

**Goal**: The teller's character can tell a short placeholder story at a real campfire outdoors, one line per press, using a send design proven by in-game tests
**Mode:** mvp
**Depends on**: Nothing (first phase)
**Requirements**: FND-01, FND-02, FND-03, PLAY-01, PLAY-02, PLAY-08, VOICE-01
**Success Criteria** (what must be TRUE):

  1. lmtyas loads on the WoW: Forever client from a plain `lmtyas.toc` (Interface 16001) with no "out of date" warning, and `/lmtyas` plus the AddOn Compartment entry open and close its window
  2. A written probe report answers the in-game questions on EMOTE, PerformEmote, sends per press, input paths, failure signals and cold-start SavedVariables. The send design follows the report.
  3. Standing outdoors, the teller sends a placeholder story one line at a time with a button click or a keybind (window shown or hidden), and each press sends at most one chat message
  4. Spoken lines appear as the character's `/say`, gesture lines as `/e` text (e.g. "*throws a branch on the fire*"), and animation lines play a built-in emote that never targets anyone
  5. Nothing is sent unless the teller presses something: no timer, no auto-play, no queued burst

**Plans:** 5/5 plans complete
Plans:
**Wave 1**

- [x] 01-01-PLAN.md — Walking-skeleton shell: TOC 16001, window, /lmtyas, compartment, toggle bind, SavedVariables, offline toolchain, zip build (release/dev)

**Wave 2** *(blocked on Wave 1 completion)*

- [x] 01-02-PLAN.md — Dev-only probe harness (Dev/Probe.lua): Q1-Q12 cases, all input paths, copyable dump, cold-start record, dev zip

**Wave 3** *(blocked on Wave 2 completion)*

- [x] 01-03-PLAN.md — In-game probe session (human) -> 01-PROBE-REPORT.md with Send Design Contract -> owner approval
- [x] 01-04-PLAN.md — Story schema 1 + validator, owner-approved starter story, Sender/Player one-press-one-action engine

**Wave 4** *(blocked on Wave 3 completion)*

- [x] 01-05-PLAN.md — Final send path per probe report, prompter UI, release zip, outdoor campfire verification

**UI hint**: yes
**Notes**: The story data model is a node graph from the start (a linear story is a single node), with a schema version in SavedVariables. Branching and import can then be added later without data migrations.

### Phase 2: Full Teleprompter

**Goal**: The teller has the whole story in front of them and can tell it smoothly. They can navigate, read private notes, edit lines on the fly and resume later, and every send failure is shown to them.
**Mode:** mvp
**Depends on**: Phase 1
**Requirements**: PLAY-03, PLAY-04, PLAY-05, PLAY-06, PLAY-07, PROMPT-01, PROMPT-02, PROMPT-03, PROMPT-04, PROMPT-05
**Success Criteria** (what must be TRUE):

  1. The prompter shows the whole story as a scrolling list with the current line highlighted, upcoming lines visible, a channel badge on each line (say / emote / animation / note) and a byte counter that warns near 255 bytes
  2. Teller-only notes appear in a distinct style and are never sent. The teller can open the story's background sheet while telling.
  3. The teller can go back, skip, jump to any line, restart, and edit the current line before sending without changing the saved story
  4. Lines over 255 bytes, including non-ASCII text, show as extra prompter lines split on UTF-8 and word boundaries, with `|` and control characters cleaned out. If a send is blocked (combat, lockdown, restriction), the teller sees the reason and the story does not advance.
  5. After `/reload` or relog, the story resumes at the same line. If the story changed in the meantime, the teller is told and the position is safely reset or remapped. Window position and size persist as well.

**Plans:** 9/9 plans complete

Plans:
**Wave 1**

- [x] 02-01-PLAN.md — Scrolling list prompter: playlist with UTF-8 splits, notes auto-pass, row phases, byte flags (PROMPT-01/02/03, PLAY-06)

**Wave 2** *(blocked on Wave 1 completion)*

- [x] 02-02-PLAN.md — Navigation: back/skip/click-to-jump/restart confirm, new keybinds under own header (PLAY-03)
- [x] 02-03-PLAN.md — Background sheet: validated `background` field, starter sheet, docked read-only panel (PROMPT-04)

**Wave 3** *(blocked on Wave 2 completion)*

- [x] 02-04-PLAN.md — Inline edit before send with session overrides and live byte counter (PLAY-04)
- [x] 02-05-PLAN.md — Resizable window with persisted geometry/shown state, native minimap button (PROMPT-05)

**Wave 4** *(blocked on Wave 3 completion)*

- [x] 02-06-PLAN.md — Blocked sends: guarded pre-checks, synchronous block detection, red row, listener isolation (PLAY-07)

**Wave 5** *(blocked on Wave 4 completion)*

- [x] 02-07-PLAN.md — Echo backstop: pending sends, 1.5 s timeout rollback, unconfirmed/late handling (PLAY-07)

**Wave 6** *(blocked on Wave 5 completion)*

- [x] 02-08-PLAN.md — Per-character resume with fingerprint remap and notices (PLAY-05)

**Wave 7** *(blocked on Wave 6 completion)*

- [x] 02-09-PLAN.md — Dev test stories, builds and in-game campfire UAT (all Phase 2 requirements)

**UI hint**: yes

### Phase 3: Own Stories: Import, Library & Branching

**Goal**: The teller can turn pasted text into their own saved story, find it in the library, and tell branching stories by choosing options based on the audience's reaction
**Mode:** mvp
**Depends on**: Phase 2
**Requirements**: IMP-01, IMP-02, IMP-03, IMP-04, LIB-01, BRANCH-01, BRANCH-02, BRANCH-03
**Success Criteria** (what must be TRUE):

  1. The teller pastes a block of text into the import window with simple markup (default say lines, `*...*` or `/e` emotes, `#` notes, animation lines, choice markers) and sees a preview with line kinds and byte warnings. They set a title and save.
  2. Imported stories stay in the teller's own library across sessions and client restarts. The library lists bundled and own stories, and any of them can be started from there.
  3. At a choice point the prompter shows two or more labelled options. The teller picks one and playback continues on that branch.
  4. Going back past a choice returns the teller to the choice point, where they can pick again

**Plans:** 6/6 plans complete
Plans:
**Wave 1**

- [x] 03-01-PLAN.md — Branching engine: graph validate/walk/fingerprint, Player picks and back-across-choice, resume with picks, Choose option 1-9 binds, dev story d:branch

**Wave 2** *(blocked on Wave 1 completion)*

- [x] 03-02-PLAN.md — Paste to told story: markup parser, own-story store in LMTYAS_DB, thin import window, /lmtyas import
- [x] 03-03-PLAN.md — Prompter choice UI: numbered clickable option rows, Pick-an-option send state, reopen on click/Prev

**Wave 3** *(blocked on Wave 2 completion)*

- [x] 03-04-PLAN.md — Story Library window: grouped list with progress, Tell with switch confirm, Edit text, Delete, per-story positions

**Wave 4** *(blocked on Wave 3 completion)*

- [x] 03-05-PLAN.md — Import preview and save rules: live debounced per-line preview, resizable window, Replace/Save as new, edit-replace

**Wave 5** *(blocked on Wave 4 completion)*

- [x] 03-06-PLAN.md — In-game campfire UAT with dev zip (owner checkpoint)

**UI hint**: yes

### Phase 4: Bundled Lore Library

**Goal**: A new user opens lmtyas and finds a rich, searchable library of original Warcraft lore retellings, ready to tell around the fire in the storyteller's own voice
**Mode:** mvp
**Depends on**: Phase 3 (needs branching for CONT-04 and the library browser). Writing stories can start in parallel once Phase 1 fixes the schema.
**Requirements**: VOICE-02, CONT-01, CONT-02, CONT-03, CONT-04, LIB-02, LIB-03, LIB-04
**Success Criteria** (what must be TRUE):

  1. The library holds at least 8 bundled original lore retellings of 15–40 lines each. Every one is told in first person by a storyteller speaking to listeners around a fire, and at least one branches.
  2. Every bundled story shows title, zones, faction, tone, length, author (the human editor) and Warcraft Wiki / Wowpedia source references, and has a background sheet the teller can open while telling
  3. The teller can filter and search by title, zone, tone/tag and faction, and press "pick for me" to get a random story within the current filter
  4. Bundled stories cannot be changed. The teller can duplicate one into their own stories to customize it.
  5. A content review confirms that no bundled story contains verbatim Blizzard or wiki text

**Plans:** 9/9 plans complete
Plans:
**Wave 1**

- [x] 04-01-PLAN.md — Voice engine (race/faction variants, Tell as per character, resume-safe) + metadata model and computed path length

**Wave 2** *(blocked on Wave 1 completion)*

- [x] 04-02-PLAN.md — Content review pipeline: bundled_spec rules, draft export, verbatim n-gram check
- [x] 04-03-PLAN.md — Catalog + Library: search, Zone/Tone/Faction filters, Group by, For you, Pick for me, Tell as, detail panel
- [x] 04-04-PLAN.md — Story-to-markup serializer (round trip), own-story metadata, Own.Duplicate

**Wave 3** *(blocked on Wave 2 completion)*

- [x] 04-05-PLAN.md — Duplicate and Background buttons, import window metadata fields
- [x] 04-06-PLAN.md — Content batch A: Stalvan, Hogger (both branching) + owner approval

**Wave 4**

- [x] 04-07-PLAN.md — Content batch B: Defias, Karazhan, Naralex + owner approval

**Wave 5**

- [x] 04-08-PLAN.md — Content batch C: Hakkar, Mu'sha & An'she, Grom & Cenarius (branching) + owner approval

**Wave 6**

- [x] 04-09-PLAN.md — Content review record, builds, in-game campfire UAT

**UI hint**: yes
**Notes**: Lore verification needs its own research. Candidate topics: Stalvan, Stonemasons/Defias, Hogger, Karazhan/Medivh, Hakkar, Mu'sha & An'she, Grom & Cenarius, Naralex. Forever zone IDs need checking in-game.

### Phase 04.1: GUI Design (INSERTED)

**Goal**: The lmtyas windows (prompter, background sheet, library, import) get a look the owner and their RP group chose themselves, once all features work. Only the UI layer is restyled; the engine (Story, Player, Sender) is untouched.
**Mode:** mvp
**Depends on**: Phase 4
**Requirements**: none new (visual polish of PROMPT-*, LIB-*, IMP-* UI)
**Approach**: `/gsd-sketch` mockups to compare styles -> `/gsd-ui-phase 04.1` design spec -> plan and build -> in-game check and `/gsd-ui-review`
**Plans:** 4/4 plans complete

Plans:

- [x] 04.1-01-PLAN.md — Shared style module UI_Style.lua + prompter restyle (chrome, buttons, ember glow, badges, saved opacity/text size validated and applied)
- [x] 04.1-02-PLAN.md — Docked sheet, Library, Library viewer and Import restyled (inputs, dropdowns, scrollbars, Sheet.GAP 10, sheet text follows preset)
- [x] 04.1-03-PLAN.md — Native Settings category: opacity slider 40-100 % and text size Small/Normal/Large, /lmtyas settings
- [x] 04.1-04-PLAN.md — Dev build and in-game owner verification (HUMAN-UAT), then /gsd-ui-review

**UI hint**: yes

### Phase 4.2: UX Polish (INSERTED)

**Goal**: A roleplayer who has never seen lmtyas can find the keybinds, understand every button, write their own story and tell it without help, and the addon never switches story or hides a send problem behind color alone. UI layer and copy only; the send path (Sender, Player send rules, one message per hardware event) is untouched.
**Mode:** mvp
**Depends on**: Phase 4.1
**Requirements**: none new (usability polish of PROMPT-*, LIB-*, IMP-*, PLAY-* UI). Source: pre-release UI review, 2026-11-23 (owner decision: fix all 14 findings before release)
**Success Criteria** (what must be TRUE):

  1. **Keybinds are discoverable (high):** the Send button tooltip shows the bound key, or says no key is set and how to set one. A "Keys..." button or `/lmtyas keys` opens Key Bindings at the lmtyas header.
  2. **The navigation buttons are clear (high):** `<` and `>` have tooltips that state "nothing is sent", and Skip can no longer be mistaken for "next line".
  3. **Import has format help (high):** the Import window has a "Format help" or "Insert example" action that explains or inserts a commented template covering say, emote, anim, note, sections, options and goto.
  4. **Saving an import never switches story silently (high):** if another story is in progress, the teller is asked first (the same Switch dialog as the Library), or the story is not loaded.
  5. **The Library is calmer (medium):** the Zone, Tone and Faction filters and Group by sit behind a "Filter" toggle. Search, Import and Pick for me stay visible.
  6. **Tell as and the minimap toggle are in Settings (medium):** Tell as is in Settings (or its effect is shown in the window, not only in chat), and the minimap button can be shown or hidden there.
  7. **Disabled buttons explain themselves (medium):** every disabled action has a tooltip saying why (e.g. "Bundled stories can't be edited – use Duplicate").
  8. **Library rows are easy to scan (medium):** the title stands apart from dimmer tags, and a double-click tells the story (with the Switch confirmation when a story is in progress).
  9. **Status is shown in text as well as color (medium):** failed and unconfirmed rows carry a short text tag next to their color.
  10. **`/lmtyas help` lists every command (medium):** it lists toggle, library, import, settings, minimap and keys, and an unknown command points to it.
  11. **The header fits at minimum width (low):** at 360 px wide the title stays readable, and the "+" in the counter is explained by a tooltip.
  12. **Long status messages fit (low):** they are shortened to fit one line, and the full explanation is in a tooltip.
  13. **Restart is visually de-emphasized (low):** Restart story is less prominent than the navigation buttons, and its confirmation is kept.
  14. **First-run hint (low):** on the first login after install, one chat line says how to open lmtyas. This reverses Phase 5 D-18 for a single line; there is still no tutorial.

  The work must also hold to these rules. They are rules, not review findings:
  - No change sends chat outside a hardware event. All existing specs and luacheck stay green.
  - The look follows the 04.1 "Campfire dark" style (sketch-findings-lmtyas).

**Approach**: `/gsd-discuss-phase 4.2` → `/gsd-ui-phase 4.2` (update the design contract) → plan → execute → in-game owner UAT
**Plans:** 9/9 plans complete

Plans:
- [x] 04.2-01-PLAN.md — Prompter keys and controls: secondary button kind, Style.Tooltip, Keys button + /lmtyas keys, Send key tooltip, nav/Restart tooltips, header fit at 360 px (SC-1, SC-2, SC-11, SC-13)
- [x] 04.2-02-PLAN.md — Prompter status in text: "not sent"/"unconfirmed" row tags, short status copy with full hover tooltip (SC-9, SC-12)
- [x] 04.2-03-PLAN.md — Import: Insert example (verified template + parse spec), Save/Insert tooltips, Switch dialog on save mid-story (SC-3, SC-4)
- [x] 04.2-04-PLAN.md — Settings, slash and first run: Tell as + minimap in Settings, Reset all data, /lmtyas help, unknown fallback, first-run line (SC-6, SC-10, SC-14, D-21..D-24)
- [x] 04.2-05-PLAN.md — Library: Filter toggle with count and persisted state, Telling-as line, two-line rows, double-click, disabled-action reasons (SC-5..SC-8)
- [x] 04.2-06-PLAN.md — Gates, dev zip, Phase 5 plan amendments, owner in-game UAT (all SC)
- [x] 04.2-07-PLAN.md — Gap closure: first-run welcome on first PLAYER_ENTERING_WORLD (UAT 2), opacity default 95 % / min 70 % with migration
- [x] 04.2-08-PLAN.md — Gap closure: header chain title | Background | Keys | Library | counter (UAT 5), prompter HIGH strata + toplevel
- [x] 04.2-09-PLAN.md — Gap closure: gates, dev zip, UAT re-test entries, opacity doc fixes, owner re-test

**UI hint**: yes

### Phase 4.3: First-Time Experience (INSERTED)

**Goal**: A roleplayer who has just installed lmtyas gets from login to a confidently told first story without reading the README, can practise without anyone hearing, and never loses a draft
**Mode:** mvp
**Depends on**: Phase 4.2
**Requirements**: none new (usability of PROMPT-*, PLAY-*, LIB-*, IMP-* UI). Source: player-experience investigation 2026-12-27, findings 1-6 (owner decision: include all 11 findings)
**Success Criteria** (what must be TRUE):

  1. **Tell shows the prompter (bug):** after Tell (button, double-click or a confirmed Switch) the Library closes, so at default window positions the whole prompter, including Send, is visible. Today the Library stays open above it (`UI_Library.lua`, `L:DoTell`).
  2. **Drafts are safe (bug):** Edit text and Duplicate never overwrite an unsaved draft without asking. Cancelling an edit does not leave that story's text behind in the next new import. A new draft and its details (zone, tone, faction, suits, tags) are kept together (`UI_Import.lua`, `Import:Open`).
  3. **There is a starting point:** on the first login after install a welcome window offers "Try the starter story", "Choose a story" and "Set a key". It shows once per account, can be closed without choosing, and can be opened again later.
  4. **The teller can rehearse:** a clearly marked rehearsal mode steps through a story, including choices, and shows the lines only to the teller. Nothing reaches chat or performs an animation in this mode, and it cannot be mistaken for live telling.
  5. **The key is visible:** the Send button or the text next to it shows the bound key, or says that no key is set. It updates when the binding changes.
  6. **Back and Skip say what they do:** the `<` and `>` buttons carry the words "Back" and "Skip", and the bottom row still fits at the minimum width of 360 px.

  The work must also hold to these rules:
  - One hardware event sends at most one chat message in live telling. Live send behaviour in Sender and Player is unchanged; rehearsal stops before Sender and specs prove that it makes no send or emote calls.
  - The look follows the 04.1 "Campfire dark" style (sketch-findings-lmtyas). All existing specs and luacheck stay green.
  - The welcome window reverses Phase 5 D-18 and extends 4.2 D-20 (one chat line only). Record this in the phase CONTEXT.

**Approach**: `/gsd-discuss-phase 4.3` → `/gsd-ui-phase 4.3` → plan → execute → in-game owner UAT
**Plans:** 5/5 plans complete
Plans:
**Wave 1**

- [x] 04.3-01-PLAN.md — Tell closes the Library; new-story draft kept apart from edits (SC-1, SC-2)

**Wave 2** *(blocked on Wave 1 completion)*

- [x] 04.3-02-PLAN.md — Back, Skip and Restart in words, visible Send key, bottom row fits 360 px (SC-5, SC-6)

**Wave 3** *(blocked on Wave 2 completion)*

- [x] 04.3-03-PLAN.md — Rehearsal mode: private lines, nothing sent, live telling untouched (SC-4)

**Wave 4** *(blocked on Wave 3 completion)*

- [x] 04.3-04-PLAN.md — Welcome window on first login and /lmtyas welcome (SC-3)

**Wave 5** *(blocked on Wave 4 completion)*

- [x] 04.3-05-PLAN.md — Public texts, all checks, dev zip and owner in-game UAT (SC-1..SC-6)

**UI hint**: yes

### Phase 4.4: Everyday Clarity (INSERTED)

**Goal**: A teller who uses lmtyas regularly always sees what a click will do and what the next step is, with fewer controls on screen
**Mode:** mvp
**Depends on**: Phase 4.3
**Requirements**: none new (usability of PROMPT-*, LIB-*, IMP-* UI). Source: player-experience investigation 2026-12-27, findings 7-11 (owner decision: include all 11 findings)
**Success Criteria** (what must be TRUE):

  1. **Row clicks are explained:** hovering a prompter row says that a click moves the telling there and that nothing is sent.
  2. **The end of a story leads on:** when a story is finished, the prompter offers an enabled button to choose the next story, next to Restart. No dead end with only a grey Send button.
  3. **The Library action row is calmer:** Tell and Background stay visible, and Edit text, Duplicate and Delete move to a "More" menu. Unavailable actions still say why.
  4. **Import says what it is doing:** the window title matches the mode (new story, edit, or edit a copy), and the optional details are folded under "Details" so that title and text come first. Folded details that hold values are not hidden silently.
  5. **Settings are reachable from the prompter:** a gear button opens the lmtyas settings, and the header still fits at 360 px with a readable title.

  The work must also hold to these rules:
  - UI layer and copy only; the send path is untouched. All existing specs and luacheck stay green.
  - The look follows the 04.1 "Campfire dark" style (sketch-findings-lmtyas).

**Approach**: `/gsd-discuss-phase 4.4` → `/gsd-ui-phase 4.4` → plan → execute → in-game owner UAT
**Plans:** 4/4 plans complete
Plans:
**Wave 1**

- [x] 04.4-01-PLAN.md — Row hints that match the click; Choose next story at the end (SC-1, SC-2)

**Wave 2** *(blocked on Wave 1 completion)*

- [x] 04.4-02-PLAN.md — Gear menu in the prompter; More menu in the Library (SC-5, SC-3)

**Wave 3** *(blocked on Wave 2 completion)*

- [x] 04.4-03-PLAN.md — Import: mode titles and foldable Details (SC-4)

**Wave 4** *(blocked on Wave 3 completion)*

- [x] 04.4-04-PLAN.md — Public texts, all checks, dev zip and owner in-game UAT (SC-1..SC-5)

**UI hint**: yes

### Phase 4.5: Solid Foundation (INSERTED)

**Goal**: The defects found in the project review are fixed and the code is easier to maintain, while a teller notices no change in how lmtyas looks or behaves
**Mode:** mvp
**Depends on**: Phase 4.4
**Requirements**: none new. Source: project review 2026-12-28, items 1-9 (owner decision: include all nine)
**Success Criteria** (what must be TRUE):

  Defects first:
  1. **Voice variants are always checked:** the row-count check in `Story.lua` (line 190) runs for every base text. Its pattern holds broken control bytes, so today any base text with a capital "W" skips the check. A spec covers this case.
  2. **A broken own story keeps its place:** when a saved own story cannot be read at login, its reading position (and the resume record, when it was the current story) is kept and works again once the story is repaired. Positions of deleted stories are still removed.
  3. **Saved data from a newer version is handled honestly:** lmtyas either leaves such data unchanged or does not claim that it did. Account and character data have a schema number and one tested upgrade path.
  4. **Window positions are predictable:** two characters on one account are checked in-game. If the client's own layout cache overrides the saved position, the prompter, Library and Import opt out of it, as the welcome window does. This is a suspicion, not a confirmed defect.

  Then the tidy-up:
  5. **All texts live in one early file:** `ns.Copy` moves from `Entry.lua` to its own file, loaded before the UI. The load-order guards and the duplicated button labels in the UI files are gone.
  6. **Shared helpers exist once:** `trim`, `finite`, `capitalise`, `setColor` and the muted colour have one definition each.
  7. **The Library stays quick with many own stories:** length and path figures are computed once per story version, not on every search keystroke. Baseline outside the game: 53 ms with 10 heavily branching own stories, 560 ms with 100.
  8. **Files are grouped in folders:** for example `Core`, `UI` and `Stories`. The TOC, tests, tools and package checks follow, and git history is kept with renames.
  9. **The inline line editor has its own file**, split out of `UI.lua` (933 lines).

  The work must also hold to these rules:
  - No new features, no libraries and no split into several addons. `Player.lua` changes only for SC-2 and shared helpers. `Sender.lua` and `Echo.lua` keep their behaviour (moving them is allowed).
  - Existing saved data, key bindings and story ids keep working. All existing specs and luacheck stay green after every step.
  - Each move is its own commit, apart from any behaviour change.

**Approach**: `/gsd-discuss-phase 4.5` → plan → execute → in-game owner UAT (restart the client, because files move)
**Plans:** 5/5 plans complete
Plans:
**Wave 1**

- [x] 04.5-01-PLAN.md — The four defects: voice check, kept reading places, newer saved data, window positions (SC-1..SC-4)

**Wave 2** *(blocked on Wave 1 completion)*

- [x] 04.5-02-PLAN.md — A static gate that follows the TOC, then the move to Core and UI folders (SC-8)

**Wave 3** *(blocked on Wave 2 completion)*

- [x] 04.5-03-PLAN.md — All texts in Core/Copy.lua, shared helpers in Core/Util.lua (SC-5, SC-6)

**Wave 4** *(blocked on Wave 3 completion)*

- [x] 04.5-04-PLAN.md — Figures computed once per story; the line editor in its own file (SC-7, SC-9)

**Wave 5** *(blocked on Wave 4 completion)*

- [x] 04.5-05-PLAN.md — All checks, dev zip and owner in-game UAT (SC-1..SC-9)

**UI hint**: no

### Phase 4.6: Closer to the Audience (INSERTED)

**Goal**: The teller sees how the audience reacts without looking away from the prompter, and finds the right story for the place and the evening faster
**Mode:** mvp
**Depends on**: Phase 4.5
**Requirements**: AUD-01, ZONE-01, LIB-05, POLISH-01. Owner decision 2026-12-28: include
**Success Criteria** (what must be TRUE):

  1. **Audience replies in the prompter:** the latest `/say` and `/e` lines from nearby players show in the prompter. A line that names the teller's character stands out. The teller can turn the area off. The teller's own lines are not shown there.
  2. **"Here in your zone":** the Library lists stories tagged for the teller's current zone first, and follows along when the teller travels. When no story fits, the group is not shown. Nothing opens by itself.
  3. **Favourites and Tonight:** the teller can mark stories as favourites and filter on them, and can put stories in an ordered list for the evening. Both are kept after a cold client restart. At the end of a story, the next one in Tonight is offered.
  4. **Reading-time hint:** a discreet sign shows when the audience has had time to read the last line. It can be turned off. It never sends, moves or blocks anything.

  The work must also hold to these rules:
  - One press is still at most one chat message, and nothing is sent by itself.
  - Chat text that the client hides from addons (secret values, for example in instances) is never read or compared. The reply area then stays empty, without errors.
  - Replies are never saved to disk.
  - No libraries.
  - Stories from older saved data keep working. All specs and luacheck stay green.

**Open questions (checked in the owner UAT; the owner chose to skip a separate probe)**: can addon code read nearby `/say` and `/e` text and sender names outdoors on Forever, and which zone ids does the client report for the tagged zones
**Approach**: `/gsd-discuss-phase 4.6` → `/gsd-ui-phase 4.6` → plan → execute → owner in-game UAT
**Plans:** 5/5 plans complete
Plans:
**Wave 1**

- [x] 04.6-01-PLAN.md — Audience replies in the prompter, with a setting (SC-1)

**Wave 2** *(blocked on Wave 1 completion)*

- [x] 04.6-02-PLAN.md — Reading-time line above Send, with a setting (SC-4)

**Wave 3** *(blocked on Wave 2 completion)*

- [x] 04.6-03-PLAN.md — Here in your zone; favourites (SC-2, SC-3)

**Wave 4** *(blocked on Wave 3 completion)*

- [x] 04.6-04-PLAN.md — Tonight and the Next button (SC-3)

**Wave 5** *(blocked on Wave 4 completion)*

- [x] 04.6-05-PLAN.md — Public texts, all checks, dev zip and owner in-game UAT (SC-1..SC-4)

**UI hint**: yes

### Phase 4.7: At the Fire (INSERTED)

**Goal**: lmtyas fits the moment at the campfire: it can offer a story when the teller sits down, use the listener's name, and let stories be backed up and shared
**Mode:** mvp
**Depends on**: Phase 4.6
**Requirements**: CAMP-01, VOICE-04, SHARE-01. Owner decision 2026-12-28: include
**Success Criteria** (what must be TRUE):

  1. **A quiet offer at the fire:** when the teller rests at a campfire, lmtyas can ask whether they want to tell a story. It asks at most once per fire, never in combat and never while a story is being told, goes away by itself, and can be turned off. It never opens the prompter or sends anything without a press.
  2. **The listener's name in a story:** a story can hold a placeholder for the listener's name, filled from the player the teller has targeted. Without a usable target, a neutral wording is used. The teller sees the finished line before it is sent, and the 255-byte limit counts the finished line.
  3. **Export as text:** the teller can copy one of their own stories, with its details, as text and paste it into Import to get the same story back. All own stories can be copied at once as a backup.

  The work must also hold to these rules:
  - One press is still at most one chat message, and nothing is sent by itself.
  - Imported text is treated as data: no code in stories, and errors are shown before saving.
  - No libraries.

**Open questions (checked in the owner UAT; the owner chose to skip a separate probe)**: can addon code see the campfire effects outdoors ("Welcoming Campfire" and "Cozy Fire"), and is the target's name readable
**Approach**: `/gsd-discuss-phase 4.7` → `/gsd-ui-phase 4.7` → plan → execute → owner in-game UAT
**Plans:** 5 plans
Plans:
**Wave 1**

- [ ] 04.7-01-PLAN.md — The listener's name in a story (SC-2)

**Wave 2** *(blocked on Wave 1 completion)*

- [ ] 04.7-02-PLAN.md — The offer at the fire, with a setting (SC-1)

**Wave 3** *(blocked on Wave 2 completion)*

- [ ] 04.7-03-PLAN.md — Copy as text: the text form and the window (SC-3)

**Wave 4** *(blocked on Wave 3 completion)*

- [ ] 04.7-04-PLAN.md — The way back: one copied story, or a whole backup, in Import (SC-3)

**Wave 5** *(blocked on Wave 4 completion)*

- [ ] 04.7-05-PLAN.md — Public texts, all checks, dev zip and owner in-game UAT (SC-1..SC-3)

**UI hint**: yes

### Phase 5: Release

**Goal**: Forever roleplayers can install lmtyas from CurseForge, and it works the first time
**Mode:** mvp
**Depends on**: Phase 4.7 (4.2-4.7 must land before release; the README, the CurseForge description and the 05-05 checklist must reflect them, and v1.0.0 needs a new beta and a new checklist run)
**Requirements**: REL-01, REL-02, REL-03
**Success Criteria** (what must be TRUE):

  1. Pushing a tag builds the addon with the BigWigsMods packager via GitHub Actions and publishes it to the CurseForge project for WoW: Forever
  2. The package contains a code license and a separate story-content license, and the addon complies with Blizzard's UI Add-On Development Policy (free, readable code, no ads or donation prompts in-game)
  3. The release checklist passes on a live Forever client: outdoor send test matrix, non-ASCII 255-byte test, fresh install, and saved data kept after a cold client restart

**Plans:** 3/5 plans executed
Plans:
**Wave 1**

- [x] 05-01-PLAN.md — Licenses (MIT code, CC BY-NC 4.0 story text), build.py ships Stories/LICENSE, check_package.py parity gate
- [x] 05-02-PLAN.md — luacheck clean, lupa pin, ci.yml with check job (all gates + packager dry run + parity) and tag-gated release job
- [x] 05-03-PLAN.md — Public README, TOC X-Website/X-License, CurseForge description + shot list, policy review

**Wave 2** *(blocked on Wave 1 completion)*

- [x] 05-04-PLAN.md — History scan, owner CurseForge/secret/public checkpoint, CI green on GitHub, publish v1.0.0-beta1

**Wave 3** *(blocked on Wave 2 completion)*

- [ ] 05-05-PLAN.md — Release checklist + non-ASCII test story, owner live UAT on the beta, tag v1.0.0

## Future Milestones (not in v1)

- **v1.x**: EDIT-01 / EDIT-02 (in-game story and metadata editor)
- **Later**: VOICE-03, TRP-01, SHARE-02, POLISH-02, L10N-01 (see REQUIREMENTS.md v2)

## Progress

**Execution Order:**
Phases execute in numeric order: 1 → 2 → 3 → 4 → 4.1 → 4.2 → 4.3 → 4.4 → 4.5 → 4.6 → 4.7 → 5 (Phase 4 content writing may run alongside Phases 2–3)

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 1. Probe & First Campfire Line | 5/5 | Complete   | 2026-11-20 |
| 2. Full Teleprompter | 9/9 | Complete   | 2026-11-20 |
| 3. Own Stories: Import, Library & Branching | 6/6 | Complete    | 2026-11-21 |
| 4. Bundled Lore Library | 9/9 | Complete   | 2026-11-21 |
| 4.1 GUI Design (INSERTED) | 4/4 | Complete   | 2026-11-23 |
| 4.2 UX Polish (INSERTED) | 9/9 | Complete   | 2026-11-24 |
| 4.3 First-Time Experience (INSERTED) | 5/5 | Complete   | 2026-12-28 |
| 4.4 Everyday Clarity (INSERTED) | 4/4 | Complete   | 2026-12-28 |
| 4.5 Solid Foundation (INSERTED) | 5/5 | Complete   | 2026-12-28 |
| 4.6 Closer to the Audience (INSERTED) | 5/5 | Complete   | 2026-12-28 |
| 4.7 At the Fire (INSERTED) | 0/5 | Planned |  |
| 5. Release | 4/5 | In Progress|  |
