---
status: complete
---

# Quick 261228-left: Left-align the text in every text box

An edit box takes its alignment from its font, and `GameFontHighlight` is centred. All of them now use the client's own `GameFontHighlightLeft`: Import (story, title, details), Copy as text, the Library search and the line being edited. The font of the background sheets is set to left. Commit 93e24a6.

## Not changed
A long title in the prompter was cut without "..." in the simulator. A bare text with only a width, no addon code involved, is cut the same way there, so this is the simulator and not the addon.

## Gates
luatest 44 specs 0 failures (dev and --release), luacheck 0/0, check_static 0 errors, check_verbatim 0 FAIL, unittest 36 OK, sim_check 14 runs 0 failed, pictures looked at.

Unconfirmed: the owner reported a pass in the game 2026-12-28 on `lmtyas-v1.0.0-beta2-35-g5a4442a-dirty-dev.zip`: the text is left-aligned, and a long title ends with "...".

## Deviation
Done inline, without a separate plan, gsd-planner or gsd-executor.

The game folder showed no trace of the test. It is test 13 in 05-CHECKLIST-BETA3.md.
