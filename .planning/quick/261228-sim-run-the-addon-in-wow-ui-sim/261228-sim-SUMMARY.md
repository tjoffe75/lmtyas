---
status: complete
---

# Quick 261228-sim: Run the addon outside the game before every test build

`python tools/sim_check.py` builds a dev zip, unpacks a copy and runs it in wow-ui-sim 0.1.43 (Forever package) with the installed game's own interface files. 13 runs, about 40 seconds.

## What it covers
- Lua errors while the addon loads and while its windows are used.
- Behaviour: the box at the fire, one line per press, copy one story, backup.
- Pictures of eight windows (the prompter in two text sizes) in `dist/sim/`, to look at.

## What it cannot show
The real campfire effect, the clipboard, keyboard focus, and whether chat is let through outdoors. The checklist in the game stays.

## Files
- tools/sim_check.py, tools/sim/*.lua (scenarios), tests/test_sim_check.py. None of them are packaged.
- The simulator is not in the repository: folder `wow-ui-sim` next to it, or `LMTYAS_SIM`. Not run in CI.

## Gates
Six deliberate faults were caught. unittest 36 OK, luatest 44 specs 0 failures (dev and --release), luacheck 0/0, check_static OK.

## Seen in the simulator, to look at in the game
- Opening any addon's settings page prints "Interface action failed because of an AddOn". An empty page of another category does the same.
- Text in the Import and Copy as text boxes is centred.
- A long title in the prompter is cut without "...".

## Deviation
Done inline, without a separate plan, gsd-planner or gsd-executor.
