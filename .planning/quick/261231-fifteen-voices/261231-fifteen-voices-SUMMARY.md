# Quick task 261231-fifteen-voices: fifteen more stories in voices of their own

**Built 2026-12-31. The texts are approved by the owner. Tested in the game the same day.**

Follows 261231-three-voices. Rewritten: Starter, Stalvan, Karazhan, Defias, Naralex, Hakkar, MushaAnshe, GromCenarius, Darrowshire, Senjin, Gnomeregan, MirageRaceway, Mankrik, ThreeHammers and Zaetar. With Hogger, Arugal and Tirion that makes 18 of 75.

- Every story has a teller with a trade or a reason of their own: a carter, a moneylender, a bookkeeper, a midwife. `LASFIL.md` lists them.
- What happens is the same. What is made up for the tale stands under Names in the background, and the answers under "If asked..." are in the teller's voice.
- The choice in Stalvan says "The letters he left behind": they were never found at the manor.

## Tools

- `tools/check_voice.py` counts habits of speech and phrases that come back in many stories. It warns and never fails. `--draft` checks new texts before they are built in.
- `tools/apply_draft.py` puts a draft into the story files. The background is still edited by hand.
- `tools/sim/view_prompter_reading.lua` finds a long line by itself instead of counting on line 5.

## Left

- 57 stories in the old voice. When they are done, the habits should be under their limits and check_voice could fail in CI.
- At the next release: the CurseForge text quotes the old first lines of Starter, and the picture of the prompter shows the old race.
