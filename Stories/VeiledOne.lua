local _, ns = ...

-- Bundled lore retelling: the Shal'nan and the flight of the Skyborne (Feralas, Zephras Isle).
-- Original wording; facts from the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:veiled_one",
  schema = 1,
  rev = 2,
  title = "The Face Behind the Golden Mask",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "A rebel with no name and no face led his people out of a cruel city and asked the wind for a home. The wind said yes.",
    zones = { "Feralas", "Zephras Isle" },
    faction = "Neutral",
    tone = "heroic",
    tags = { "skyborne", "rebellion", "wind", "zephras", "mask" },
    suits = { "Skyborne", "NightElf" },
  },
  background = {
    { heading = "Names", text = "The Shal'nan, or Veiled One, who led the rebels.\nPrince Tortheldrin, ruler of Eldre'Thalas.\nThe wind spirits, who gave the rebels a home.\nThe Skyborne, the people who came of them.\nThe mask maker who tells it and the customer in the shop, invented for the tale." },
    { heading = "Places", text = "Eldre'Thalas in Feralas, called Dire Maul today.\nEldre'narr, once a harbour on the west coast.\nZephras Isle, which flies in the realm of air." },
    { heading = "Facts", text = "The prince planned to draw power from a world of demons. Those who spoke against it died in one night.\nThe rebels stormed his sanctum on the eve of the ritual. Only the Shal'nan came out of that room alive.\nThe soldiers at the harbour were told to kill them, but let them take the ships.\nThe wind spirits lifted an island out of the world for them.\nHe gave up power once his people could rule themselves.\nThe spirits have since vanished, and he as well. The isle is breaking apart." },
    { heading = "If asked...", text = "What was his name? \"That's what the mask's for.\"\nWhat happened in the sanctum? \"One went in with a lot of others, and one came out. I've made what I can of that.\"\nWhere did he go? \"He told them at dinner he was going. He didn't say where.\"" },
    { heading = "Sources", text = "Skyborne - https://warcraft.wiki.gg/wiki/Skyborne\nZephras Isle - https://warcraft.wiki.gg/wiki/Zephras_Isle\nPrince Tortheldrin - https://warcraft.wiki.gg/wiki/Prince_Tortheldrin\nDire Maul - https://warcraft.wiki.gg/wiki/Dire_Maul\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You make masks for a living, and you talk about this one as a piece of work. Use one hand as the mask, at the start and at the end." },
        { kind = "emote", text = "covers their face with one open hand, and looks out between the fingers." },
        { kind = "say", text = "Tell me who's behind this. You saw me sit down, so you're cheating." },
        { kind = "say", text = "I make masks. Festivals, mostly. Owls sell, foxes sell. Every year some young fool comes in and asks me for a plain one, gold, with no mouth, and I know who he's been reading about." },
        { kind = "say", text = "It was made for a city in Feralas called Eldre'Thalas. There are ogres in it these days. It had the best library in the world once, and it was starving to death." },
        { kind = "say", text = "They were elves, and they'd lived on magic the way I live on bread. The Well that it came from was gone. Picture a whole city of fine people in lovely halls with the shakes." },
        { kind = "say", text = "Their prince had a plan. He'd open a door into some other world and drink from there. It'd only be a small door." },
        { kind = "say", text = "Several people stood up and reminded him what had come through the last one. They did it properly, in council, with their names on the paper." },
        { kind = "emote", text = "lets the hand sink from their face." },
        { kind = "say", text = "He had the paper, you see. He went down the list in one night. He took the cradles as well." },
        { kind = "note", text = "Quiet here. Then lift your hand to your face again." },
        { kind = "say", text = "That's what a mask is for. I've had customers think it's to look frightening. It's so that there's no name to put on a list." },
        { kind = "say", text = "Smooth gold. No smile on it, no scowl, nothing you could describe to a guard. They called him the Veiled One, and for all anybody knew he was the man selling them onions.", variants = {
          Skyborne = "Smooth gold. No smile on it, no scowl, nothing you could describe to a guard. Shal'nan, my people call him. For all anybody knew he was the man selling them onions.",
        } },
        { kind = "say", text = "A new tower of the prince's came down in the night. Gates turned out to be unlocked. Somebody whistled at him in the street, and four hundred people were all looking at their shoes." },
        { kind = "say", text = "That went on until the evening before the door was to be opened. They'd run out of time to be clever, and they rushed the place." },
        { kind = "say", text = "I'd give a lot to know what went on in that last room. The spell cracked, and there were things in the cracks. A good many went in. The mask came out." },
        { kind = "emote", text = "is silent, with the hand still raised." },
        { kind = "say", text = "He was asked about it for the rest of his life. He'd turn and look out of the window. With a mask on, that's a very long answer." },
        { kind = "note", text = "Pick up the pace. They are running now." },
        { kind = "say", text = "They ran for the coast with the children on their backs. The harbour guard had orders to kill every one of them, and the harbour guard was standing in two rows, right across the quay." },
        { kind = "say", text = "Those soldiers looked straight ahead. They kept on looking straight ahead while an entire fleet was stolen from behind them." },
        { kind = "anim", token = "SALUTE" },
        { kind = "say", text = "The prince had quicker ships. By the time the rebels had scraped up onto an island, there were sails all the way across the sea, and they'd nowhere left to run to." },
        { kind = "say", text = "There was a good wind blowing. That's all they had. He walked up to the top and he asked it, out loud, whether it would help. I've wondered if he took the mask off for that. I would have." },
        { kind = "emote", text = "raises one flat hand slowly, high above the fire." },
        { kind = "say", text = "The whole island got up out of the water and went. You can imagine the captains, with their hats blowing off." },
        { kind = "say", text = "They lived up there for thousands of years, with spirits for neighbours. He ran the place for as long as they needed somebody to. One day at dinner he told them they'd manage without him, and they did.", variants = {
          Horde = "They lived up there for thousands of years, with spirits for neighbours. He ran the place until they could do it themselves, and then he told them so, at dinner. I follow a good chief, and I still can't picture that.",
        } },
        { kind = "say", text = "The spirits have gone now, and he's gone, and the island's coming down in lumps. You'll have seen its people about. They walk as if the ground's too big." },
        { kind = "say", text = "One of them came into my shop. She stood in front of the plain gold one for a long while. She said the cheeks were wrong. I asked her how she'd know, and she bought a fox." },
        { kind = "emote", text = "covers their face with one hand once more, and looks round at everyone in turn." },
        { kind = "say", text = "I've altered the cheeks since. Try it on, it fits anyone." },
      },
    },
  },
})
