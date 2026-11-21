---
sketch: 001
name: prompter-campfire-dark
question: "Within Campfire dark, which fill, accent and current-line treatment makes the prompter feel native to Forever and stay readable at night?"
winner: "A"
tags: [prompter, palette, current-line, chrome, phase-04.1]
---

# Sketch 001: Prompter, Campfire dark

## Design Question
Which Campfire dark variant should the prompter use? Each variant sets a fill shade, an accent hue, a style for the current line (glow, bar or marker), badge colours and a button style. The phase 04.1 rules apply: feel native to Forever (D-02), readability first (D-04), and a gold current line with an ember highlight (D-05).

## How to View
open .planning/sketches/001-prompter-campfire-dark/index.html

## Variants
- **A: Ember Glow**: near-black fill and a thin warm edge. A radial firelight glow sits behind the gold current line. Badges use the chat colours. Buttons are dark with a gold outline.
- **B: Hearth Brown**: warm brown fill and a double gold-brown edge. The current line sits on a solid ember bar. Badges are filled pills. Buttons copy Blizzard's red panel button.
- **C: Forever Slate**: neutral slate fill and a grey metal edge, close to the stock client frames. The current line has a thin ember marker on the left. Buttons are flat grey.

## What to Look For
- Does the gold current line stand out at once, even with **Bright/busy scene** on and **Fill opacity** turned down?
- Do sent lines (dimmed) and notes still read clearly against each fill? The note just before the current line stays undimmed (D-07a).
- Which variant feels like WoW: Forever and not like a foreign skin?
- Try the docked sheet, Edit on the current line, and the choice at the end (Space or keys 1-3).

## Notes
- The browser has no Friz Quadrata, so a serif stands in for it. Sizes are WoW UI px from `UI.lua`.
- Glows and bars are CSS here. In the addon they map to `SetColorTexture` or gradients plus atlas pieces (D-08: no texture files).

## Outcome
**Winner: A (Ember Glow), taken whole.** It has a near-black fill (12,10,8), a thin warm-brown edge (#3a2c1c / #5a4428), a radial ember glow behind the gold current line, badges in the chat colours (SAY white, EMOTE orange, ANIM pale gold, CHOICE gold), and dark buttons with a gold outline and a warm inner glow on the primary button. Later sketches build on this winner (`../themes/campfire-a.css`).
