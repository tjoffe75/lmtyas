# Quick task 261229-help: help while writing a story

**Built 2026-12-29 after sketch 011, variant C (a panel beside the window). Tested in the game by the owner the same day.**

- UI/WriteHelp.lua: the panel. It lists everything a story can hold. It docks to the right of Import, to the left when there is no room, or over the preview. Open until the teller closes it; `DB.ui.import.helpClosed` remembers that. Not shown for a backup.
- Core/Write.lua: puts a piece in the text where it works. Never after a question or a jump, never inside @background. A question gets two answers with a section each, a jump gets an ending when there is none. The example words are marked, so typing replaces them.
- Core/Parse.lua: clearer mistakes. A target that does not exist is reported on its own line, with the sections there are.
- Insert example shows every animation, exact speech and the background sheet.

Checked by tests/write_help_spec.lua (also 300 random series of clicks, none makes a mistake), tests/import_example_spec.lua and two simulator scenarios.

Seen in the game: the example words are marked and typed over, and the box scrolls to the cursor.

Left for later: /yell, more animations, and text by race in own stories.
