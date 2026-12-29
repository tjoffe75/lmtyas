# Quick task 261229-door: which window the addon opens

**Decided by the owner 2026-12-29. Not yet tested in the game.**

- `/lmtyas`, the minimap button and the AddOn Compartment go through `ns.ToggleMain` (Core/Entry.lua): if the prompter or the Library is open, both close. Otherwise the prompter opens in the middle of a story or a rehearsal, and the Library in every other case.
- The Show / hide key always means the prompter, since it is used while telling.
- `/lmtyas library` and the buttons between the windows are unchanged.

Checked by tests/front_door_spec.lua and the simulator.
