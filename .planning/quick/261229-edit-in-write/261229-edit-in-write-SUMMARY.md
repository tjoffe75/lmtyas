---
status: complete
---
# From the prompter to Write

- Edit in the prompter is now called Edit line. It still changes the line for this telling only.
- The prompter's menu has Edit in Write, or Make my own copy for a bundled story. Write opens with the cursor at the line the teller is on (`Player:Place`, `Parse.LineOf`).
- After a save the telling goes on from the same line, also when that line itself was rewritten, as long as the story has as many lines as before.
- Tests: `tests/edit_in_write_spec.lua`, and two simulator views.
