# Quick task 261229-door: which window the addon opens

**Decided by the owner 2026-12-29: always the Library. Tested in the game and approved the same day.**

The first version opened the prompter in the middle of a story. The owner tried it and wants the Library every time.

- `/lmtyas`, the minimap button and the AddOn Compartment go through `ns.ToggleMain` (Core/Entry.lua): if the prompter or the Library is open, both close. Otherwise the Library opens, with the story in progress selected.
- Tell reads Continue for a story that is begun and not finished (`L.Continues`).
- Continue on a story in rehearsal goes back to the rehearsal. Before, Tell ended it and went live.
- "Now at" shows the line the teller stands on, as the prompter does. Before, it showed the lines told, one fewer.
- The Show / hide key always means the prompter.

Checked by tests/front_door_spec.lua, tests/rehearsal_spec.lua and the simulator. The simulator's picture does not show the list scrolled to the selected story, but its scroll position is right.
