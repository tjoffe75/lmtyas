# Quick task 261229-solid: windows that hide what is behind them

**Built 2026-12-29 after the owner's test: see-through windows on top of each other were confusing.**

- Two causes: every window followed the background opacity, and the Library and Import had no order between them, so their parts were drawn into each other.
- Style.Window: solid by default. Only the prompter and its Background sheet are see-through and follow the setting, since the world behind them matters while telling.
- The window opened or clicked last is in front (SetToplevel, and Raise when it opens). Docked panels follow their window.
- Util.Ask: the client's question popups are raised above our windows, which share their strata.

Checked by tests/chrome_spec.lua and the pictures of view_overlap and view_overlap_back. Tested in the game by the owner 2026-12-29, also clicking a window that lies behind.
