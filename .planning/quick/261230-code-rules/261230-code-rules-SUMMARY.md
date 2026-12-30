---
status: complete
---

# Rules for good code in the checks (step 1)

The owner asked for checks that stop bad code. New rules, all without exceptions in shipped code
unless named here:

- luacheck: at most 15 ways through a function. 18 functions were over and were divided. Not for `tests/` and `Dev/`.
- check_static: a file has at most 600 lines. Six files are longer; they may not grow (`LONG_FILES`).
- check_static: a module function or a text in Copy that nothing uses is an error. It goes by name,
  so a function that shares its name with one in use is not found. `Player.PendingCount` stays for the tests.
- check_static: text for the player stands in Copy.lua. Four sentences in Own.lua were moved there,
  one of them was in Copy already. Parse and Story keep the messages they build from parts.
- An exception that is not needed any more is an error itself.

Behaviour is the same. All simulator pictures were compared with those of beta12: the only
differences are the game's own buff icons, which the simulator picks at random.

Library.lua was divided the same day into Library, LibraryRows, LibraryPage and LibraryActions, with
the same pictures as before. Left: divide the five other long files. Step 2 (the game's API, test coverage) and step 3 (faster lore
check, clearer story errors) are proposals.
