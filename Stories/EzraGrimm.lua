local _, ns = ...

-- Bundled lore retelling: Stratholme (Eastern Plaguelands). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:ezra_grimm",
  schema = 1,
  rev = 1,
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
    { heading = "Names", text = "Ezra Grimm, a tobacco seller in Stratholme. Older tellings call him Fras Siabi.\nPrince Arthas, who had the city put to the sword.\nSmokey LaRue, a dwarf at Light's Hope Chapel.\nThe bell, the drawers, his saying and how he fought are invented for the tale." },
    { heading = "Places", text = "Stratholme, once the second city of Lordaeron. It burns to this day.\nLight's Hope Chapel, where the living hold out, farther east." },
    { heading = "Facts", text = "Grain with the plague in it came to Stratholme from Andorhal, and people baked with it.\nPrince Arthas had them all killed before they could rise as undead. The city caught fire.\nEzra Grimm would not leave his shop when the Scourge came. He fought to keep the undead from his tobacco.\nHe became one of them, and he guards it still.\nSmokey LaRue would like to have some of it." },
    { heading = "If asked...", text = "Is it really that good? \"I have met one man who smoked it. He could not talk about it.\"\nWhy did he not run? \"I think he did not know how to be anywhere else.\"\nAnd the prince? \"That is another story. It has a colder ending.\"" },
    { heading = "Sources", text = "Ezra Grimm - https://warcraft.wiki.gg/wiki/Ezra_Grimm\nStratholme - https://warcraft.wiki.gg/wiki/Stratholme\nCulling of Stratholme - https://warcraft.wiki.gg/wiki/Culling_of_Stratholme\nSmokey LaRue - https://warcraft.wiki.gg/wiki/Smokey_LaRue\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Warm and slow, as if you had been a customer. Do not raise your voice for the fire." },
        { kind = "say", text = "If you had a coin to spare in Stratholme, you knew where to go. You went to Ezra Grimm, a little way inside the gate, and bought tobacco." },
        { kind = "say", text = "It was not a large shop. There was a bell on the door, and there were drawers all the way up to the ceiling, and each one smelled of a different country." },
        { kind = "say", text = "He did not sell you what you asked for. He asked what you did for a living, and looked at your hands, and gave you what you needed. He was never wrong.", variants = {
          Dwarf = "He did not sell you what you asked for. A cousin of mine walked nine days to get there. Ezra looked at his hands, and gave him cherry leaf. My cousin was insulted. Then he lit it. He was never wrong, that man.",
        } },
        { kind = "say", text = "And he said the same thing to everyone who left. Keep it dry, he said, and keep it away from the fire." },
        { kind = "emote", text = "breathes in slowly over the campfire, and smiles a little." },
        { kind = "say", text = "Then there came a load of grain, up from Andorhal. You know that part. The bread was warm, and people were glad of it." },
        { kind = "say", text = "And the prince came, and stood outside the gate with his soldiers, and saw what was going to happen. And he gave an order. You know that part, too. I will not tell it tonight." },
        { kind = "say", text = "There was screaming in the street that day, and then there was smoke. Somebody banged on the shutters and called: Ezra, leave it! Run!" },
        { kind = "say", text = "And he looked at his drawers. It was a whole life's work. And he said: I have customers in the morning." },
        { kind = "note", text = "Wait here. Then go on in the same voice." },
        { kind = "say", text = "He bolted the door. He laid wet cloths along the sill. And when the dead came in the back way, he kept them off the shelves with a broken chair, until he could not lift his arms." },
        { kind = "say", text = "And he saved it. That is the strange thing. The city has burned all these years, and it burns tonight. And in there it lies, every leaf, as dry as the day he cut it." },
        { kind = "say", text = "He is there, too. He got up again, like the rest of them. He does not know the prince, or the king, or what year it is. He only knows that someone is after his tobacco." },
        { kind = "say", text = "There is an old dwarf at Light's Hope who would give a great deal for one pouch of it. People have gone in for his sake. They say that the bell still works." },
        { kind = "say", text = "You will see greater things in there than a shop. You will see what a prince can do. But if you come to a small door, and a bell rings, then do something for me." },
        { kind = "say", text = "Wipe your feet. And tell him that you will keep it dry, and keep it away from the fire." },
      },
    },
  },
})
