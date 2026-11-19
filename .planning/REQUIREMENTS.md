# Requirements: Let Me Tell You A Story (lmtyas)

**Defined:** 2026-11-19
**Core Value:** At the campfire, the storyteller's own character can deliver a story to the other players smoothly, line by line, in their own rhythm — full text in front of them, one press to send the next line in character.

## v1 Requirements

### Foundation (FND)

- [ ] **FND-01**: Addon loads on WoW: Forever (Interface 16001) from a plain `lmtyas.toc` without "out of date" warnings
- [ ] **FND-02**: Teller can open/close lmtyas via `/lmtyas` slash command and the AddOn Compartment
- [ ] **FND-03**: In-game probe results (EMOTE / PerformEmote / sends-per-press / input paths / failure signal / cold-start SavedVariables) are recorded and drive the send design

### Storytelling in character (VOICE)

- [ ] **VOICE-01**: The teller's own character tells the story to the other players: spoken lines go out as the character's `/say`, and the character's gestures/actions go out as `/e` (e.g. "*throws a branch on the fire*")
- [ ] **VOICE-02**: Bundled stories are written as first-person, in-world speech from a storyteller character addressing listeners around a fire (not a neutral narrator voice)

### Playback (PLAY)

- [ ] **PLAY-01**: Teller can send the next line with one button click or one keybind press (one press = at most one chat message), also when the window is hidden
- [ ] **PLAY-02**: Each line is sent as its declared kind: `/say`, `/e` (emote text) or a built-in emote animation (never auto-targeting)
- [ ] **PLAY-03**: Teller can go back, skip forward, jump to any line, and restart the story
- [ ] **PLAY-04**: Teller can edit the current line before sending without changing the saved story
- [ ] **PLAY-05**: The current position in a story is resumed after `/reload` and relog; if the story changed since, the teller is told and the position is safely reset or remapped
- [ ] **PLAY-06**: Lines over 255 bytes are split on UTF-8/word boundaries into extra prompter lines (never sent as a burst); `|` and control characters are sanitized
- [ ] **PLAY-07**: When a send is blocked (combat, instance lockdown, chat restriction) the teller sees a clear reason and the story does not silently advance
- [ ] **PLAY-08**: Nothing is ever sent automatically (no timers / auto-play)

### Teleprompter (PROMPT)

- [ ] **PROMPT-01**: Teleprompter window shows the whole story as a scrolling list with the current line highlighted and upcoming lines visible
- [ ] **PROMPT-02**: Each line shows a channel badge (say / emote / animation / note) and a byte counter warning near the 255-byte limit
- [ ] **PROMPT-03**: Teller-only notes (stage directions, background facts) are shown in the prompter in a distinct style and are never sent to chat
- [ ] **PROMPT-04**: Each story can have a background sheet (lore facts, names, sources) the teller can open while telling, to improvise and answer questions
- [ ] **PROMPT-05**: Window is movable, resizable, and its position/size persists

### Branching (BRANCH)

