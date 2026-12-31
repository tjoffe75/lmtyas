local _, ns = ...

-- Bundled lore retelling: Sen'jin and the Darkspear (Durotar). Original wording; facts from the
-- cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:senjin",
  schema = 1,
  rev = 3,
  title = "The Chieftain Who Saw the Ships",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "An old witch doctor dreams of a stranger who will lead his people off a doomed island. The dream leaves one thing out.",
    zones = { "Durotar", "Stranglethorn Vale" },
    faction = "Horde",
    tone = "heroic",
    tags = { "troll", "darkspear", "vision", "sea", "thrall" },
    suits = { "Troll", "Orc", "Horde" },
  },
  background = {
    { heading = "Names", text = "Sen'jin, chieftain and witch doctor of the Darkspear.\nVol'jin, his son, who led the tribe after him.\nThrall, who led the orcs over the sea.\nZar'jira, the Sea Witch.\nZalazane, a witch doctor who later turned on his own tribe.\nThe friend with the bucket, invented for the tale." },
    { heading = "Places", text = "Stranglethorn Vale, the Darkspear's old home.\nThe Darkspear Islands, out by the Maelstrom, now sunk.\nSen'jin Village, on the coast of Durotar.\nThe Echo Isles, just off that coast." },
    { heading = "Facts", text = "Stronger tribes drove the Darkspear out of Stranglethorn.\nOn their islands they were pressed by humans from Kul Tiras and by murlocs who served the Sea Witch.\nSen'jin had a vision of a young orc seer who would lead his people away.\nA storm drove Thrall's ships to the islands.\nMurlocs captured trolls, orcs and humans alike. Thrall broke free, but Sen'jin was given to the Sea Witch.\nHe asked Thrall to take the tribe to safety.\nThe islands sank. The Darkspear joined the Horde." },
    { heading = "If asked...", text = "Did he know he would die? \"He walked his boy further than he had to. That's all I've got.\"\nWhat happened to the humans on the island? \"I've asked. He changes the subject.\"\nWho holds the Echo Isles? \"Zalazane. He was one of theirs. Don't bring it up at the fish.\"\nIs the Sea Witch dead? \"My friend won't go near a boat. You decide.\"" },
    { heading = "Sources", text = "Sen'jin - https://warcraft.wiki.gg/wiki/Sen'jin\nDarkspear tribe - https://warcraft.wiki.gg/wiki/Darkspear_tribe\nSea Witch - https://warcraft.wiki.gg/wiki/Sea_Witch\nEcho Isles - https://warcraft.wiki.gg/wiki/Echo_Isles\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You like boats as little as anyone can. Be funny as far as the cages. Then stop being funny." },
        { kind = "emote", text = "takes hold of the log with both hands, as if the ground were moving." },
        { kind = "say", text = "An old friend of mine was on the most famous voyage there's ever been. He crossed the great sea with Thrall. He spent it with his head in a bucket, and he'd like that left out.", variants = {
          Orc = "My father was on the most famous voyage there's ever been. He crossed the great sea with Thrall. He spent it with his head in a bucket, and he'd like that left out.",
        } },
        { kind = "say", text = "There was a storm. It took the masts off half the ships, and it threw them up on some islands that weren't on the chart." },
        { kind = "say", text = "He crawled out on the sand and kissed it. When he looked up, there was an old troll standing over him, who said they were late." },
        { kind = "anim", token = "WAVE" },
        { kind = "say", text = "That was Sen'jin, chief of the Darkspear. He was a witch doctor, and he'd had a vision, months before. A young orc was going to come over the water and take his people off that island.", variants = {
          Troll = "That was Sen'jin, our chief. He was a witch doctor, and he'd had a vision, months before. A young orc was going to come over the water and take us off that island.",
        } },
        { kind = "say", text = "They needed taking. Every bigger tribe in Stranglethorn had had a go at the Darkspear, and this was where they'd washed up. There were humans from Kul Tiras at one end of the island and murlocs all round the rest." },
        { kind = "say", text = "The young orc was Thrall. He'd got seaweed down his collar at the time, so I think it's to the old man's credit that he recognised him." },
        { kind = "say", text = "Sen'jin had a son, Vol'jin. He'd just packed him off into the jungle on some business with the spirits, and he'd walked him a lot further along the path than he needed to." },
        { kind = "say", text = "They went for the humans together, and it was going well, and then the murlocs came up. They didn't kill anyone. They'd brought nets." },
        { kind = "note", text = "No more jokes from here." },
        { kind = "say", text = "There were cages, underneath. Orcs, trolls, the humans as well, all in together in the dark. There was something down there that got fed. The trolls called her the Sea Witch, and they only said it once." },
        { kind = "emote", text = "lets go of the log." },
        { kind = "say", text = "They came and took people one at a time. You could hear which way they went." },
        { kind = "say", text = "Thrall got his door open. He went along the row and opened the others, and everyone ran for the beach, my friend with them. He's never pretended he didn't.", variants = {
          Orc = "Thrall got his door open. He went along the row and opened the others, and everyone ran for the beach, my father with them. He never pretended he didn't.",
        } },
        { kind = "say", text = "Thrall went the other way, down, because they'd taken the old man." },
        { kind = "say", text = "He was too late. Sen'jin could still talk, just about. He asked him to get the tribe off the island. He didn't ask for anything else." },
        { kind = "say", text = "Say you had a vision. There's a boat coming to save your family, and you can see it, clear as day, with everyone aboard. What's the first thing you'd look for?" },
        { kind = "note", text = "Let them answer. Somebody will get there." },
        { kind = "say", text = "I'd look for me. I'd want to see where I was sitting." },
        { kind = "say", text = "I think he'd looked. I think he'd known for months." },
        { kind = "say", text = "The island was breaking up. They got everyone aboard they could find. There was a troll on each side of my friend, hauling on the same rope, and they hadn't a word in common, and he was sick on them both.", variants = {
          Orc = "The island was breaking up. They got everyone aboard they could find. There was a troll on each side of my father, hauling on the same rope, and they hadn't a word in common, and he was sick on them both.",
        } },
        { kind = "say", text = "They landed in Durotar. It's all dust and scorpions, it's a horrible place, and he lay down flat on it and wouldn't get up." },
        { kind = "say", text = "The trolls built a village there, right on the shore, and named it after the old man. The Darkspear have been with the Horde ever since.", variants = {
          Troll = "We built a village there, right on the shore, and named it after the old man. We've been with the Horde ever since.",
        } },
        { kind = "say", text = "He goes there once a year, my friend, and they give him fish. He can't stand fish. He has two helpings.", variants = {
          Orc = "My father went there once a year, and they gave him fish. He couldn't stand fish. He always had two helpings.",
        } },
      },
    },
  },
})
