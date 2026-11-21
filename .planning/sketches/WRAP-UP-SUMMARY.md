# Sketch Wrap-Up Summary

**Date:** 2026-11-21
**Sketches processed:** 4
**Design areas:** Palette & highlight, Window chrome & controls, Settings & readability
**Skill output:** `./.claude/skills/sketch-findings-lmtyas/`

## Included Sketches
| # | Name | Winner | Design Area |
|---|------|--------|-------------|
| 001 | prompter-campfire-dark | A: Ember Glow | Palette & highlight; Window chrome & controls (buttons) |
| 002 | readability-opacity-textsize | B: presets; default 80 %, Normal 12 px | Settings & readability |
| 003 | chrome-buttons | B: Forever metal corners | Window chrome & controls |
| 004 | library-import-coherence | A: Uniform (ember everywhere) | Palette & highlight |

## Excluded Sketches
| # | Name | Reason |
|---|------|--------|
| — | — | None excluded |

## Design Direction
Campfire dark, as close to WoW: Forever as possible. A near-black panel with warm-brown edges and Forever-style metal-corner chrome. Gold text marks the current line and titles. One soft ember glow marks the current line and every selection across the prompter, Library and Import. Readability comes first: the opacity setting changes only the fill.

## Key Decisions
- **Palette:** fill rgb(12,10,8) @ 80 %, edges #3a2c1c/#5a4428/#8a6a3a, ember rgb(255,122,32), gold `NORMAL_FONT_COLOR`, notes #b9ab8c, sent alpha 0.45. Badges use the chat colours.
- **Chrome:** double edge, gold corner caps, 26 px title bar with a plaque, red close button, gold scrollbar, dark gold-outlined buttons (hover = gold border and glow).
- **Typography:** Blizzard Friz Quadrata FontObjects. 12 px rows (Normal), 10 px labels, 16 px titles.
- **Settings:** native category with an opacity slider (5 % steps) and a text size dropdown Small 11 / Normal 12 / Large 14. The owner confirmed presets.
- **Open for the UI-SPEC:** Forever atlas mapping (verify in wow-ui-source `forever`), the opacity minimum, and the scope of text size for the Library and Import lists.
