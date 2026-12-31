local _, ns = ...

-- Bundled lore retelling: Stratholme (Eastern Plaguelands). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:ezra_grimm",
  schema = 1,
  rev = 2,
  title = "The Finest Leaf in Lordaeron",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "A prince burned the city of Stratholme. This is about a small shop just inside the gate, and the man who would not leave it.",
    zones = { "Eastern Plaguelands", "Stratholme" },
    faction = "Neutral",
    tone = "tragic",
    tags = { "stratholme", "tobacco", "shop", "arthas", "dungeon", "short" },
    suits = { "Human", "Dwarf", "Scourge" },
  },
  background = {
    { heading = "Names", text = "Ezra Grimm, a tobacco seller in Stratholme. Older tellings call him Fras Siabi.\nPrince Arthas, who had the city put to the sword.\nSmokey LaRue, a dwarf at Light's Hope Chapel.\nThe drover who tells it, the bell, the drawers, his sayings and how he fought are invented for the tale." },
    { heading = "Places", text = "Stratholme, once the second city of Lordaeron. It burns to this day.\nLight's Hope Chapel, where the living hold out, farther east." },
    { heading = "Facts", text = "Grain with the plague in it came to Stratholme from Andorhal, and people baked with it.\nPrince Arthas had them all killed before they could rise as undead. The city caught fire.\nEzra Grimm would not leave his shop when the Scourge came. He fought to keep the undead from his tobacco.\nHe became one of them, and he guards it still.\nSmokey LaRue would like to have some of it." },
    { heading = "If asked...", text = "Is it really that good? \"I gave it up, and I still carry the pipe.\"\nWhy did he not run? \"He'd customers in the morning.\"\nAnd the prince? \"I don't tell that part.\"" },
    { heading = "Sources", text = "Ezra Grimm - https://warcraft.wiki.gg/wiki/Ezra_Grimm\nStratholme - https://warcraft.wiki.gg/wiki/Stratholme\nCulling of Stratholme - https://warcraft.wiki.gg/wiki/Culling_of_Stratholme\nSmokey LaRue - https://warcraft.wiki.gg/wiki/Smokey_LaRue\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You were a customer. Take your time. Fill a pipe while you talk, and do not hurry for anything in the story." },
        { kind = "emote", text = "takes out an empty pipe, looks into the bowl, and taps it against one boot." },
        { kind = "say", text = "I gave it up. I gave it up the year Stratholme burned, and I still carry the thing about." },
        { kind = "say", text = "You went in at the gate, and it was on your left. There was a bell. Ezra Grimm, Tobacco. It was hardly wider than this fire. There were little drawers right up to the ceiling, and he had a ladder, and he never looked at the labels." },
        { kind = "say", text = "You didn't ask him for anything. You could try. He'd say, \"What do you do?\" I said I was a drover. He took hold of my hand, and turned it over, and went up the ladder.", variants = {
          Dwarf = "You didn't ask him for anything. You could try. I'd walked nine days, I had a list. He said, \"What do you do?\" He took hold of my hand, and turned it over, and went up the ladder. I've not opened that list since.",
        } },
        { kind = "say", text = "I sat on the wall outside and lit it. I'm not going to describe it. I'd had a bad year, and I sat on that wall." },
        { kind = "emote", text = "puts the pipe in their mouth, unlit, and draws on it." },
        { kind = "say", text = "He had a thing he said. You'd have your hand on the door, and the bell would go, and he'd say, \"Keep it dry, and keep it away from the fire.\"" },
        { kind = "say", text = "Every time. Eleven years I went there." },
        { kind = "note", text = "Take the pipe out. The voice stays just the same." },
        { kind = "say", text = "Some grain came up from Andorhal. They baked with it. I'd left on the Tuesday with forty head for the coast, and I'd bought a loaf for the road. I gave it to a man who had children with him." },
        { kind = "say", text = "Then there was the prince, with his soldiers, outside the gate. He could see what was going to come of it. You'll know what order he gave. I don't tell that part." },
        { kind = "say", text = "I got this from a woman who came out over the roofs. She'd gone down that street hammering on the shutters. She hammered on his. \"Ezra! Leave it! Run!\"" },
        { kind = "say", text = "She said she heard him through the wood. He was up the ladder. He said, \"I've got customers in the morning.\"" },
        { kind = "emote", text = "turns the pipe over and over in one hand." },
        { kind = "say", text = "He bolted it. He laid wet cloths all along the sill, for the smoke. The dead came in through the back, and he had half a chair, and he kept them off those shelves for as long as he could lift it." },
        { kind = "say", text = "It's all still there. I've had that from people who've been in. The whole city's alight, it's never gone out, not in all these years. There's that one little shop, and the drawers are shut, and it's bone dry." },
        { kind = "say", text = "He's in there as well. He got up again, they all did. He couldn't tell you who's king. He just doesn't want it touched." },
        { kind = "say", text = "There's an old dwarf out at Light's Hope, LaRue, he'd give you anything you asked for one pouch of it. I've thought about it myself. I've got as far as the gate. It's on the left." },
        { kind = "note", text = "Let the fire fill a silence here." },
        { kind = "say", text = "The bell still works, I'm told. If you're in there, and you hear one, wipe your feet. He hated mud." },
        { kind = "emote", text = "puts the empty pipe back in their pocket, on the side away from the fire." },
        { kind = "say", text = "He'd look at your hands, if you held them out. I like to think he would. He'd be up that ladder." },
      },
    },
  },
})
