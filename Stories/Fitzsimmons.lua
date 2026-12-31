local _, ns = ...

-- Bundled lore retelling: First Mate Fitzsimmons and the Third Fleet (Wetlands). Original
-- wording; facts from the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:fitzsimmons",
  schema = 1,
  rev = 3,
  title = "One More Drink for Fitzsimmons",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "A fish seller in Menethil Harbor does not believe in ghosts, and is tired of being asked. Then there is the matter of the jug.",
    zones = { "Wetlands" },
    faction = "Alliance",
    tone = "eerie",
    tags = { "ghost", "ship", "curse", "harbour", "short" },
    suits = { "Human", "Dwarf", "Alliance" },
  },
  background = {
    { heading = "Names", text = "Fitzsimmons, once first mate of the Wave Mistress.\nHalyndor, captain of the Intrepid.\nGlorin Steelbrow, a priest at the harbour.\nThe Eye of Paleth, a cursed black orb.\nThe fish seller who tells it and the traveller with the warm jug, invented for the tale." },
    { heading = "Places", text = "Menethil Harbor, in the Wetlands.\nThe wrecks of the Third Fleet, along the coast." },
    { heading = "Facts", text = "The Third Fleet of Kul Tiras was burned by red dragons under orc riders.\nFitzsimmons was the only one who lived. He drank to forget it.\nThe dead crews cannot rest, because their captain coveted the Eye.\nTravellers bring the Eye to the priest, sent by Fitzsimmons.\nThe priest cleansed it long ago, and Fitzsimmons is dead." },
    { heading = "If asked...", text = "Then who brings the Eye back? \"I'd say the tide. The priest shut the door on me.\"\nIs he dangerous? \"There's no he. He's thirsty, that's all.\"\nDid you give him the mead? \"I left the jug where it was, the second time. It was only being tidy.\"" },
    { heading = "Sources", text = "The Third Fleet - https://warcraft.wiki.gg/wiki/The_Third_Fleet\nThe Cursed Crew - https://warcraft.wiki.gg/wiki/The_Cursed_Crew\nLifting the Curse - https://warcraft.wiki.gg/wiki/Lifting_the_Curse\nThe Eye of Paleth - https://warcraft.wiki.gg/wiki/The_Eye_of_Paleth\nCaptain Halyndor - https://warcraft.wiki.gg/wiki/Captain_Halyndor\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You do not believe in ghosts, and you are getting tired of being asked. Matter-of-fact all the way. Do not hint at the end." },
        { kind = "say", text = "Before anybody asks, no. There's no ghost. I sell fish in Menethil, I get asked about it every single day, and I'm going to tell it once." },
        { kind = "say", text = "Who here believes in ghosts? Hands up. Right. You lot can sit at the back." },
        { kind = "say", text = "A man bought two herring from me one evening. He was a traveller, a decent sort, and he said there was an old boy at the end of the quay who was shaking with cold, and was there anywhere he could get him a drink." },
        { kind = "say", text = "I sent him to the inn. They keep mead in the cellar. I saw him go past with a jug. That's all in order so far." },
        { kind = "emote", text = "hugs both arms round something about the size of a jug." },
        { kind = "say", text = "The old boy told him his name was Fitzsimmons and he'd been a first mate. Third Fleet, out of Kul Tiras. Now, that was real. You can see the wrecks from here when the tide's low." },
        { kind = "say", text = "There were dragons, with orcs on them. They burned the lot. He was the only one who came out of the water, and he drank because he could still hear them shouting to each other from ship to ship.", variants = {
          Human = "There were dragons, with orcs on them. They burned the lot. My mother's brother was on one of those ships. This man was the only one who came out of the water, and he drank because he could still hear them shouting.",
        } },
        { kind = "say", text = "He said they still walked about out there, the crews. It was on account of a stone their captain had taken, a black one, like an eye. If somebody'd only fetch it and give it to the priest, they'd all be let go." },
        { kind = "note", text = "Glance toward the water, if there is any near you." },
        { kind = "say", text = "I'd have gone home. This fellow swam out. In October. He came back past my stall with no boots on and a cut on his head, and I said, what happened to you, and he said there were people on the wreck." },
        { kind = "say", text = "It'd have been seals." },
        { kind = "emote", text = "shows a closed fist, and does not open it." },
        { kind = "say", text = "He'd got a rusty box. He ran up to the priest's house with it, and I went along, because I'd shut by then. It's an old dwarf, Steelbrow. \"Father,\" he said, \"I've got it! Fitzsimmons sent me!\"" },
        { kind = "say", text = "I've known that priest for years. I'd never seen him sit down on a doorstep before." },
        { kind = "say", text = "\"Not again,\" he said." },
        { kind = "note", text = "Slow down. Say the rest like someone giving evidence." },
        { kind = "say", text = "He told us he'd cleansed that stone years back. He'd done it more than once. He'd buried Fitzsimmons himself, the winter before last. It was the drink." },
        { kind = "say", text = "We walked down to the end of the quay, all three of us. There was nobody there. There'd be an explanation for that. It was late." },
        { kind = "say", text = "The jug was on a post. I picked it up, because it was the inn's and they charge you for them." },
        { kind = "say", text = "It was still full. And it was warm, all round the middle, the way it goes when somebody's been holding on to it." },
        { kind = "emote", text = "wipes both hands down their front, twice." },
        { kind = "say", text = "That'll have been the sun. At midnight, in October. I know. I know! Do you want any fish or not?" },
      },
    },
  },
})
