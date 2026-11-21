# Window Chrome & Controls

## Design Decisions

**The chrome is "Forever metal corners" (sketch 003, variant B).** It won over A (Hairline, a quiet 1 px edge) and C (Borderless ember, an almost invisible frame). It reads as the most "stock WoW" option, which follows the owner's rule: "keep the theme as close to Forever as possible" (04.1 D-02). It replaces `BasicFrameTemplateWithInset` on all windows: prompter, docked sheet, Library, Library sheet viewer and Import (D-06, D-07).

| Part | Spec |
|------|------|
| Inner edge | 1 px #5a4428 (0.353, 0.267, 0.157) |
| Gap + outer edge | 2 px black (#1a120a) gap, then a 1 px #4a3620 (0.290, 0.212, 0.125) outer line, plus a 1 px black hairline outside everything |
| Corner caps | Gold #d0a850 (0.816, 0.659, 0.314). An L-shape at each of the 4 corners, arms 14 px long and 2 px thick, sitting on the outer edge |
| Title bar | 26 px high. Vertical gradient #24190e → #0e0a06, bottom line 1 px #8a6a3a |
| Title plaque | Centred around the title text. Padding 2 px × 18 px, 1 px border #6a5030, fill gradient #3a2814 → #1a1008. Text `NORMAL_FONT_COLOR`, 12 px, black shadow |
| Close button | 20 × 20, 4 px from the top-right. Red gradient #b02010 → #6a0c06, 1 px gold border #c8a040, white ×, brighter on hover. **Prefer the stock `UIPanelCloseButton` or the Forever close-button template/atlas, if it exists in 1.60.1.** |
| Scrollbar | 10 px wide. Dark track #0a0806 with a #3a2c1c left line, gold thumb (gradient #8a6a3a → #c8a050 → #8a6a3a). Keep `MinimalScrollBar` and restyle its thumb if possible. |
| Resize grip | Bottom-right, two diagonal #9a7840 strokes, full opacity |

**Buttons (from 001-A, unchanged by 003):**

| State | Look |
|-------|------|
| Normal | Fill gradient #1e1710 → #0c0906, 1 px #8a6a3a border, 2 px radius, gold text (`NORMAL_FONT_COLOR`) |
| Hover | Border #ffd100, text white, soft glow rgba(255,160,40,0.35) |
| Pressed | Moved 1 px down and brighter |
| Disabled | Grey text (`DISABLED_FONT_COLOR`) and desaturated |
| Primary (Send next line, Tell, Save) | Border #c89440 plus a faint inner ember glow rgba(255,122,32,0.25) |
| Sizes | 28 px high (prompter row), 24 px (Library and Import actions), 18-22 px small (Library, Background, Edit) |

Inputs and search boxes are dark (rgba 0,0,0,0.55) with a 1 px #8a6a3a border and a gold border on focus. Dropdowns (`WowStyle1DropdownTemplate` / MenuUtil) take the button look with a gold ▾. Their menus are near-black with an #8a6a3a border and a gold-wash hover.

## CSS Patterns

```css
.lm-win { border: 1px solid #5a4428;
  box-shadow: 0 0 0 1px #000, 0 0 0 3px #1a120a, 0 0 0 4px #4a3620, 0 8px 24px rgba(0,0,0,.7); }
.lm-win::after { /* 4 gold L-shaped corner caps */
  content:""; position:absolute; inset:-4px; pointer-events:none; --c:#d0a850;
  background:
    linear-gradient(var(--c),var(--c)) top left/14px 2px no-repeat, linear-gradient(var(--c),var(--c)) top left/2px 14px no-repeat,
    linear-gradient(var(--c),var(--c)) top right/14px 2px no-repeat, linear-gradient(var(--c),var(--c)) top right/2px 14px no-repeat,
    linear-gradient(var(--c),var(--c)) bottom left/14px 2px no-repeat, linear-gradient(var(--c),var(--c)) bottom left/2px 14px no-repeat,
    linear-gradient(var(--c),var(--c)) bottom right/14px 2px no-repeat, linear-gradient(var(--c),var(--c)) bottom right/2px 14px no-repeat; }
.lm-title-text { padding:2px 18px; border:1px solid #6a5030; background:linear-gradient(#3a2814,#1a1008); color:#ffd100; }
.lm-btn { background:linear-gradient(#1e1710,#0c0906); border:1px solid #8a6a3a; border-radius:2px; color:#ffd100; }
.lm-btn:hover { border-color:#ffd100; color:#fff; box-shadow:0 0 6px rgba(255,160,40,.35); }
```

**Lua translation (D-07, D-08):**
- Build one shared frame builder in the style module. It creates edge lines as 1 px textures (`SetColorTexture`) on BORDER/ARTWORK layers, 8 small textures for the corner caps, and a title strip with a gradient (`SetGradient("VERTICAL", ...)`).
- Check Forever atlases first (wow-ui-source `forever`, e.g. metal-frame corner and close-button atlases). Use an atlas only when it exists in 1.60.1. Otherwise draw it with colour textures.
- Buttons need a custom template or mixin that replaces `UIPanelButtonTemplate`. The template uses a gradient fill texture, 4 edge textures, a highlight texture for hover, and `SetPushedTextOffset(0, -1)`. The size rules from 04-REVIEW WR-03 still apply: Library action buttons are sized from their text.
- The geometry does not change: `ns.Window.Setup`, saved size and position, min sizes (prompter 360×240, Library min width 480 per WR-02), and the docked sheet on the right.

## HTML Structures

```html
<div class="lm-win">
  <div class="lm-title"><span class="lm-title-text">Let Me Tell You A Story</span><button class="lm-close">×</button></div>
  <!-- content: header row / list / button row / status line -->
  <div class="lm-grip"></div>
</div>
```

## What to Avoid

- **Hairline chrome (003-A).** It was quiet but did not read as a WoW window next to stock frames.
- **A borderless window with an ember title line (003-C).** It sank into the scene. The edge disappeared on bright backgrounds, and the uppercase title looked foreign.
- **Blizzard red panel buttons for all buttons (001-B).** Too loud next to the dark panel. Red is used only on the close button.
- **Custom texture files.** They are forbidden (D-08). All art comes from code or verified atlases.

## Origin
Synthesized from sketch 003 (chrome) and sketch 001 variant A (buttons).
Source files: `sources/003-chrome-buttons/`, `sources/themes/chrome-b.css`, `sources/themes/campfire-a.css`.
