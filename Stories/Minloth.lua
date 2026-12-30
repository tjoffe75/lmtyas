local _, ns = ...

-- Bundled lore retelling: the Drowned City (Stranglethorn Vale). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:minloth",
  schema = 1,
  rev = 1,
  title = "The Man Who Hurt the Sea",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "A troll city stood on this shore, and its master could tell the water what to do. Then the owner of the water noticed.",
    zones = { "Stranglethorn Vale", "The Drowned City" },
    faction = "Neutral",
    tone = "mythic",
    tags = { "troll", "gurubashi", "sea", "kraken", "dungeon", "short" },
    suits = { "Troll", "Horde" },
  },
  background = {
    { heading = "Names", text = "Min'loth, a witch doctor of the Gurubashi.\nNeptulon, the lord of the tides.\nThe krakens, who serve him.\nThe trick with the fish and the old troll who reads the stone are invented for the tale." },
    { heading = "Places", text = "I'lalai, Min'loth's city, on the coast of Stranglethorn. It is called the Drowned City now, and lies in the sea west of Grom'gol.\nZul'Kunda, a ruin in the north of Stranglethorn." },
    { heading = "Facts", text = "I'lalai belonged to the Gurubashi Empire, and Min'loth worked his rites there.\nHis magic of the water, or the plans behind it, made Neptulon angry.\nNeptulon sent the krakens. Min'loth wounded them, as no mortal had done for ages.\nThey sent the sea over the city. Before it fell he spoke to his pupils, and his words were cut in stone.\nElsewhere the water drew back. Over I'lalai it stayed." },
    { heading = "If asked...", text = "What were his last words? \"They were meant for his pupils. I am not one.\"\nIs there anyone left down there? \"People who swim that way say that they felt watched. Fish do not do that.\"\nWhat was he trying to do? \"Rule the world, or save it. The stones do not agree.\"" },
    { heading = "Sources", text = "I'lalai - https://warcraft.wiki.gg/wiki/I'lalai\nMin'loth - https://warcraft.wiki.gg/wiki/Min'loth\nDrowned City - https://warcraft.wiki.gg/wiki/Drowned_City\nThe Third Troll Legend - https://warcraft.wiki.gg/wiki/The_Third_Troll_Legend\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Best told within sight of water. Begin lightly." },
        { kind = "say", text = "The sea is so calm out there, west of Grom'gol. You would not think that there was a city under it." },
        { kind = "say", text = "I'lalai, it was called. It stood on that shore when the Gurubashi trolls ruled the whole jungle. And the master of I'lalai was a witch doctor named Min'loth.", variants = {
          Troll = "I'lalai, it was called. It stood on that shore when our fathers, the Gurubashi, ruled the whole jungle. And the master of I'lalai was a witch doctor named Min'loth.",
        } },
        { kind = "say", text = "He could tell the water what to do. In the mornings he would lift it out of the bay, and look at the fish, and put it back again. People brought their children to watch." },
        { kind = "say", text = "But the water has an owner. Far down sits Neptulon, the lord of the tides. And one day he noticed that someone was moving his things." },
        { kind = "say", text = "He did not come himself. He sent the krakens. They are older than trolls, and they had not been disturbed for a very long time." },
        { kind = "say", text = "The people ran up on the walls. And they saw the sea stand up. It was not a wave, you understand. It was the whole sea." },
        { kind = "emote", text = "raises both arms slowly, as high as they will go." },
        { kind = "say", text = "And Min'loth went down to the beach, alone. I have often thought about that. He could have run." },
        { kind = "say", text = "He put everything he had into one spell, and he hurt them. He hurt the krakens. Nobody who can die had done that in an age of the world. There was black blood in the water, and a scream that went up into the hills." },
        { kind = "say", text = "And for one breath, everyone on the wall believed that he had won." },
        { kind = "note", text = "Take that breath. Let it out." },
        { kind = "say", text = "But now they were angry. And he had nothing left." },
        { kind = "say", text = "He saw it come. He turned around to his pupils, and there was time to say one thing to them. Those words were cut in stone, afterwards." },
        { kind = "say", text = "The stone is up in Zul'Kunda. I cannot read it. I asked an old troll who can. He read it twice, and then he went and sat by himself.", variants = {
          Troll = "The stone is up in Zul'Kunda. I have read it. I will not say it out loud so near the water.",
        } },
        { kind = "say", text = "In time the floods went home again, everywhere else. Not there. The sea has lain on I'lalai ever since, as if somebody were holding it down." },
        { kind = "say", text = "So if you mean to swim down to it, be polite to the water. And if you meet someone there who tells you that he can beat the sea, do not believe him a second time." },
      },
    },
  },
})
