---
sketch: 004
name: library-import-coherence
question: "With Ember Glow (001), the 80 %/Normal defaults (002) and metal-corner chrome (003), do the Library, Background viewer and Import read as one family with the prompter, and what marks a selection outside the prompter?"
winner: "A"
tags: [library, import, viewer, coherence, selection, phase-04.1]
---

# Sketch 004: Library, viewer and Import coherence

## Design Question
All windows share the frame, palette, buttons and fonts (D-06). The open question is how far the ember accent reaches. Should the selected Library row or Import preview row glow like the prompter's current line? Or should the ember mean only "this is what gets sent"? And should section headings reuse the chrome's title plaque?

## How to View
open .planning/sketches/004-library-import-coherence/index.html

Use the screen buttons in the top bar to switch between **Library + Background viewer + prompter** and **Import + prompter**.

## Variants
- **A: Uniform**: the ember glow marks the selection in every window.
- **B: Tiered**: only the prompter's current line glows. Tool windows use a gold wash with a gold hairline, and group headers get a thin gold rule.
- **C: Plaques**: B, plus every section heading (Library groups, detail title, Import panes, Background headings) uses the framed title plaque.

## What to Look For
- With the Library and prompter side by side, does your eye still go straight to the line you'll send?
- Does the dense Library (two filter rows at 560 wide, detail panel, five action buttons) feel calm or cluttered?
- In Import, type in the paste box. Try a bad `-> x @nowhere` to see an error row. Click a preview row to jump to its line.
- The real layout must keep the WR-02/WR-03 fixes: the filter row fits at a minimum width of 480, and buttons are sized from their text.

## Outcome
**Winner: A (Uniform).** Every window uses the same ember glow for its selection or current item: the Library row, the Import preview row and the prompter's current line. Group headings and section headings are plain gold text, with no rule and no plaque. The windows share one family: Ember Glow palette, metal-corner chrome, gold-outlined buttons and Friz FontObjects. The UI-SPEC can define a single "selected/current" highlight primitive and reuse it everywhere.
