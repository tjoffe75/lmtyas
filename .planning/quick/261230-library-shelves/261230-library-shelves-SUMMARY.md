# Shelves in the Library

- `Core/Shelves.lua`: which shelf a story stands on in each view (region, people, mood, length; title has none), and what is open. Saved for the account in `DB.ui.shelves`. A new zone goes in `REGIONS`; an unknown one lands on Elsewhere.
- People goes by the first race in `suits`, so a bundled story names the race it is about first.
- Only the All tab has shelves. The shelf of the story on the page opens by itself (`Library.revealed`, not saved); the ones the teller opens are saved.
- Group by is gone from Filter, and with it grouping by zone and faction. Both are still filters.
- Checked by tests/shelves_spec.lua and the simulator views library_shelves and library_shelves_mood.

Next, suggested to the owner, who wants many more stories: more bundled stories in rounds of 15, the first one for what is missing (Undead, Night Elf, Horde, humorous, short). Later perhaps a "For you" page and collections.
