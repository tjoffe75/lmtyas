local _, ns = ...

-- Bundled lore retelling: Grom Hellscream and Cenarius (Ashenvale), told from two sides.
-- Original wording; facts from the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:grom_cenarius",
  schema = 1,
  rev = 3,
  title = "Blood in Ashenvale",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "Axes in an old forest, a demigod's anger and a tainted fountain. Told as the orcs tell it, or as the night elves do.",
    zones = { "Ashenvale" },
    faction = "Neutral",
    tone = "tragic",
    tags = { "orc", "demigod", "warsong", "forest" },
    suits = { "Orc", "Horde", "NightElf", "Alliance" },
  },
  background = {
    { heading = "Names", text = "Grom Hellscream, who led the Warsong.\nCenarius, a demigod of the wild, a keeper of the forest.\nMannoroth, a pit lord of the Burning Legion.\nThrall, who led the orcs across the sea and urged caution.\nThe night elves, who guard Ashenvale.\nThe orc and the night elf on the ship, and the passenger who tells it, invented for the tale." },
    { heading = "Places", text = "Ashenvale, the great forest of Kalimdor.\nA fountain whose place the tales do not name." },
    { heading = "Facts", text = "After the orcs landed in Kalimdor, the Warsong clan cut timber in Ashenvale.\nNight elves who objected were driven off.\nCenarius, thinking them scouts of the Legion, struck back with treants and night elves.\nThe clan drank from a fountain tainted by Mannoroth's blood.\nThrall had warned them against it.\nThe taint stirred their old rage, and they killed Cenarius.\nThe night elves hardened against the Horde." },
    { heading = "If asked...", text = "Where is the fountain? \"They wouldn't say. Neither of them. It's the one thing they agreed on.\"\nWas Grom a villain? \"Ask the one with the chicken leg, and then ask the other one.\"\nWas Cenarius wrong? \"He thought they were the Legion. An hour later they nearly were.\"\nWhat came after? \"You've seen them look at each other.\"\nDid the tree have a name? \"She'd gone. He's still asking.\"" },
    { heading = "Sources", text = "Cenarius - https://warcraft.wiki.gg/wiki/Cenarius\nGrommash Hellscream - https://warcraft.wiki.gg/wiki/Grommash_Hellscream\nMannoroth - https://warcraft.wiki.gg/wiki/Mannoroth\nWarsong clan - https://warcraft.wiki.gg/wiki/Warsong_clan\nAshenvale - https://warcraft.wiki.gg/wiki/Ashenvale\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Two people told you this, and they could not stand each other. Do not decide who was right." },
        { kind = "emote", text = "clears a space on each side of the fire, as if two people were going to sit there." },
        { kind = "say", text = "Never sit down to supper between an orc and a night elf. I did it for six days, on a ship out of Ratchet, because there was only the one table." },
        { kind = "say", text = "Third evening, the orc said something about timber. By the time they were done I'd heard the whole of Ashenvale twice, and the cook had gone to bed." },
        { kind = "say", text = "It's about Grom Hellscream, who led the Warsong clan. When the orcs landed in Kalimdor they needed wood, and he went up into Ashenvale to cut some." },
      },
      choice = {
        prompt = "Who do you want to hear it from?",
        options = {
          { label = "As the orcs tell it", target = "orcs" },
          { label = "As the night elves tell it", target = "elves" },
        },
      },
    },
    orcs = {
      lines = {
        { kind = "say", text = "He talked with his mouth full, so picture that. \"We'd been weeks at sea,\" he said. \"We had kids with us. You get to a place with trees on it, you cut some down. That's a roof. That's a fire.\"" },
        { kind = "say", text = "\"Nobody had put up a sign,\" he said. \"Then there's people shouting at us out of the leaves, in elf. We ran them off. You'd have done the same.\"" },
        { kind = "say", text = "\"And then the trees came. The trees! Have you ever tried to hit a tree that's hitting you back?\"" },
        { kind = "emote", text = "waves a chicken leg to make the point." },
        { kind = "say", text = "\"That was Cenarius. Half stag, big as a barn, some kind of god. If he told us what we'd done, I didn't hear it over the screaming.\"" },
        { kind = "say", text = "\"There were fewer of us round the fire every night. Hellscream used to walk round and count. You want to know why he did it? That's why he did it.\"" },
        { kind = "say", text = "He pushed his plate away then, and there was still food on it." },
      },
      next = "fountain",
    },
    elves = {
      lines = {
        { kind = "say", text = "She'd been very quiet up to then. She laid her knife down beside her plate. \"I knew some of those trees,\" she said." },
        { kind = "say", text = "\"There was one I used to sleep in, off patrol. I'd slept in it for two hundred years. They were burning it to cook a pig.\"" },
        { kind = "say", text = "\"We told them to stop. I want that understood. We stepped out where they could see us and we told them. They drove us off with axes.\"" },
        { kind = "emote", text = "lays a knife down beside a plate, and straightens it." },
        { kind = "say", text = "\"Lord Cenarius thought it was the Legion come back. We all did. They were green, and the forest was on fire. What would you have thought?\"" },
        { kind = "say", text = "\"He used to know every fawn by name, in the spring. He went down there with the treants to put an end to it, and he very nearly had.\"" },
        { kind = "say", text = "She asked if anyone wanted her bread. None of us did." },
      },
      next = "fountain",
    },
    fountain = {
      lines = {
        { kind = "say", text = "The next part they told the same. It was the only time neither of them interrupted." },
        { kind = "say", text = "The Warsong were losing. And there was a fountain, and neither of them would say where, with the blood of a pit lord in the water. Mannoroth. The orcs knew that taste. It had made slaves of them once." },
        { kind = "say", text = "Thrall had warned them about it. They drank it anyway.", variants = {
          Orc = "Thrall had warned us about it. We drank it anyway. I say we. I wasn't born, and I still say we.",
        } },
        { kind = "say", text = "After that they could have fought anything. They went back up into the trees and they killed him. It didn't take long, the orc said. He said that's what he remembers, that it was easy." },
        { kind = "emote", text = "moves their hands apart, and looks at the gap between them." },
        { kind = "say", text = "The elf said the birds stopped. She stood and waited for them to start again, and when it got dark she went home." },
        { kind = "say", text = "Mannoroth had the whole clan on a chain by then, the way it was before. They'd got their wood." },
        { kind = "say", text = "I thought there'd be blows. I'd moved the lamp." },
        { kind = "say", text = "\"I was nineteen,\" said the orc. She looked at him for a good long while. \"I was four thousand and something,\" she said, and he laughed, and I don't believe he'd meant to." },
        { kind = "say", text = "People want me to say they shook hands. They didn't. She slung her hammock up at the other end of the ship, and at Booty Bay she got off without saying goodbye to anyone." },
        { kind = "say", text = "He went after her. He ran right down the quay with his boots undone, and I thought, here we go. He only wanted to know if it had had a name. The tree." },
      },
    },
  },
})
