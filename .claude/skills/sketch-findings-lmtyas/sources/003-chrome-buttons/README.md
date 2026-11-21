---
sketch: 003
name: chrome-buttons
question: "Which thin chrome (frame edge, title bar, close button, scrollbar, resize corner) suits Ember Glow and feels native to Forever?"
winner: "B"
tags: [chrome, title-bar, close-button, scrollbar, buttons, phase-04.1]
---

# Sketch 003: Chrome and buttons

## Design Question
D-07 replaces `BasicFrameTemplateWithInset` with custom thin chrome built from Forever's own pieces. Which chrome should frame the Ember Glow windows? The button style was fixed in sketch 001-A. Here it appears in every state (normal, hover, pressed, disabled) next to each chrome option, so you can check that the two work together.

## How to View
open .planning/sketches/003-chrome-buttons/index.html

## Variants (side by side)
- **A: Hairline**: the chrome from sketch 001. It has a 1 px warm edge, a gradient title strip, a plain × that turns red on hover, and a thin brown scrollbar.
- **B: Forever metal corners**: a double edge with gold corner caps, a framed title plaque, and a red Blizzard-style close button. The scrollbar thumb is gold. In-game it maps to Forever frame and close-button atlases, which still need checking in wow-ui-source `forever`.
- **C: Borderless ember**: a soft shadow, an ember line under a small left-aligned title, a glowing gold ×, and a thin ember scrollbar.

## What to Look For
- Which frame still reads as "a WoW window" without crowding the scene?
- Do the buttons (gold outline) work with each chrome? Check the Library controls row too.
- Turn the bright/busy scene on: does the window edge stay clear?
- Space sends a line in all three at once.

## Outcome
**Winner: B (Forever metal corners).** The chrome has these parts:
- a double edge: 1 px #5a4428, a black gap, then a #4a3620 outer line
- gold metal corner caps (#d0a850, 14 px arms, 2 px thick)
- a 26 px title bar with a framed title plaque (gold text, #6a5030 border)
- a red Blizzard-style close button with a gold border
- a gold scrollbar thumb on a dark track

The gold-outlined buttons from 001-A stay. For the UI-SPEC: map the corners, plaque and close button to Forever atlases or templates (e.g. the stock close-button template) after checking they exist in wow-ui-source `forever`. Anything without an atlas is drawn with `SetColorTexture` (D-08).
