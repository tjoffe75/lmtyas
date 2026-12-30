# One window at a time

The owner found two open windows for one addon confusing, and chose the first of three proposals.

- `UI/Window.lua`: Library, Write, Settings and the prompter share one place, told from the middle of
  the upper edge, and showing one hides the others. Each keeps its own size. A place saved by beta12
  or earlier (the prompter's) is converted; the pages' own place is dropped.
- `UI/Strip.lua` (new): the strip with the story in progress and Return, on every page.
- The prompter has the way back to the Library at its left. The Send, Back and Skip keys, and a choice
  key while a choice waits, only return to the story when a page is shown.
- `/lmtyas`, the minimap button and the compartment open the prompter again when it was closed there in
  the middle of a story. Not after a new login, unless it was open at logout.
- Settings is see-through and has a line in the chosen text size, since the prompter is not in view.
- The least height of the pages is 530 (was 520), to make room for the strip.

Next: divide `UI/Prompter.lua`.
