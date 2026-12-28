# Palette & Highlight

## Design Decisions

**The "Campfire dark" palette is Ember Glow (sketch 001, variant A, chosen whole).** It won over B (Hearth Brown) and C (Forever Slate). The near-black fill keeps the gold current line at the highest contrast, and the warm edges and ember glow give the campfire feel without making the window brown.

| Token | Value (hex / CSS) | WoW Lua (0-1 floats) | Use |
|-------|-------------------|----------------------|-----|
| fill | rgb(12, 10, 8) | 0.047, 0.039, 0.031, alpha = setting (default 0.80) | Window background only (`SetColorTexture`) |
| edge | #3a2c1c | 0.227, 0.173, 0.110 | Inner 1 px window edge (001) |
| edge-title | #5a4428 | 0.353, 0.267, 0.157 | Title bar bottom line; chrome inner edge (003) |
| edge-hi | #8a6a3a / #9a7840 | 0.541, 0.416, 0.227 | Button outlines, input borders |
| ember | rgb(255, 122, 32) | 1.0, 0.478, 0.125 | Glow behind the current line / selection |
| gold text | #ffd100 | `NORMAL_FONT_COLOR` | Current line text, titles, headings, CHOICE badge |
| body text | #ffffff | `HIGHLIGHT_FONT_COLOR` | Upcoming lines, list rows |
| note text | #b9ab8c | 0.725, 0.671, 0.549 | NOTE rows (no italics, 02 D-07) |
| muted | #c8bfae | 0.784, 0.749, 0.682 | Meta text (line counts, "by ..."), ANIM token text |
| sent alpha | 0.45 | `UI.PASSED_ALPHA = 0.45` (unchanged) | Already-sent rows |
| status | white / `RED_FONT_COLOR` / `ORANGE_FONT_COLOR` / `GRAY_FONT_COLOR` | unchanged `COLORS` in UI/Prompter.lua | Status line kinds |

**Badge colours follow the chat colours**, so a badge looks like what the players will see:
- SAY → white (`ChatTypeInfo.SAY`, 1,1,1)
- EMOTE → orange (1, 0.5, 0.25)
- ANIM → pale gold #e0b060 (0.878, 0.690, 0.376)
- CHOICE → `NORMAL_FONT_COLOR`
- NOTE → `GRAY_FONT_COLOR`
- Choice option numbers → gold

**There is one highlight primitive, the ember glow, used everywhere (sketch 004, variant A, Uniform).** It marks:
- the prompter's current line, together with the gold text (02 D-01, 04.1 D-05)
- the selected Library story row
- the selected Import preview row

Group headers ("Your stories", "Bundled", zone names), the detail-panel title and the Background sheet headings are **plain gold text**, with no plaque and no rule.

**The note run before the current line stays undimmed** (02 D-07a). The sent dimming applies only to rows that were actually passed.

## CSS Patterns

```css
/* Ember glow: current line AND any selected row (001-A, 004-A) */
.lm-row.ph-current, .srow.sel, .prow.sel {
  background: radial-gradient(ellipse 90% 140% at 20% 50%,
              rgba(255,122,32,0.28), rgba(255,122,32,0.08) 60%, transparent 85%);
  box-shadow: 0 0 14px rgba(255,122,32,0.18);
}
.lm-row.ph-current .lm-text { color: #ffd100; text-shadow: 0 0 8px rgba(255,150,40,0.35), 1px 1px 0 #000; }
.lm-row.ph-sent { opacity: 0.45; }
```

**Lua translation (no texture files, D-08):**
- The glow is a BACKGROUND-layer texture on the row. Use `SetColorTexture(1, 0.478, 0.125, 1)` with a horizontal gradient: `tex:SetGradient("HORIZONTAL", CreateColor(1,0.478,0.125,0.28), CreateColor(1,0.478,0.125,0))`. This replaces today's flat `row.Highlight:SetColorTexture(1, 0.82, 0, 0.12)` in UI/Prompter.lua and `(1, 0.82, 0, 0.18)` in UI/Library.lua.
- A radial falloff is not available from `SetColorTexture`. If a softer look is wanted, add a second, shorter gradient texture, or a Blizzard glow atlas whose existence is verified in wow-ui-source `forever`.
- The text glow (text-shadow) has no direct equivalent. Use `SetShadowColor(0,0,0,1)` plus `SetShadowOffset(1,-1)`. The gold colour carries the emphasis.

## HTML Structures

```html
<div class="lm-row kind-say ph-current">     <!-- kind-{say|emote|anim|note|choice}, ph-{sent|note-run|current|upcoming} -->
  <span class="lm-badge">SAY</span>         <!-- 48 px column at Normal size; scales with text size -->
  <span class="lm-text">The marshals of Stormwind lost their patience...</span>
  <button class="lm-btn lm-edit">Edit</button>  <!-- only on the current say/emote row -->
</div>
```

## What to Avoid

- **A warm brown fill (001-B, Hearth Brown).** It lowered the contrast of the gold text, and the window looked brown rather than like night.
- **Filled pill badges (001-B).** They were heavy and drew the eye away from the line text.
- **A neutral slate fill with only an edge marker (001-C).** It read as stock UI with no campfire feel, and the thin marker was weak at a glance.
- **A tiered highlight (004-B), with ember reserved for the prompter and a gold wash for tool selections.** It was rejected in favour of one consistent highlight.
- **Plaque headings in lists or panes (004-C).** Too decorated. The plaque belongs only to window title bars (see window-chrome-and-controls.md).

## Origin
Synthesized from sketches 001 and 004.
Source files: `sources/001-prompter-campfire-dark/`, `sources/004-library-import-coherence/`, `sources/themes/campfire-a.css`.
