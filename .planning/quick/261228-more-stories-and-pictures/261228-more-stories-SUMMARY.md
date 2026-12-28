---
status: complete
---

# Quick 261228-more: Six more stories, and pictures for CurseForge

The owner asked for more stories and for pictures on the CurseForge page.

## Stories (15 with the starter)

| Id | Title | Zone | Tone | Side |
|----|-------|------|------|------|
| b:mankrik | The Question at the Crossroads | The Barrens | tragic | Horde |
| b:senjin | The Chieftain Who Saw the Ships | Durotar | heroic | Horde |
| b:three_hammers | Three Hammers, One Mountain | Dun Morogh | heroic | Alliance |
| b:gnomeregan | The Arithmetic of Gnomeregan | Dun Morogh | tragic | Alliance |
| b:darrowshire | The Doll of Darrowshire | Eastern Plaguelands | eerie | Neutral |
| b:mirage_raceway | The Great Race on the Salt | Thousand Needles | humorous, branches | Neutral |

They fill gaps: dwarf, gnome, troll and undead tellers, and the first heroic tales. Reading copies are in `stories/`. As in phase 4 (D-09), each needs the owner's approval before it ships.

## Pictures

`tools/gallery.py` draws the scenes in `tools/sim/gallery/` into `dist/gallery/` (five, 1920 x 1080). Titles, order and texts are in `05-CF-DESCRIPTION.md`. They show the new stories, so they go up together with the file that has them.

## Gates

luatest 44 specs 0 failures (dev and --release), luacheck 0/0 (92 files), check_static 46 files 0 errors, check_verbatim 14 stories 0 FAIL, unittest 36 OK, sim_check 14 runs 0 failed, gallery 5 pictures 0 failed and looked at.

The owner approved all six stories on 2026-12-28, with no changes asked for.

The owner tested `lmtyas-v1.0.0-beta3-6-g03c4fd2-dirty-dev.zip` in the game on 2026-12-28: everything worked.

Published as v1.0.0-beta4 on 2026-12-28 (CI run 52388720455). The published zip matches the tag.

## Deviation
Done inline, without a separate plan, gsd-planner or gsd-executor.
