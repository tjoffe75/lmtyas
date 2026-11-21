# Phase 4: Bundled Lore Library - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md. This log preserves the alternatives considered.

**Date:** 2026-11-21
**Phase:** 04-bundled-lore-library
**Areas discussed:** Story roster & voice, Filters & pick-for-me, Duplicate to customize, Metadata & sources display

---

## Story roster & voice

| Question | Options | Selected |
|----------|---------|----------|
| Storyteller | Generic wanderer / Per-story narrator / One named persona | Generic wanderer |
| Roster | Roadmap 8 / Roadmap 8 + extras / Let me pick | Free text: roadmap 8, plus support for the teller's race so they can tell it as if their character took part |
| Race support | Light race flavor / Eyewitness per race / Eyewitness where it fits / Light + filter | Light race flavor |
| Basis | Race with faction fallback / Race only / Faction only | Race, fallback faction |
| Branching | 2-3 / exactly 1 / most | 2-3 stories |
| Review | Claude drafts, owner approves / Owner writes, Claude checks | Claude drafts, owner approves |
| Variants in own imports | Bundled only / Also import markup | Bundled only |
| Race override | "Tell as" setting / always game race | "Tell as" setting |

**Notes:** The owner replied "ja" to a multi-option clarification, so the question was re-asked with explicit options.

## Filters & pick-for-me

| Question | Options | Selected |
|----------|---------|----------|
| Filter UI | Search + 3 dropdowns / Search + one Filter menu | Search + 3 dropdowns |
| Pick for me | Select + scroll / Start right away | Select + scroll |
| Own-story scope | Search all, dropdowns bundled-only / Everything applies to all | Search all, dropdowns bundled-only (later revised) |
| Persist | Session only / Saved | Session only |
| Faction filter meaning | Story's home side / Skip | Free text: the addon should detect the teller's race and offer stories from that; imported stories should be sortable and groupable, not one list |
| Own metadata entry | Import fields / Markup header / Both | Import fields |
| Grouping | Group-by selector / Always zone / Own folders | Group-by selector (default Source) |
| Suits my character | Checkbox / "For you" top group / Both | Both |

**Notes:** Because own stories now get metadata, the dropdowns apply to all stories. This revises the earlier answer.

## Duplicate to customize

| Question | Options | Selected |
|----------|---------|----------|
| What duplicate gives | Own story as markup, opens import / Copy only | Own story as markup, opens import |
| Race variants in copy | Freeze to current race / Neutral version | Freeze to current race |
| Contents | Everything / Lines only | Everything |

## Metadata & sources display

| Question | Options | Selected |
|----------|---------|----------|
| Detail | Short row + detail panel / Tooltip | Short row + detail panel |
| Sources | In background sheet / Also in detail panel | In background sheet |
| Tone | Fixed list + free tags / Free tags only | Fixed list + free tags |
| Length | Lines + est. minutes / Lines only | Lines + est. minutes |

## Claude's Discretion

- Variant-line data shape and race tokens; tone list; minutes estimate; which stories branch; "suits" default rule; For-you de-duplication; window sizing; where "Tell as" lives.

## Deferred Ideas

- Variant markup in import; eyewitness-per-race versions; extra roster topics; persisted filters; ZONE-01.
