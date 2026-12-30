local _, ns = ...

-- Bundled lore retelling: Blackfathom Deeps (Ashenvale). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:blackfathom",
  schema = 1,
  rev = 1,
  title = "The Turtle Who Stayed",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "When the temple of the moon went under the sea, everyone was gone but one. He looked after it for ten thousand years.",
    zones = { "Ashenvale", "Blackfathom Deeps" },
    faction = "Neutral",
    tone = "tragic",
    tags = { "night elf", "elune", "temple", "turtle", "dungeon", "short" },
    suits = { "NightElf", "Tauren", "Alliance" },
  },
  background = {
    { heading = "Names", text = "Ghamoo-ra, the giant turtle in the deeps.\nElune, the goddess of the moon.\nThe Twilight's Hammer, a cult that serves the Old Gods.\nThe turtle's thoughts and his long watch are invented for the tale." },
    { heading = "Places", text = "Blackfathom Deeps, a sunken temple on the Zoram Strand in Ashenvale.\nIts old name was Lathar'Lazal, the Seat of the Sky." },
    { heading = "Facts", text = "The temple was built for Elune long before the world was broken. It stood among bridges and lakes.\nQueen Azshara had a hand in it, and creatures of all kinds lived in its waters.\nThe Sundering sank it under the sea.\nMuch later the Twilight's Hammer came, led there by dreams.\nThey found a gentle old turtle that still lived there, hurt him for years until his mind broke, and named him Ghamoo-ra." },
    { heading = "If asked...", text = "What do they worship down there? \"Something that lives in the deepest hall. It was not there when the temple was built.\"\nCan he be healed? \"I have asked druids. They looked away.\"\nHow big is he? \"You will take him for part of the cave.\"" },
    { heading = "Sources", text = "Blackfathom Deeps - https://warcraft.wiki.gg/wiki/Blackfathom_Deeps\nGhamoo-ra - https://warcraft.wiki.gg/wiki/Ghamoo-ra\nTwilight Lord Kelris - https://warcraft.wiki.gg/wiki/Twilight_Lord_Kelris\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "A quiet one. Tell it as if you had known him." },
        { kind = "say", text = "There is a temple under this shore. It was built for the moon, more than ten thousand years ago, with bridges over bright water.", variants = {
          NightElf = "There is a temple under this shore. Our people built it for Elune, more than ten thousand years ago, with bridges over bright water.",
        } },
        { kind = "say", text = "The Queen came to see it. Pilgrims came. And all sorts of creatures lived in the pools, and nobody ever did them any harm." },
        { kind = "say", text = "One of them was a turtle. He was young then, I think. About so big." },
        { kind = "emote", text = "holds up both hands, as far apart as the ends of a loaf of bread." },
        { kind = "say", text = "Then the world broke. You know that tale. The sea came in over the land, and the temple went down, and the lamps went out one after the other." },
        { kind = "say", text = "The priestesses were gone. The Queen was gone. And the turtle looked around him, and it was wet. For a turtle that is no disaster. So he stayed." },
        { kind = "say", text = "He stayed for ten thousand years. He swam through the great hall, and he slept below the altar, and he grew. When the moon was full a little of it came down through the water, and he went and lay in it." },
        { kind = "say", text = "Nobody had asked him to look after the place. But he was the only one left who had seen what it was for." },
        { kind = "note", text = "From here on, slower." },
        { kind = "say", text = "And then, not long ago, there were voices on the stairs. And lamps. He swam up to see. I think that he was glad." },
        { kind = "say", text = "They wore dark hoods. The Twilight's Hammer. They had been called there by bad dreams, and they had come to pray in the deepest hall. But not to the moon." },
        { kind = "say", text = "They needed a watchdog for their door. And there he was, as big as a barn, and gentle." },
        { kind = "say", text = "It took them years. You cannot frighten a creature like that. So they hurt him, a little every day, until there was nobody left in there to hurt." },
        { kind = "say", text = "They gave him a name, too. Ghamoo-ra. He had never needed one before." },
        { kind = "say", text = "So now he guards the temple again. He does not know that he does. He will come at you out of the black water, and you will have to do what you have to." },
        { kind = "say", text = "I only ask one thing. When it is over, and it is quiet, put out your torches for a moment. See if the moon comes down." },
      },
    },
  },
})