- [ ] **BRANCH-01**: A story can contain choice points with 2+ labelled options leading to different continuations
- [ ] **BRANCH-02**: At a choice point the prompter shows the options and the teller picks one (based on the audience's reaction); playback continues on that branch
- [ ] **BRANCH-03**: Back-navigation across a choice returns to the choice point

### Library (LIB)

- [ ] **LIB-01**: Teller can browse all stories (bundled + own) and start one
- [ ] **LIB-02**: Teller can filter/search stories by title, zone, tone/tag and faction
- [ ] **LIB-03**: Teller can ask for a random story ("pick for me") within the current filter
- [ ] **LIB-04**: Bundled stories are read-only; teller can duplicate one into their own stories to customize it

### Import (IMP)

- [ ] **IMP-01**: Teller can paste a block of text into an import window and get a story split into lines
- [ ] **IMP-02**: Import supports simple markup: emote lines (`*...*` or `/e`), say lines (default), notes (`#`), animation lines, and choice markers for branching
- [ ] **IMP-03**: Teller sees a preview (lines, kinds, byte warnings) and can set a title before saving
- [ ] **IMP-04**: Imported stories are saved to the teller's own library and persist across sessions

### Content (CONT)

- [ ] **CONT-01**: Addon ships with at least 8 original lore retellings (15–40 lines each) in the in-character storyteller voice
- [ ] **CONT-02**: Each bundled story has metadata: title, zones, faction, tone, length, author, source references (Warcraft Wiki / Wowpedia) and a background sheet
- [ ] **CONT-03**: No bundled story contains verbatim Blizzard or wiki text; stories are credited to a human editor (the project owner)
- [ ] **CONT-04**: At least one bundled story uses branching

### Release (REL)

- [ ] **REL-01**: Addon is packaged automatically (BigWigsMods packager via GitHub Actions) and published on CurseForge for WoW: Forever
- [ ] **REL-02**: Code license and separate story-content license are included; addon complies with Blizzard's UI Add-On Development Policy
- [ ] **REL-03**: Release checklist passes: outdoor send test matrix, non-ASCII 255-byte test, fresh install, cold client restart keeps saved data

## v2 Requirements

### v1.x (early follow-ups)

- **ZONE-01**: Suggest stories tagged for the zone the teller is in (never auto-open)
- **EDIT-01**: In-game editor to create, edit, reorder and delete lines and choices of own stories
- **EDIT-02**: Edit story metadata (title, zones, tone, notes, background sheet) in-game

### Later

- **VOICE-03**: NPC-speech lines via Total RP 3 format with graceful fallback for players without TRP3
- **TRP-01**: Optional Total RP 3 integration (RP name tokens, OOC warning)
- **SHARE-01**: Export/import a story as a copyable string
- **SHARE-02**: Send a story to another lmtyas user via addon messages with preview + accept
- **POLISH-01**: Pacing hint (glow after a configurable pause), opening/closing flourishes
- **CAMP-01**: Awareness of Forever's camping/campfire system (needs API research)
- **L10N-01**: UI localization beyond English

## Out of Scope

| Feature | Reason |
|---------|--------|
| Auto-play / timed playback | Violates hardware-event rule outdoors; breaks the addon and RP etiquette |
| Multiple chat messages per press | Same hardware-event rule; split lines become extra prompter lines instead |
| Fetching content from the internet in-game | WoW addons have no network access |
| Verbatim Blizzard or wiki text | Copyright / CC BY-SA obligations for a public release |
| Unreviewed AI-generated stories | RP community is sensitive to AI content; every story is human-edited |
| Audience voting UI | Teller picks branches manually; works for listeners without the addon |
| Multi-actor theatre cueing | lmtyas is a solo-teller tool |
| Sending to public channels | Spam risk; storytelling is local (/say, /e) |
| Scripting language inside stories | Security and complexity; stories are pure data |
| Embedded libraries (Ace3 etc.) in v1 | Native APIs suffice; Ace has friction on Forever |

## Traceability

| Requirement | Phase | Status |
|-------------|-------|--------|
| FND-01 | Phase 1 | Pending |
| FND-02 | Phase 1 | Pending |
| FND-03 | Phase 1 | Pending |
| VOICE-01 | Phase 1 | Pending |
| VOICE-02 | Phase 4 | Pending |
| PLAY-01 | Phase 1 | Pending |
| PLAY-02 | Phase 1 | Pending |
| PLAY-03 | Phase 2 | Pending |
| PLAY-04 | Phase 2 | Pending |
| PLAY-05 | Phase 2 | Pending |
| PLAY-06 | Phase 2 | Pending |
| PLAY-07 | Phase 2 | Pending |
| PLAY-08 | Phase 1 | Pending |
| PROMPT-01 | Phase 2 | Pending |
| PROMPT-02 | Phase 2 | Pending |
| PROMPT-03 | Phase 2 | Pending |
| PROMPT-04 | Phase 2 | Pending |
| PROMPT-05 | Phase 2 | Pending |
| BRANCH-01 | Phase 3 | Pending |
| BRANCH-02 | Phase 3 | Pending |
| BRANCH-03 | Phase 3 | Pending |
| LIB-01 | Phase 3 | Pending |
| LIB-02 | Phase 4 | Pending |
| LIB-03 | Phase 4 | Pending |
| LIB-04 | Phase 4 | Pending |
| IMP-01 | Phase 3 | Pending |
| IMP-02 | Phase 3 | Pending |
| IMP-03 | Phase 3 | Pending |
| IMP-04 | Phase 3 | Pending |
| CONT-01 | Phase 4 | Pending |
| CONT-02 | Phase 4 | Pending |
| CONT-03 | Phase 4 | Pending |
| CONT-04 | Phase 4 | Pending |
| REL-01 | Phase 5 | Pending |
| REL-02 | Phase 5 | Pending |
| REL-03 | Phase 5 | Pending |

**Coverage:**
- v1 requirements: 36 total
- Mapped to phases: 36
- Unmapped: 0

---
*Requirements defined: 2026-11-19*
*Last updated: 2026-11-19 after roadmap creation*
