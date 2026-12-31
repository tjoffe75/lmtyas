# Quick task 261231-the-rest: the last 57 stories in voices of their own

**Built 2026-12-31. The texts are approved by the owner. Tested in the game by the owner the same day.**

Follows 261231-three-voices and 261231-fifteen-voices. All 75 stories now have a teller of their own. `LASFIL.md` lists them.

- What happens is the same. Names in the background says what is made up for the tale, and the answers under "If asked..." are in the teller's voice.
- New summaries where the teller has changed: Alcaz (a baker), Fitzsimmons (a fish seller), Kroldok (a singing teacher).
- Checks: all tests, the source check on all 75 (no six words in a row from a source) and 51 simulator runs. `check_voice.py` finds no habit over its limit; six everyday phrases come back in six to nine stories.

## Left

- `check_voice.py` could now fail in CI on the habits, so that new stories keep the level. Not decided.
- Done with beta15: the shelves for Length follow the new lengths (up to 4, 5 or 6, 7 and longer), changed after the test in the game and checked in the simulator only. The picture of the prompter shows an animation as the game does.
