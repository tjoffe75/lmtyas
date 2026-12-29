# Summary: a calmer telling window

Built as in sketch 010, variant B. Tested in the game and approved by the owner 2026-12-29.

## What changed
- Every line has a number (the same as in the counter and the status line) and a rule under it. A line that wraps has one of each. Notes begin with "Note:" and have no number.
- The current line and the options of a choice are 2 px larger. The question of a choice is no longer lit.
- An animation reads "Name laughs." instead of one word.
- Rehearse, Restart, Settings and Key bindings are in the menu. End rehearsal is also in the banner.
- The reading line is at the foot of the Send button.
- Default size 440 x 430, least size 360 x 300 (was 420 x 380 and 360 x 240). A saved window below the least size grows to it.

## Checked
luatest (also release mode), luacheck, check_static, unittest, check_verbatim and the simulator: no failures.

## Could not be checked in the simulator (looked at in the game)
- The space under a wrapped line: the simulator may measure the text a little too high.
- The height of the row while editing: the simulator does not lay it out again.
- The menu, and the title that ends in "..." at the least width.

## Published
v1.0.0-beta7 on 2026-12-29 (CI run 52501587392), together with 261229-door.
