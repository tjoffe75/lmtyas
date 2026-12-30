local _, ns = ...

-- Bundled lore retelling: First Mate Fitzsimmons and the Third Fleet (Wetlands). Original
-- wording; facts from the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:fitzsimmons",
  schema = 1,
  rev = 1,
  title = "One More Drink for Fitzsimmons",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "An old sailor in Menethil Harbor begs you for a drink and tells you about a curse. Do not mention him to the priest.",
    zones = { "Wetlands" },
    faction = "Alliance",
    tone = "eerie",
    tags = { "ghost", "ship", "curse", "harbour", "short" },
    suits = { "Human", "Dwarf", "Alliance" },
  },
  background = {
    { heading = "Names", text = "Fitzsimmons, once first mate of the Wave Mistress.\nHalyndor, captain of the Intrepid.\nGlorin Steelbrow, a priest at the harbour.\nThe Eye of Paleth, a cursed black orb." },
    { heading = "Places", text = "Menethil Harbor, in the Wetlands.\nThe wrecks of the Third Fleet, along the coast." },
    { heading = "Facts", text = "The Third Fleet of Kul Tiras was burned by red dragons under orc riders.\nFitzsimmons was the only one who lived. He drank to forget it.\nThe dead crews cannot rest, because their captain coveted the Eye.\nTravellers bring the Eye to the priest, sent by Fitzsimmons.\nThe priest cleansed it long ago, and Fitzsimmons is dead." },
    { heading = "If asked...", text = "Then who brings the Eye back? \"I asked the priest that. He closed the door.\"\nIs he dangerous? \"Only thirsty.\"\nDid you give him the mead? \"Of course. I am not a monster.\"" },
    { heading = "Sources", text = "The Third Fleet - https://warcraft.wiki.gg/wiki/The_Third_Fleet\nThe Cursed Crew - https://warcraft.wiki.gg/wiki/The_Cursed_Crew\nLifting the Curse - https://warcraft.wiki.gg/wiki/Lifting_the_Curse\nThe Eye of Paleth - https://warcraft.wiki.gg/wiki/The_Eye_of_Paleth\nCaptain Halyndor - https://warcraft.wiki.gg/wiki/Captain_Halyndor\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Tell it as something that happened to a friend of yours. Do not hint at the end." },
        { kind = "say", text = "There is an old man on the quay at Menethil who will ask you for a drink. He asks nicely. My friend could never say no to that." },
        { kind = "say", text = "So he went down to the innkeeper's cellar and fetched him a jug of mead. And the old man held it in both hands, and his teeth stopped knocking together." },
        { kind = "emote", text = "holds an invisible jug close to their chest." },
        { kind = "say", text = "Fitzsimmons, he said. That was his name. First mate. He had sailed with the Third Fleet, out of Kul Tiras." },
        { kind = "say", text = "They met dragons, he said. Red ones, with orcs on their backs. The sails went first. You could hear the men call to each other from ship to ship." },
        { kind = "say", text = "They all burned, and he did not. He had lived with that for a good many years. He had not lived well with it. Hence the jug.", variants = {
          Human = "They all burned, and he did not. You know how our coast is. Everyone had lost somebody on those ships, and he was the one who came home. Hence the jug.",
        } },
        { kind = "say", text = "And they are out there still, he said. On the sandbank, on the wrecks. They walk about and they moan. It is the captain's fault. He took a thing he should not have." },
        { kind = "note", text = "Glance toward the water, if there is any near you." },
        { kind = "say", text = "It was a black stone, like an eye. Bring it to the priest, he begged my friend. Then they can sleep. Then I can sleep." },
        { kind = "say", text = "So my friend swam out. He is like that. He fought the dead for it, up to his neck in cold water. And he got it, in its rusty box." },
        { kind = "emote", text = "shows a closed fist, and does not open it." },
        { kind = "say", text = "He ran all the way to the priest's door. Father, he said, I have the Eye! Fitzsimmons sent me! And the old dwarf looked at it, and turned as white as salt." },
        { kind = "say", text = "Not again, he said." },
        { kind = "note", text = "Now slow down. Three short lines, and nothing after them." },
        { kind = "say", text = "I cleansed that stone years ago, he said. We thought that it was finished. And Fitzsimmons drank himself to death last winter. I buried him." },
        { kind = "say", text = "They went to the quay together. There was nobody there. Only the jug, standing on a post." },
        { kind = "say", text = "It was full." },
      },
    },
  },
})
