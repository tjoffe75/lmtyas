local _, ns = ...

-- Bundled lore retelling: Stratholme (Eastern Plaguelands). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:ezra_grimm",
  schema = 1,
  rev = 3,
  title = "The Finest Leaf in Lordaeron",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "Ezra Grimm looked at your hand and knew what you ought to smoke. When Stratholme burned he had only one thing on his mind.",
    zones = { "Eastern Plaguelands", "Stratholme" },
    faction = "Neutral",
    tone = "tragic",
    tags = { "stratholme", "tobacco", "shop", "arthas", "dungeon", "short" },
    suits = { "Human", "Dwarf", "Scourge" },
  },
  background = {
    { heading = "Names", text = "Ezra Grimm, a tobacco seller in Stratholme. Older tellings call him Fras Siabi.\nPrince Arthas, who had the city put to the sword.\nSmokey LaRue, a dwarf at Light's Hope Chapel.\nInvented for the tale: the drover who tells it, the reading of hands, the mayor, the friend on the roof, the wet blankets and the ladder." },
    { heading = "Places", text = "Stratholme, once the second city of Lordaeron. It burns to this day.\nLight's Hope Chapel, where the living hold out, farther east." },
    { heading = "Facts", text = "Grain with the plague in it came to Stratholme from Andorhal, and people baked with it.\nPrince Arthas had them all killed before they could rise as undead. The city caught fire.\nEzra Grimm would not leave his shop when the Scourge came. He fought to keep the undead from his tobacco.\nHe became one of them, and he guards it still.\nSmokey LaRue would like to have some of it." },
    { heading = "If asked...", text = "Can you really tell from a hand? \"He could. I just say things and look sure.\"\nIs it really that good? \"I've smoked nothing else since. I've smoked nothing since.\"\nAnd the prince? \"I don't tell that part. He never bought any.\"" },
    { heading = "Sources", text = "Ezra Grimm - https://warcraft.wiki.gg/wiki/Ezra_Grimm\nStratholme - https://warcraft.wiki.gg/wiki/Stratholme\nCulling of Stratholme - https://warcraft.wiki.gg/wiki/Culling_of_Stratholme\nSmokey LaRue - https://warcraft.wiki.gg/wiki/Smokey_LaRue\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Do to your listeners what he did to you. Take a hand, look at it, and say what you see. Be bold. It does not matter if you are wrong." },
        { kind = "emote", text = "reaches out to the nearest listener, palm up." },
        { kind = "say", text = "Give me your hand. No, the one you work with. I'll give it back." },
        { kind = "emote", text = "turns the hand over, frowns at it, and smells the fingertips." },
        { kind = "say", text = "Black leaf and cherry bark, for you. A small pipe, after supper. And go to bed earlier." },
        { kind = "say", text = "Don't pull faces, that's how he did it! Ezra Grimm, Tobacco, just inside the gate at Stratholme. You'd ask him for a pouch of the usual, and he'd say, \"No.\" Then he'd say, \"Hand.\"", variants = {
          Dwarf = "Don't pull faces, that's how he did it! Ezra Grimm, Tobacco, just inside the gate at Stratholme. I'd walked nine days, I had a list from the whole clan. He looked at the list and he said, \"No.\" Then he said, \"Hand.\"",
        } },
        { kind = "say", text = "I drove cattle. He looked at my hand, he went up his ladder, and he came down with something that smelled of my grandfather's barn. I'd never told him about the barn." },
        { kind = "say", text = "He gave the mayor peppermint. The mayor was furious. He bought it every week for nine years." },
        { kind = "note", text = "Take somebody else's hand. Look at it for longer. Look worried." },
        { kind = "emote", text = "takes hold of another listener's hand, and slowly shakes their head." },
        { kind = "say", text = "Oh, dear. He wouldn't have sold you any. \"Come back when you've said sorry to her,\" he'd have told you. He said that to my brother. My brother threw a jar at him. Then he went home and said sorry." },
        { kind = "note", text = "Let go of the hand. The next part is quick and plain." },
        { kind = "say", text = "Then there was bad grain in the city. People ate the bread, and they died, and they got up again. The prince came with his soldiers to kill everybody who was left, before it could spread. The streets were on fire." },
        { kind = "say", text = "A friend of mine got out over the roofs. She saw his lamp was lit, and she hung down and banged on the shutter. \"Ezra! Are you mad? Run!\"" },
        { kind = "say", text = "\"I can't!\" he shouted. \"It'll dry out!\"" },
        { kind = "say", text = "She looked in through the crack. He was nailing wet blankets over the drawers. The dead were coming in at the back, and he was hitting them with the ladder. \"We're CLOSED!\" he was shouting. \"We are CLOSED!\"" },
        { kind = "emote", text = "swings something long and heavy, and nearly falls over." },
        { kind = "say", text = "He kept that up all night, one old man with a ladder. They got him just before it was light." },
        { kind = "say", text = "And then he got up, the way they all did. He doesn't know his own name now. He doesn't know there was a prince." },
        { kind = "note", text = "Slowly. This is the heart of it." },
        { kind = "say", text = "But that whole city's still burning, it's never gone out, and in the middle of it there's one little shop with nothing burned at all. People have been in. The blankets are wet." },
        { kind = "say", text = "He still does them. Every day." },
        { kind = "emote", text = "looks down at their own open hand." },
        { kind = "say", text = "There's a dwarf at Light's Hope, Smokey LaRue, who'd do anything for one pouch of it. He sends people in. They come out again very fast, with a ladder behind them." },
        { kind = "say", text = "If you ever go, leave your sword where it is for a moment, and hold out your hand. I expect he'll hit you. But he might just say \"No.\"" },
        { kind = "say", text = "I'd give a year of my life to hear him say \"No.\"" },
      },
    },
  },
})
