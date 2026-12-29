---
status: complete
---
# Summary: everything from the code and UX review

**Not tested in the game yet.** Four commits, nothing published.

## Faults
- Background and Help are docked where there is room: right, left, or over the window (`Style.Dock`).
- Send reads "Yell next line" and the line is red when it is a yell.
- An echo that sounds like the sent line counts as heard (`Util.SoundsAlike`). Whether the client slurs lines sent by addons is not known.
- README no longer mentions "Here in" and "Only favourites".

## For the teller
- Drafts are saved at logout (`LMTYAS_DB.drafts`).
- Own stories have About (`meta.summary`). Duplicate, export and import keep it.
- Setting: Escape closes the prompter, on by default.
- The question to ask is white and large. Button text is white; gold is for titles and what is chosen. Tonight, Favourite, Background and More have an outline.
- The starter story reads "Start here" in the list and has a summary.
- No "bytes" or "SAY" in what the teller reads.

## Code
- `Parse.Run` is a Reader with one method for each kind of line. `Story.Validate`, the prompter's rows and `UI:Refresh` are split.
- `Style.TextButton`, `Style.Text`, `Style.TooltipLines` and `Style.Movable` replace the copies in each window.
- Player is always called with a colon. Unused functions are gone. `Player:PendingCount` stays, for the tests.
- Comments hold no plan numbers. Actions in ci.yml are pinned to commits.

## Checked
- luatest (also release mode), check_static, luacheck, unittest, check_verbatim: no failures.
- Simulator: 36 runs, no failures; the pictures were looked at.

## Could not be checked here
- The pinned actions run for the first time at the next push. check_package needs the zip from that run.
- In the game: slurred lines when drunk, drafts after a real logout, Escape with the setting off.

## After the first look in the game
- The owner did not find Details: the button stood to the right, and the fields opened to the left and pushed the text down. The right half of Write is now two tabs, Preview and Details, and nothing moves.

## The last of the tidying
- `Style.Button`, the Settings page of the game, `BuildPreview` and its rows are split. The measures of the Write page have names.
- Tests and tools hold no plan numbers either.
- `tools/check_static.py`, also in CI, stops functions over 60 lines in the addon and plan numbers in comments.
