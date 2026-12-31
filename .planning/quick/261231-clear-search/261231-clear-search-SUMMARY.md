# Quick task 261231-clear-search: a search says why a story was found

The owner searched for "hammers" and got a story whose title and page do not have the word. It is said in one of its lines.

- `Catalog.Filter` also returns which stories matched only by their lines.
- The Library puts those last, on a shelf of their own: "In the words of the story". On every tab.
- When the search changes, the page shows a story found by its title or page before one found only in its lines. A click still chooses any of them.
- Test in `tests/library_spec.lua`, picture `tools/sim/view_library_search.lua`, README.

Tested in the game by the owner 2026-12-31: works.

Not in CHANGELOG yet: that is written at the release.
