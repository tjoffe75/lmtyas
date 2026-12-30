local _, ns = ...

-- Bundled lore retelling: Chen Stormstout's lost keg (The Barrens). Original wording; facts from
-- the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:chens_keg",
  schema = 1,
  rev = 1,
  title = "An Empty Keg in the Barrens",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "A traveller finds a barrel in the dust, with a name on it. It is quite empty. He takes it up as a holy quest.",
    zones = { "The Barrens" },
    faction = "Horde",
    tone = "humorous",
    tags = { "beer", "pandaren", "barrens", "ratchet", "short" },
    suits = { "Orc", "Tauren", "Horde" },
  },
  background = {
    { heading = "Names", text = "Chen Stormstout, a wandering brewer of the pandaren.\nRexxar, whom he once travelled with.\nBrewmaster Drohn, an orc in Ratchet.\nThe thirsty traveller, an invented figure of the tale." },
    { heading = "Places", text = "The Barrens, dry from end to end.\nRatchet, the goblin harbour." },
    { heading = "Facts", text = "Chen travelled with Rexxar and fought beside the Horde.\nHis empty kegs lie about in the Barrens.\nA plate on the keg wishes that his spirit may be raised.\nDrohn knows the recipe, which Chen taught to his old master.\nNobody in the Barrens knows where Chen is now." },
    { heading = "If asked...", text = "What is a pandaren? \"I was told a bear. By somebody who had had four.\"\nIs he dead? \"The keg was empty. I call that a sign of life.\"\nWhat does it taste of? \"I do not recall. That is how good it is.\"" },
    { heading = "Sources", text = "Chen's Empty Keg - https://warcraft.wiki.gg/wiki/Chen's_Empty_Keg\nChen Stormstout - https://warcraft.wiki.gg/wiki/Chen_Stormstout\nBrewmaster Drohn - https://warcraft.wiki.gg/wiki/Brewmaster_Drohn\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Speak of the beer with deep respect. A dry throat helps." },
        { kind = "emote", text = "smacks their lips, and stares into an empty mug for some time." },
        { kind = "say", text = "The Barrens. Forty days across, and not a puddle. I had a friend who walked it in August. He had begun to talk to his boots." },
        { kind = "say", text = "And there in the dust lay a barrel. Oak, with good iron hoops. He fell on his knees. He put his arms around it. He pulled the plug." },
        { kind = "emote", text = "tips an invisible barrel over their open mouth, and waits." },
        { kind = "say", text = "Nothing. Not a drop. It had been empty for years. He says it is the only time he ever saw his boots cry.", variants = {
          Tauren = "Nothing. Not a drop. It had been empty for years. My people say that the plains test us. He used other words.",
        } },
        { kind = "say", text = "But there was a small plate on the lid. It had a name on it. Chen Stormstout. And under that was a blessing about keeping your spirits up." },
        { kind = "say", text = "And then he put his nose into the hole." },
        { kind = "note", text = "Close your eyes and breathe in. Take as long as you like." },
        { kind = "say", text = "He has tried to tell me what it smelled of. Honey. Smoke. Rain on a tent when you are inside it. He had to stop. He is a big man, and there were people watching." },
        { kind = "say", text = "So he forgot that he was dying. He put that barrel on his back and set out to find whoever had made it. He passed two wells on the way. He did not notice." },
        { kind = "say", text = "He asked a centaur. He asked a harpy. In the end he came to Ratchet, by the sea, and an old brewer there, an orc, took one look and sat down." },
        { kind = "say", text = "Chen! he said. He came through here with the great Rexxar. Round fellow. Fur all over. He fought like a storm, and he never spilled any." },
        { kind = "say", text = "And where is he now, asked my friend. And the old orc looked out over the plains, for a long time. Gone, he said. He was out of hops." },
        { kind = "anim", token = "LAUGH" },
        { kind = "say", text = "But he left the recipe. So that evening my friend had one mug of it. One. He says that he remembers it perfectly. He cannot remember the next three days." },
        { kind = "say", text = "So if you find a barrel in the Barrens, friends, do not kick it. Somebody walked all that way, and left it empty behind him. It means that he was happy there." },
      },
    },
  },
})
