---
sketch: 002
name: readability-opacity-textsize
question: "Does the Ember Glow current line stay readable at every fill opacity and text size, which defaults should ship, and should text size be presets or a slider?"
winner: "B"
tags: [readability, settings, opacity, text-size, phase-04.1]
---

# Sketch 002: Readability, opacity and text size

## Design Question
D-04 says readability comes first and D-10 adds the settings. This sketch asks three things:
1. Where does the Ember Glow look (sketch 001 winner) stop being readable?
2. Which opacity and text size should be the defaults?
3. Should the text-size setting be presets (Small/Normal/Large) or a slider?

## How to View
open .planning/sketches/002-readability-opacity-textsize/index.html

## Variants
- **A: Matrix**: a 4x4 grid of fill opacity (45/65/80/92 %) against text size (11/12/14/16 px). Each cell shows a sent line, a note, the current line and an upcoming line over the scene. A toggle switches to the worst-case bright scene. Click a cell to make it the default.
- **B: Settings, presets**: a mock of the native Settings panel ("Let Me Tell You A Story" under AddOns) with an opacity slider (with steppers) and a **Small/Normal/Large dropdown**. The prompter and docked sheet change live.
- **C: Settings, slider**: the same panel with a **text-size slider from 10 to 18 px**.

## What to Look For
- In A on the bright scene, which opacity first makes the gold line or the dimmed sent lines hard to read? That sets the slider's minimum.
- Which cell feels right as the default for a night telling?
- B or C: is three fixed sizes enough, or do you want fine control?
- The opacity setting changes only the window fill. Text and buttons always stay fully opaque.

## Outcome
**Winner: B (presets), with defaults of fill opacity 80 % and text size Normal (12 px).**
- Text size is a dropdown with three choices: Small 11 px, Normal 12 px, Large 14 px. It applies to the prompter rows and the Background sheet. Badge size and width follow the row size, so the extent calculator must re-measure.
- Background opacity is a slider with arrow buttons in 5 % steps. It changes only the panel fill. The sketch range is 30-100 %, and the UI-SPEC sets the final minimum.
- Settings panel: the native Settings category "Let Me Tell You A Story" holds both settings, a help text under each, and Reset to defaults.
- B was inferred from the owner saying "Normal" (preset wording). The owner did not explicitly choose between B and C.
