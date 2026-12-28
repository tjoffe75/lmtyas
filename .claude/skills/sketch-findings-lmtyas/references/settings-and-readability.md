# Settings & Readability

## Design Decisions

**The Settings panel uses text size presets with defaults of 95 % and Normal (sketch 002, variant B).** The owner confirmed presets over a slider during wrap-up. The rule from 04.1 D-04 holds: readability comes first, and atmosphere never costs legibility.

The native Settings API category is named **"Let Me Tell You A Story"** and sits under AddOns (D-10). It holds:

| Setting | Control | Values | Default | Applies to |
|---------|---------|--------|---------|------------|
| Background opacity | Slider with ◀ ▶ steppers (`Settings.CreateSlider`, MinimalSliderWithSteppers look) and a percentage label | 5 % steps. Range 70-100 % (decided in 04.2 gap closure; the sketches used 30-100 %) | **95 %** | Window fill only. Text, badges, buttons, edges and glow stay fully opaque |
| Text size | Dropdown (`Settings.CreateDropdown`) | Small 11 px · **Normal 12 px** · Large 14 px | **Normal** | Prompter rows and the Background sheet (Library and Import lists are still an open question) |

Help text sits under each setting:
- "Changes the window background only. Text and buttons stay fully visible."
- "Size of the story lines in the prompter and the Background sheet."

The panel can also hold a "Reset to defaults" action.

Both settings are account-wide and validated on load. SavedVariables can be edited by users, so clamp the opacity to its range and map an unknown size to Normal, following the same rule as `UI/Window.lua`.

**Text size reflow:**
- The badge column scales with the row size (width ≈ 4 × size, so 48 px at Normal) and so does the badge font (size − 2).
- The sheet body uses size − 1, and the sheet headings use the size itself.
- The hidden `UI.measure` FontString and the extent calculator must use the same font size as the rows. Otherwise the row heights go wrong.
- Changing the size triggers a re-measure and refresh of the ScrollBox data provider.

**Readability findings (matrix, sketch 002-A):** 95 % fill with Normal 12 px is the night-telling default (the owner's 04.2 UAT found the sketch's 80 % too see-through in the live client, which supersedes the sketch default). The current gold line stays readable even over the worst-case bright scene down to low opacity, because the glow and the text are not affected by the opacity.

## CSS Patterns

```css
.lm-win   { background: rgba(12,10,8, var(--fill-alpha, .8)); }   /* only the fill uses the opacity */
.lm-row   { font-size: var(--row-size, 12px); line-height: 1.45; }
.lm-badge { width: calc(var(--row-size) * 4); font-size: calc(var(--row-size) - 2px); }
.lm-sheet-body { font-size: calc(var(--row-size) - 1px); }
```

**Lua translation:**
- Opacity: `frame.Bg:SetColorTexture(0.047, 0.039, 0.031, opacity)`. Never use `frame:SetAlpha(opacity)`, which would fade the text too.
- Text size: give the row FontStrings and `UI.measure` the same font via `fs:SetFont(path, size, flags)`, with the path from `GameFontHighlight:GetFont()`. That keeps Friz Quadrata (D-09: Blizzard fonts only). Another option is one FontObject per preset, made with `CreateFont`.

## HTML Structures

The settings mock is in `sources/002-readability-opacity-textsize/index.html` (the `.settings` panel): a category list on the left, a gold heading on the right, and label-left / control-right rows with help text underneath.

## What to Avoid

- **A text-size slider (002-C).** Fine control was not needed. Presets are simpler to validate and keep the layout predictable.
- **Using `SetAlpha` on the frame for "opacity".** It fades the text and breaks D-04.
- **A Huge (16 px) preset.** It was tested in the matrix but not chosen. The layout would need more height at the 360×240 minimum.

## Origin
Synthesized from sketch 002.
Source files: `sources/002-readability-opacity-textsize/`.
