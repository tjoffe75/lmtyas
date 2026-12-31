local _, ns = ...

-- Bundled lore retelling: Nathanos Marris, later Blightcaller (Eastern Plaguelands). Original
-- wording; facts from the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:nathanos",
  schema = 1,
  rev = 2,
  title = "The Lamp at Marris Stead",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "A farmer's boy became the only human ranger lord there ever was. He is still at the farm. Do not knock.",
    zones = { "Eastern Plaguelands" },
    faction = "Horde",
    tone = "tragic",
    tags = { "ranger", "sylvanas", "plague", "forsaken", "farm" },
    suits = { "Scourge", "Horde" },
  },
  background = {
    { heading = "Names", text = "Nathanos Marris, a human ranger. Today he is called the Blightcaller.\nSylvanas Windrunner, ranger-general of the high elves, now the Banshee Queen.\nRamstein the Gorger, a thing sewn together from corpses.\nThe arrow maker who tells it, invented for the tale. So is the lad with the arrow." },
    { heading = "Places", text = "Marris Stead, a farm in the Eastern Plaguelands.\nStratholme, the burning city to the north." },
    { heading = "Facts", text = "No other human has ever been made a ranger lord. Many elves were against it.\nRamstein killed him at his own house when the plague came.\nHe rose as a mindless servant of the Lich King.\nSylvanas had broken free herself. She searched for him, and freed him.\nHe is her champion, and he has gone back to his old farm." },
    { heading = "If asked...", text = "Did they love each other? \"I make arrows.\"\nIs he dangerous? \"You'd have to get within three hundred yards to ask him. You wouldn't get within three hundred yards.\"\nWas he a kind man? \"Never. He was right, though, about the bow.\"" },
    { heading = "Sources", text = "Nathanos Blightcaller - https://warcraft.wiki.gg/wiki/Nathanos_Blightcaller\nMarris Stead - https://warcraft.wiki.gg/wiki/Marris_Stead\nSylvanas Windrunner - https://warcraft.wiki.gg/wiki/Sylvanas_Windrunner\nRamstein the Gorger - https://warcraft.wiki.gg/wiki/Ramstein_the_Gorger\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You make arrows, and you see everything through arrows. Two people in this never say what they feel. You must not say it for them." },
        { kind = "emote", text = "draws an arrow from an invisible quiver, and looks along the shaft with one eye shut." },
        { kind = "say", text = "You can tell a lot from how a person looses an arrow. I make them. People bring me ones they've found, and I tell them who to stay away from." },
        { kind = "say", text = "I'd one brought to me from the Eastern Plaguelands. Black fletching, very plain. It had gone in at the visor. The lad told me there'd been a lamp in the window of a farm, and they'd gone up to knock." },
        { kind = "say", text = "I knew it. I'd known that hand when it was shooting grey goose. He was a farmer's boy, Nathanos Marris, and he shot crows, and then he got bored and shot apples, and then he shot the stalks." },
        { kind = "say", text = "He was a horrible lad. He'd tell you that your bow was wrong, and it'd be wrong. In a regiment they'll put up with that, as long as it's you that's coming home." },
        { kind = "say", text = "He was lying in a wood one day, watching some trolls. The trolls were watching two elves. He'd three arrows on him." },
        { kind = "anim", token = "POINT" },
        { kind = "say", text = "I heard that there were seven trolls. I've never been able to work out how you'd do it." },
        { kind = "say", text = "One of the elves was Sylvanas Windrunner. She walked round and had a look at each of them, and then she looked at him, with the mud all down his front. She said, \"Your stance is appalling.\"" },
        { kind = "say", text = "\"You're welcome,\" he said." },
        { kind = "note", text = "Let them smile. There is not much more of that to come." },
        { kind = "say", text = "She took him home and corrected it. A human, in the elves' own forest. They let him know what he smelled like. When she was made ranger-general she named him ranger lord, and her whole court got up and objected, and she let them finish.", variants = {
          Alliance = "She took him home and corrected it. When she was made ranger-general she named him ranger lord, and her whole court got up and objected. There's never been another human one. We ought to have a statue, and you'll see why we don't.",
        } },
        { kind = "say", text = "I've been asked what there was between them. I make arrows. I know she came to the farm once, before the war, and her horse was there in the morning." },
        { kind = "emote", text = "shields a small invisible flame with one hand." },
        { kind = "say", text = "The plague came down that road. He'd a stone house and a full quiver. What came to the door was called Ramstein, and it had been stitched together out of people from the next village. You can't stop a thing like that with a broadhead." },
        { kind = "note", text = "Say the next line flat, and close your hand." },
        { kind = "emote", text = "closes their hand." },
        { kind = "say", text = "That was him dead." },
        { kind = "say", text = "He was up again, though. They all were, in those days. He walked where he was told to and he ate what was there. I wouldn't have known his work, then, he was using his teeth." },
        { kind = "say", text = "She was dead as well. They'd done it to her in front of her own city, and made her into something that screams. She got loose from it. She'd a ruin to live in and ten thousand people who didn't know what they were.", variants = {
          Scourge = "She was dead as well. They'd made her into something that screams. She got loose from it, and she got us loose, and I was one of those. There were ten thousand of us, and we didn't know what we were. You'd think she'd have been busy.",
        } },
        { kind = "say", text = "She sent out her rangers to look for somebody. They thought it'd be a general. She said it was a farmer, and that he'd be rude." },
        { kind = "note", text = "Quietly. She does not raise her voice." },
        { kind = "say", text = "He was in a ditch. He went for her throat. I was told how many arrows it took to pin him down, and I was told she did it herself, and she didn't put one of them anywhere that mattered." },
        { kind = "say", text = "She got down in the muck and said his name. She went on saying it. It'd been going on for some time when he answered." },
        { kind = "emote", text = "opens their hand again, slowly, as if there were a light in it." },
        { kind = "say", text = "The ranger who told me this was standing ten yards away. I asked her what he said. She said it sounded like a complaint." },
        { kind = "say", text = "He's her champion these days. The Blightcaller. He went after that stitched thing for months, right up to the gates of Stratholme, and it won't come out. I've had some of those arrows here too. He was angry, and there's not a bad one in the bunch." },
        { kind = "say", text = "When he's done he goes back to the farm. There's no roof on it. They keep sending heroes, and somebody has to go and fetch them. The lad asked me what he's got in there that he's guarding." },
        { kind = "emote", text = "turns the arrow over, and holds it closer to the light." },
        { kind = "say", text = "I told him it's a good place to see the road from. You'd know anybody coming. You'd know them a mile off by how they sit a horse." },
      },
    },
  },
})
