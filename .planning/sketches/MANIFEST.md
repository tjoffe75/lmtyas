# Sketch Manifest

## Design Direction
"Campfire dark" for phase 04.1: a dark panel with warm amber and ember accents that stays readable at night and doesn't hide the scene. The look must feel native to WoW: Forever (owner: "keep the theme as close to Forever as possible"). There is one look and no theme switcher. Readability during a live telling beats atmosphere. The current line keeps its gold text and gains a soft ember highlight. Blizzard fonts only, and no texture files.

## Reference Points
- WoW: Forever 1.60.1 reskinned stock UI (Gethe/wow-ui-source branch `forever`)
- The current lmtyas UI (`BasicFrameTemplateWithInset`, `UIPanelButtonTemplate`, Friz Quadrata FontObjects)
- Source: `.planning/phases/04.1-gui-design/04.1-CONTEXT.md` D-01..D-10

## Sketches

| # | Name | Design Question | Winner | Tags |
|---|------|----------------|--------|------|
| 001 | prompter-campfire-dark | Which fill, accent and current-line treatment feels native and readable? | **A: Ember Glow** | prompter, palette, current-line |
| 002 | readability-opacity-textsize | Does the current line stay readable at every opacity and text size? Which defaults? | **B: presets; default 80 %, Normal 12 px** | readability, settings |
| 003 | chrome-buttons | Thin chrome from Forever pieces: title bar, close, button style | **B: Forever metal corners** | chrome, buttons |
| 004 | library-import-coherence | Do Library, sheet viewer and Import read as one family with the prompter? | **A: Uniform (ember everywhere)** | library, import, coherence |
| 005 | first-time-experience | How do the welcome window, rehearsal, visible key and Back/Skip fit at 360 px? | **Approved as drawn** | welcome, rehearsal, prompter |
| 006 | everyday-clarity | How do row hints, the end of a story, the More menu, folded Details and the gear fit at minimum width? | **Approved as drawn** | prompter, library, import |
| 007 | closer-to-the-audience | How do replies, the reading line, Tonight, favourites and the zone group fit at minimum size? | Approved 2026-12-28 | prompter, library, settings |
| 008 | at-the-fire | How do the offer at the fire and copy as text fit the look? | Approved 2026-12-28, without the listener's name | offer, prompter, library, import, settings |
| 009 | cleaner-look | How does the addon become calmer, the Library above all? | **A: Two pages** (approved in the game 2026-12-29). Replaces the chrome of 003 | library, prompter, chrome |
| 010 | telling-window | How does the telling window become calmer, and how is a wrapped line kept apart from the next one? | **B: The script** (approved in the game 2026-12-29) | prompter |
| 011 | writing-help | How does a teller learn what can be written in an own story, without leaving the text? | **C: A panel beside the window** | import |
| 012 | moving-between-windows | How does a teller get from one window to another without getting lost? | Waiting for the owner. Suggested: A, one main window | library, import, settings, prompter |

## Overall Direction (after 001-004)
- **Palette (001-A Ember Glow):** fill rgb(12,10,8), warm-brown edges (#3a2c1c, #5a4428, #8a6a3a), ember rgb(255,122,32). Gold current text uses NORMAL_FONT_COLOR. Badge colours follow chat: SAY white, EMOTE (1, 0.5, 0.25), ANIM pale gold, CHOICE gold. Notes are #b9ab8c and sent lines are at alpha 0.45.
- **Highlight (001-A + 004-A):** one radial ember glow marks the current line and every selection, in all windows.
- **Settings (002-B):** background opacity slider (fill only, 5 % steps, default 80 %) and text size presets Small 11 / Normal 12 / Large 14 (default Normal), for the prompter and the Background sheet.
- **Chrome (003-B):** double edge, gold metal corner caps, framed title plaque, red Blizzard-style close button, gold scrollbar thumb. Buttons are dark with a gold outline.
- **Open for the UI-SPEC:** map the chrome to Forever atlases (verify in wow-ui-source `forever`), set the opacity slider's minimum, decide whether text size also applies to the Library and Import lists. Presets (B) over the slider were confirmed at wrap-up.
