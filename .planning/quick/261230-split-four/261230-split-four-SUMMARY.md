# The last four long files

No change in what the player sees. No file is longer than 600 lines, so the exceptions
(`LONG_FILES`) are gone from `tools/check_static.py`.

- `UI/Import.lua` (863 lines): the page, `UI/ImportPreview.lua`, `UI/ImportDrafts.lua`, `UI/ImportSave.lua`.
- `UI/Style.lua` (740): colours, fonts and windows, `UI/StyleButtons.lua`, `UI/StyleInputs.lua`.
- `Core/Story.lua` (722): the model, `Core/StoryCheck.lua` (is a story right).
- `Core/Player.lua` (775): sending and moving, `Core/Cursor.lua` (the state, and saving it),
  `Core/PlayerResume.lua`, `Core/PlayerEcho.lua`. The state was local to one file and is now
  `ns.Cursor`; a new check lets only the Player's files use it.
