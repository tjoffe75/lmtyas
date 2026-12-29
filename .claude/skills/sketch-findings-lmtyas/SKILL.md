---
name: sketch-findings-lmtyas
description: Validated "Campfire dark" design decisions for lmtyas (phase 04.1 GUI restyle): palette, ember highlight, Forever metal-corner chrome, button states, Settings (opacity and text size), with Lua/FrameXML translations. Load when writing the 04.1 UI-SPEC or building or reviewing any lmtyas window styling.
---

<context>
## Project: lmtyas (Let Me Tell You A Story, a WoW: Forever teleprompter addon)

"Campfire dark": a dark panel with warm amber and ember accents that stays readable at night and doesn't hide the scene. It must feel native to WoW: Forever. The owner's words: "keep the theme as close to Forever as possible". There is one look and no theme switcher. Readability during a live telling beats atmosphere. Blizzard fonts only, no texture files: everything is drawn with `SetColorTexture` or gradients plus verified Forever atlases.

References: the WoW: Forever 1.60.1 stock UI (Gethe/wow-ui-source branch `forever`), the current lmtyas UI, and `.planning/phases/04.1-gui-design/04.1-CONTEXT.md` (D-01..D-10).

Sketch sessions wrapped: 2026-11-21
</context>

<design_direction>
## Current look (sketch 009, approved in the game 2026-12-29)

This replaces the chrome, button and Library decisions below wherever they differ. `UI/Style.lua` is the source of truth.

- **Windows:** one thin edge, no corner caps, no title plaque. Title to the left, own flat close button.
- **Buttons:** one filled (primary) button in most windows. Normal buttons have a thin outline. Secondary buttons are text only.
- **Highlight:** the ember fade has a 2 px ember bar at its left edge.
- **Library:** list to the left, story page to the right. Tabs for All, Nearby, Tonight, Favourites and Yours. Filters and Group by in one menu. Row controls only on hover.
- **Prompter:** story title in the bar, progress line under it, Rehearse and Restart in the bottom row.
- **Background:** quiet headings, names and questions in gold.

## Overall Direction

- **Palette (Ember Glow):** near-black fill rgb(12,10,8) with an adjustable opacity (default 95 %). Warm-brown edges (#3a2c1c / #5a4428 / #8a6a3a). Ember accent rgb(255,122,32). Gold (`NORMAL_FONT_COLOR`) for the current line, titles and headings. White body text. Notes in #b9ab8c. Sent rows at alpha 0.45.
- **One highlight primitive:** a soft ember glow behind the row marks the prompter's current line and every selection (Library story, Import preview row). Headings are plain gold text.
- **Badges in chat colours:** SAY white, EMOTE orange (1, 0.5, 0.25), ANIM pale gold, CHOICE gold, NOTE grey.
- **Chrome (Forever metal corners):** double edge, gold L-shaped corner caps, a 26 px title bar with a framed title plaque, a red Blizzard-style close button and a gold scrollbar thumb. It replaces `BasicFrameTemplateWithInset` on all five windows.
- **Buttons:** dark gradient, 1 px gold-brown outline, gold text. On hover, a gold border and a soft glow. Primary buttons get a faint inner ember glow.
- **Typography:** Friz Quadrata via Blizzard FontObjects. Rows are 12 px at Normal, labels 10 px, titles 16 px. No italics. Emphasis comes from colour and size.
- **Settings:** a native category "Let Me Tell You A Story" with background opacity (fill only, 5 % steps, default 95 %, minimum 70 %) and text size presets Small 11 / Normal 12 / Large 14 (default Normal) for the prompter and the Background sheet.
- **Unchanged behaviour:** the engine, the current-line and dimming meaning, the undimmed note run, the docked sheet, resizable windows with saved geometry, MenuUtil, ScrollBox, and the confirm, keybind and button flows. The WR-02/WR-03 Library fixes still apply.
</design_direction>

<findings_index>
## Design Areas

| Area | Reference | Key Decision |
|------|-----------|--------------|
| Palette & highlight | references/palette-and-highlight.md | Ember Glow palette. One ember glow for the current line and all selections. Chat-coloured badges. |
| Window chrome & controls | references/window-chrome-and-controls.md | Forever metal corners chrome. Dark, gold-outlined buttons with their states. |
| Settings & readability | references/settings-and-readability.md | Opacity changes the fill only (default 95 %). Text size presets, default Normal 12 px. |

## Theme

The CSS tokens are in `sources/themes/default.css`, with the winners in `sources/themes/campfire-a.css` (palette and highlight) and `sources/themes/chrome-b.css` (chrome). `sources/themes/lmtyas-mock.js` and `lmtyas-mock.css` are the shared interactive prompter mock, which uses real copy and the Hogger story.

## Source Files

The original sketch HTML (all variants, winner marked ★) is preserved in `sources/NNN-*/index.html`. Open them in a browser for side-by-side reference.

## Still open (decide in the UI-SPEC)

- Map the corners, title plaque and close button to Forever atlases or templates, and verify each one exists in wow-ui-source `forever`.
- Opacity minimum: decided 70 % (04.2 gap closure, owner UAT: 80% too see-through).
- Whether text size also applies to the Library and Import lists.
</findings_index>

<metadata>
## Processed Sketches

- 001-prompter-campfire-dark
- 002-readability-opacity-textsize
- 003-chrome-buttons
- 004-library-import-coherence
</metadata>
