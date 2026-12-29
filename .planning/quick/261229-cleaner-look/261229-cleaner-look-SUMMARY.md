# Summary: a calmer look

Built as in sketch 009, variant A. Tested in the game and approved by the owner 2026-12-29.

## What changed
- **Style:** thin edge, no corner caps or plaque, own close button. One filled button per window; secondary buttons are text only.
- **Library:** list on the left, story page on the right. Tabs: All, Nearby, Tonight, Favourites, Yours. Zone, tone, faction, "only for my race or faction" and Group by are in the Filter menu. Least size 620 x 520.
- **Prompter:** story title in the bar, progress line under it, Restart in the bottom row.
- **Background:** quiet headings, names and questions in gold.

## Moved or gone
- The groups "For you", "Here in your zone" and "Tonight" are gone. The filter for race and faction and the two tabs replace them.
- A saved window smaller than the new least size grows to it.

## Checked
- luatest (also release mode), luacheck, check_static, unittest, check_verbatim: no failures.
- Simulator: every bundled story fits on the page at the least size.

## Could not be checked in the simulator (left to the game test)
- The submenus of Filter.
- Gold words in Background: the simulator draws only one colour in an edit box.
- FitPage: the simulator ignores SetMaxLines, so the shortened summary is only tested in luatest.
- How strong the glow and the button gradient look.

## Published
v1.0.0-beta5 on 2026-12-29 (CI run 52481503563). The published zip matches the tag.

The run for `main` on the same commit failed: the packager skips a branch build when the commit has a tag, so the parity check had no zip. Push `main` first and the tag when that run is done.
