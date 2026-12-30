# Dungeon-berättelser, dungeon-vyn och knappen för emotes

Status: klart. Texterna godkända och allt testat i spelet av ägaren 2026-12-30.

- **Berättelser:** 15 nya, var och en vid en dungeons dörr (`LASFIL.md`). 14-16 rader som skickas, högst två emotes.
- **Library:** en berättelse hör till en dungeon när den nämner den bland sina zoner (`Core/Dungeons.lua`). Raden visar dungeonens namn, sökningen hittar det, vyn "Dungeon" ordnar efter nivå, och Nearby visar dem först. Elva äldre berättelser fick sin dungeon.
- **Tell:** "Emotes: on/off" bredvid radräknaren, med ram så att den syns som en knapp, och samma val i Settings. Gäller även färdiga animationer. Raderna blir grå och behåller sina nummer.
- **Kortare sammanfattning:** Barov och Moira, så att sidan får plats i minsta fönstret.
- **Väntar:** City of Dalaran och Excavation Site, för få kända fakta.
