# Quick task 261229-language: yell, more animations and lines by race in own stories

**Built 2026-12-29. Tested in the game the same day: all 23 new animations move, so all stay.**

- `/yell text` and `/y text`: a new line kind, sent as YELL. One press, one message, and it waits for its own CHAT_MSG_YELL echo like the other lines with text.
- 18 new animations (30 in all), picked from the wiki's table of emotes that have one. `/excited` and `/question` are the words for TALKEX and TALKQ. Those that do not move in this client are to be taken out after the test.
- `[Dwarf] text` right under a line: told instead of it by that race. Races, Alliance and Horde, several with commas. Same kind as the line above, at most 255 bytes. Uses the variants the shipped stories already had, and follows Tell as.
- Help, Insert example, README and the messages cover all three. Core/Write.lua keeps a line and its race lines together.
- The dev build has the story "Dev: new animations" for the test.

## After the owner's first look in the game

- `/yell` was in Help but looked like plain text, so it was not found. Everything that can be clicked is now a button, and the slash words stand from A to Z with `/yell` among them.
- Five more animations (35 in all): chicken, flex, kiss, rude and train.
- Race lines have their own buttons. They follow the line at the cursor, give a copy of it to change, and are lit when that race has a line. The preview marks the one this teller tells.
- Import is called New. `/lmtyas new` opens it, and `/lmtyas import` still works.
- Moving between the windows: sketch 012, A was chosen. See 261229-main-window.
