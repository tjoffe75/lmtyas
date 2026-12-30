local _, ns = ...

-- Bundled lore retelling: Gahz'rilla (Tanaris). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:gahzrilla",
  schema = 1,
  rev = 1,
  title = "How to Ring for a Monster",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "There is a gong in the desert that nobody should strike. A practical guide to striking it.",
    zones = { "Tanaris", "The Hinterlands", "Zul'Farrak" },
    faction = "Neutral",
    tone = "humorous",
    tags = { "troll", "hydra", "gong", "tanaris", "short" },
    suits = { "Troll", "Horde" },
  },
  background = {
    { heading = "Names", text = "Gahz'rilla, a hydra worshipped by the Sandfury trolls.\nThe Sandfury, the sand trolls of Tanaris.\nQiaga, who keeps the sacred mallet.\nThe friend, an invented figure of the tale." },
    { heading = "Places", text = "Zul'Farrak, a walled troll city in the desert of Tanaris.\nThe Altar of Zul, over the sea in the Hinterlands.\nJintha'Alor, a high troll city in the Hinterlands." },
    { heading = "Facts", text = "Gahz'rilla sleeps in the pool, and a gong calls her up.\nThe gong needs the Mallet of Zul'Farrak.\nQiaga carries the Sacred Mallet at the Altar of Zul.\nIts power wakes only on another altar, the highest place in Jintha'Alor.\nThe Sandfury have worshipped her since the land was green." },
    { heading = "If asked...", text = "Is she a god? \"The Sandfury say so. I would not argue in front of her.\"\nHow many heads? \"More than you can watch at once.\"\nDid your friend live? \"He tells it himself, on the days he can hear.\"" },
    { heading = "Sources", text = "Gahz'rilla - https://warcraft.wiki.gg/wiki/Gahz'rilla\nMallet of Zul'Farrak - https://warcraft.wiki.gg/wiki/Mallet_of_Zul'Farrak\nZul'Farrak - https://warcraft.wiki.gg/wiki/Zul'Farrak\nJintha'Alor - https://warcraft.wiki.gg/wiki/Jintha'Alor\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Tell it as a helpful list, quite seriously. The more sensible you sound, the better." },
        { kind = "say", text = "Good evening. I have been asked to explain how one wakes the monster of Zul'Farrak. It takes about a month." },
        { kind = "say", text = "She is a hydra. That is a snake that could not decide. She sleeps in a pool, in the middle of a city full of angry trolls.", variants = {
          Troll = "She is a hydra. That is a snake that could not decide. She sleeps in a pool, and our cousins of the sand say their prayers to her.",
        } },
        { kind = "say", text = "Beside the pool there is a gong. You strike the gong, and up she comes. That is all. A child could do it." },
        { kind = "emote", text = "raises a hand to stop anyone who is about to leave." },
        { kind = "say", text = "But you may not use just any hammer. A friend of mine tried it with a frying pan. The gong did not even hum. He said it looked at him." },
        { kind = "say", text = "No, you need the proper mallet. So you leave the desert, and you cross the sea, and you go up to the Hinterlands. A troll named Qiaga has it." },
        { kind = "say", text = "She does not lend it out. I shall pass over that part. You now have the mallet, and a limp." },
        { kind = "say", text = "Is it ready? It is not. It has to be blessed, on an altar, at the top of Jintha'Alor. That is a city built up the side of a mountain." },
        { kind = "say", text = "It is full of trolls who eat people. Different trolls. And there are stairs. My friend does not speak of the trolls. He speaks of the stairs." },
        { kind = "emote", text = "wipes their brow, and looks up, and up, and up." },
        { kind = "say", text = "So you climb it, and you fight for every step, and you touch the mallet to the altar. It glows. It is lovely. Now you walk down again." },
        { kind = "say", text = "Back over the sea. Back across the sand. Through the gate, through the trolls, and up to the pool. It has been a month. You have sand in places I will not name." },
        { kind = "note", text = "Mime lifting a heavy mallet. Hold it in the air." },
        { kind = "say", text = "And there you stand, with your arms up, and for the first time in all those weeks you ask yourself: why do I want to wake her?" },
        { kind = "emote", text = "looks at the raised hands, and then slowly round the circle." },
        { kind = "say", text = "My friend tells me that he thought about it for quite some time. And then he said: well, I have brought the mallet." },
        { kind = "anim", token = "SHRUG" },
      },
    },
  },
})
