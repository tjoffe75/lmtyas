local _, ns = ...

-- Bundled lore retelling: Gahz'rilla (Tanaris). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:gahzrilla",
  schema = 1,
  rev = 3,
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
    { heading = "Names", text = "Gahz'rilla, a hydra worshipped by the Sandfury trolls.\nThe Sandfury, the sand trolls of Tanaris.\nQiaga, who keeps the sacred mallet.\nThe one who wrote the leaflet, and the friend with the frying pan, invented for the tale." },
    { heading = "Places", text = "Zul'Farrak, a walled troll city in the desert of Tanaris.\nThe Altar of Zul, over the sea in the Hinterlands.\nJintha'Alor, a high troll city in the Hinterlands." },
    { heading = "Facts", text = "Gahz'rilla sleeps in the pool, and a gong calls her up.\nThe gong needs the Mallet of Zul'Farrak.\nQiaga carries the Sacred Mallet at the Altar of Zul.\nIts power wakes only on another altar, the highest place in Jintha'Alor.\nThe Sandfury have worshipped her since the land was green." },
    { heading = "If asked...", text = "Is she a god? \"Please see \"What is it?\" on page one. I wouldn't argue with her about it.\"\nHow many heads? \"The leaflet says \"several\". People stop counting.\"\nDid your friend live? \"He did! You have to stand on his left.\"" },
    { heading = "Sources", text = "Gahz'rilla - https://warcraft.wiki.gg/wiki/Gahz'rilla\nMallet of Zul'Farrak - https://warcraft.wiki.gg/wiki/Mallet_of_Zul'Farrak\nZul'Farrak - https://warcraft.wiki.gg/wiki/Zul'Farrak\nJintha'Alor - https://warcraft.wiki.gg/wiki/Jintha'Alor\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You are reading out a leaflet for visitors, and you wrote it yourself. Perfectly serious. The more helpful you sound, the better." },
        { kind = "emote", text = "unfolds a leaflet, finds that it is upside down, and turns it round." },
        { kind = "say", text = "\"So You Want to Wake the Monster of Zul'Farrak.\" Thank you for asking. Allow about a month." },
        { kind = "say", text = "\"What is it?\" It's a hydra. Think of a snake, and then think of the same snake not being able to make its mind up. She lives in a pool, in the middle of a troll city, and they say their prayers to her.", variants = {
          Troll = "\"What is it?\" It's a hydra. Think of a snake, and then think of the same snake not being able to make its mind up. My cousins in the desert pray to her. We don't get together much.",
        } },
        { kind = "say", text = "\"How do I wake her?\" There's a gong by the pool. You hit it. That's really all there is to it, and I don't know why people make such a fuss." },
        { kind = "emote", text = "turns the leaflet over." },
        { kind = "say", text = "\"Can I bring my own hammer?\" No. A friend of mine took a frying pan. The gong didn't make a sound. He said he'd never felt so looked at." },
        { kind = "say", text = "\"Where do I get the right one?\" The Hinterlands. That's across the sea. See a troll by the name of Qiaga, who keeps it on an altar. She's not a lender. Bring bandages." },
        { kind = "say", text = "\"I've got the mallet. Can I start?\" You're keen, I like that. You can't. It has to be blessed first, and it can't be done downstairs." },
        { kind = "say", text = "You want Jintha'Alor. It's a city, it's on the side of a mountain, and the altar's right at the top. They do eat people. Most visitors say it's the stairs they remember." },
        { kind = "emote", text = "wipes their brow, and looks up, and up, and up." },
        { kind = "say", text = "Touch the mallet to the altar and it'll glow. Take a moment to enjoy that. Now go down all the stairs." },
        { kind = "say", text = "\"How do I get back to Zul'Farrak?\" The way you came. Sea, sand, gate, trolls. By now you'll have been away for a month, and there'll be sand in your sandwiches, and there'll be sand in you." },
        { kind = "note", text = "Mime lifting a heavy mallet. Hold it up in the air for the next lines." },
        { kind = "say", text = "\"What should I do when I'm standing at the gong?\" Lift with your knees." },
        { kind = "emote", text = "looks up at the raised mallet, and then slowly round the circle." },
        { kind = "say", text = "There's one more here. \"Why did I want to wake her?\" We do get asked that. It's always at about this point." },
        { kind = "say", text = "My friend stood there for quite a time, thinking it over. In the end he said, well, I've brought the mallet now." },
        { kind = "anim", token = "SHRUG" },
        { kind = "say", text = "\"Refunds.\" There's nothing written under that." },
      },
    },
  },
})
