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
| 004 | library-import-coherence | Do Library, sheet viewer and Import read as one family with the prompter? | — | library, import, coherence |
