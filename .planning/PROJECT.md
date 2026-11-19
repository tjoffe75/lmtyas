# Let Me Tell You A Story (lmtyas)

## What This Is

A World of Warcraft addon for **WoW: Forever** aimed at roleplayers. When players gather around a campfire, the storyteller opens a teleprompter window and tells a story at their own pace: each button/key press sends the next line as `/say`, `/e` or an emote, and the teller can skip, edit or improvise lines live. The addon ships with original, lore-grounded stories and lets players write, import and share their own.

## Core Value

At the campfire, the storyteller can deliver a story smoothly, line by line, in their own rhythm — with the full text in front of them and one press to send the next line in character.

## Requirements

### Validated

(None yet — ship to validate)

### Active

**v1 — playable core**
- [ ] Teleprompter window shows the current story, the current line and what comes next
- [ ] "Send next" button and keybind send the next line (one hardware event = one chat message)
- [ ] Lines can be `/say`, `/e` (emote text) or a built-in emote/animation (e.g. `/sit`, `/point`)
- [ ] Teller can jump to any line, skip, go back, and edit a line before sending
- [ ] Story library: browse/select stories; at least a few bundled stories to test with
- [ ] Progress is remembered (SavedVariables) so a story can be resumed after `/reload`
- [ ] English UI; story text in any language

**Later milestones**
- [ ] In-game editor to write and save own stories
- [ ] Import: paste a block of text and split it into lines automatically
- [ ] Branching stories: choice points; teller picks the branch based on the audience's reaction
- [ ] Share stories with other players who have lmtyas (addon messages)
- [ ] Zone-aware suggestions: propose stories tied to the zone you're in
- [ ] Bundled library of original lore retellings with source references (Wowpedia/Warcraft Wiki)
- [ ] Possible integration with common RP addons (e.g. Total RP 3) — to be researched

### Out of Scope

- Automatic playback of a whole story without input — Blizzard requires a hardware event for `SAY`/`YELL` outdoors; automating it would break rules and the addon
- Fetching content from the internet in-game — WoW addons have no network access
- Verbatim copies of Blizzard text (in-game books, quest text) — copyright risk for a public CurseForge release; we write original retellings instead
- Audience voting UI in v1 — the teller chooses branches manually; voting may be revisited later
- Swedish/other UI localizations in v1 — English only for now

## Context

- **Game flavor:** WoW: Forever runs on the **modern retail client (12.0 API)**, not the Classic client. TOC uses `## Interface: 16001`; flavor-specific TOC suffixes `_Forever.toc` / `_Camelot.toc` exist (preferred suffix to be confirmed in research). Verify in-game with `/dump select(4, GetBuildInfo())`.
- **Chat restriction:** `SendChatMessage` with `SAY`/`YELL`/`CHANNEL` must be triggered by a hardware event when in the outdoor world (since 8.2.5). Whether `EMOTE` is also restricted must be tested. This shapes the whole UX: one press → one line.
- **Patch 12.0 addon restrictions** ("instance restrictions", secret values) may affect what addons can do; research needed.
- **RP ecosystem:** RP players commonly use addons like Total RP 3 (MSP protocol); unknown what Forever RP communities use.
- **Stories:** bundled stories should be original retellings of in-game lore told in a character's voice, researched at build time and credited to sources.
- **Owner:** solo developer (tjoffe75), plays WoW Forever with an RP group; repo github.com/tjoffe75/lmtyas (private for now).

## Constraints

- **Tech stack:** Lua + WoW FrameXML/XML, no external runtime — it's what the client loads
- **Compatibility:** WoW: Forever client, Interface 16001 — the only target flavor
- **Platform rules:** must comply with Blizzard UI Add-On Development Policy (free, readable code) — required for CurseForge publishing
- **Chat API:** one chat message per hardware event outdoors — enforced by the client
- **Content licensing:** bundled stories must be original text — public distribution
- **Libraries:** prefer no or minimal embedded libs (Ace3 only if clearly justified) — keep the addon light and easy to maintain

## Key Decisions

| Decision | Rationale | Outcome |
|----------|-----------|---------|
| Teleprompter + "send next" (both modes combined) | Satisfies hardware-event rule and gives the teller control over pacing and improvisation | — Pending |
| Teller picks branches manually (no voting) | Works even when listeners don't have the addon | — Pending |
| Publish on CurseForge, English UI | Target the wider Forever RP community | — Pending |
| Original lore retellings with sources, not copied text | Avoid copyright issues; keep lore authenticity | — Pending |
| v1 = teleprompter core only | Get a playable campfire experience first; editor/import/sharing/branching later | — Pending |

## Evolution

This document evolves at phase transitions and milestone boundaries.

**After each phase transition** (via `/gsd-transition`):
1. Requirements invalidated? → Move to Out of Scope with reason
2. Requirements validated? → Move to Validated with phase reference
3. New requirements emerged? → Add to Active
4. Decisions to log? → Add to Key Decisions
5. "What This Is" still accurate? → Update if drifted

**After each milestone** (via `/gsd-complete-milestone`):
1. Full review of all sections
2. Core Value check — still the right priority?
3. Audit Out of Scope — reasons still valid?
4. Update Context with current state

---
*Last updated: 2026-11-19 after initialization*
