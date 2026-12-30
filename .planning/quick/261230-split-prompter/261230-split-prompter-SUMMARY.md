# The prompter in four files

No change in what the player sees. `UI/Prompter.lua` (918 lines) became:

- `UI/Prompter.lua`: the window with its title bar, buttons, status row and banner.
- `UI/PrompterRows.lua`: the list of lines, their look and height, and what is in view.
- `UI/PrompterStatus.lua`: the words in the status row.
- `UI/PrompterState.lua`: puts the state of the Player into the prompter, and the buttons to the Player.

The exception for `UI/Prompter.lua` in `LONG_FILES` is gone. Left there: Import, Player, Style, Story.
