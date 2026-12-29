# Quick task 261229-main-window: Library, Write and Settings in one window

**Built 2026-12-29 after sketch 012 A. The help and the race buttons are tested in the game. Not confirmed yet: search in the Library, the Settings page, the Library button in the prompter and the new animations.**

- `UI/Main.lua`: three frames share place, size and a row of tabs, and showing one hides the others. The place is the one the Library had. The front door still opens the Library, always. Escape closes every page.
- Write (UI/Import.lua): Save and Cancel lead to the Library. Save no longer loads the story in the prompter, so it never disturbs a telling. An unsaved change survives a change of page and a closed window; only Cancel throws it away. New story leaves an edit for a new one.
- `UI/SettingsPage.lua`: changes the settings that UI/Settings.lua registers, so the page and the game's own options page agree. The game's page stays under Options > AddOns. The slash command, the prompter's menu and the minimap button open the new page, in combat too.
- Search: every word must be found, in title, tags, places, mood, side, author or summary. Words of four letters or more are also looked for in the lines. The tabs count the matches. Help has a search box. Settings has nine rows and needs none.

After the first tests in the game:

- The help was closed since before, and the word Help was easy to miss: now a button, Show help or Hide help. It works in the game.
- The race buttons were grey unless the cursor was on a line that is told. Now they can always be clicked: they take the line at the cursor or the nearest one, shown above them, and write an example when there is none. Tested in the game.
