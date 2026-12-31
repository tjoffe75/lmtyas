local _, ns = ...

-- Bundled lore retelling: Blackfathom Deeps (Ashenvale). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:blackfathom",
  schema = 1,
  rev = 3,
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
    { heading = "Names", text = "Ghamoo-ra, the giant turtle in the deeps.\nElune, the goddess of the moon.\nThe Twilight's Hammer, a cult that serves the Old Gods.\nThe animal doctor who tells it is invented. So are the turtle's long watch, the hollow by the altar and the rings on the shell. Nobody has counted them." },
    { heading = "Places", text = "Blackfathom Deeps, a sunken temple on the Zoram Strand in Ashenvale.\nIts old name was Lathar'Lazal, the Seat of the Sky." },
    { heading = "Facts", text = "The temple was built for Elune long before the world was broken. It stood among bridges and lakes.\nQueen Azshara had a hand in it, and creatures of all kinds lived in its waters.\nThe Sundering sank it under the sea.\nMuch later the Twilight's Hammer came, led there by dreams.\nThey found a gentle old turtle that still lived there, hurt him for years until his mind broke, and named him Ghamoo-ra." },
    { heading = "If asked...", text = "What do they worship down there? \"Something in the last hall. I didn't go and look. I do cows.\"\nCan he be healed? \"I had a hoof knife and some salve. No.\"\nHow big is he? \"You'll take him for part of the cave. Then he'll move.\"" },
    { heading = "Sources", text = "Blackfathom Deeps - https://warcraft.wiki.gg/wiki/Blackfathom_Deeps\nGhamoo-ra - https://warcraft.wiki.gg/wiki/Ghamoo-ra\nTwilight Lord Kelris - https://warcraft.wiki.gg/wiki/Twilight_Lord_Kelris\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You are an animal doctor. Blunt, practical, and not good at hiding what you feel about people who hurt animals." },
        { kind = "emote", text = "wipes their hands on a cloth, one finger at a time." },
        { kind = "say", text = "Cows, mostly. I do cows, sheep, the odd nightsaber. I have been bitten by everything you can name. I got called out to Blackfathom to look at a turtle." },
        { kind = "say", text = "That's the temple, up on the Zoram Strand. It's under the sea now. Ten thousand years ago it was out in the open, with bridges and pools, and it was for the moon. The elves had animals in the water, and the rule was that you left them alone.", variants = {
          NightElf = "That's the temple, up on the Zoram Strand. It's under the sea now. When my people built it, it was out in the open, with bridges and pools, and it was Elune's. We had animals in the water there, and the rule was that you left them alone.",
        } },
        { kind = "say", text = "He'd have been one of those. He'd have been about like this." },
        { kind = "emote", text = "holds up both hands, as far apart as the ends of a loaf of bread." },
        { kind = "say", text = "Then the world broke, and the sea came in on top. Everyone drowned or ran. He was a turtle. It got wetter." },
        { kind = "say", text = "It's all on the shell, what he did after that. They put on a ring a year, like a tree. I sat down and counted. How many would you say?" },
        { kind = "note", text = "Let them guess. Shake your head at every number." },
        { kind = "say", text = "More. Ten thousand. They're good rings, close and even. He ate well. He slept in the one place, up by the altar, there's a hollow worn in the stone." },
        { kind = "say", text = "There's a hole in the roof there. When the moon's full, it comes down through the water, and it lands right in that hollow. He'd worked that out. You can't tell me that they're stupid." },
        { kind = "note", text = "Stop there for a moment. The next part makes you angry. Keep it down." },
        { kind = "say", text = "Then you come to the last bit, right at the edge. The rings go wrong." },
        { kind = "say", text = "Some people had moved in. The Twilight's Hammer. They'd had bad dreams, and they'd come to pray to whatever was sending them. They wanted something big to put in front of the door." },
        { kind = "say", text = "You'll get an animal to guard a door if you feed it. Any farmer knows that. These people wanted it quicker, or they wanted it nastier. He was as gentle as a cow, and he was the size of a barn, and he swam up to see who it was." },
        { kind = "say", text = "They hurt him. It wasn't in a temper. I've seen what a temper does. This was a bit every day, for years, and always in a new place. I stopped counting at the left foreleg." },
        { kind = "emote", text = "folds the cloth, and goes on folding it when it is already small." },
        { kind = "say", text = "You get a look in the eye when there's no one at home. I have seen it in a dog. I've never seen it in something that old." },
        { kind = "say", text = "They had a name for him. Ghamoo-ra. He'd managed ten thousand years without one." },
        { kind = "say", text = "They wanted to know what I could do. I had a bag with me. It's got a hoof knife in it, and some salve.", variants = {
          Tauren = "They wanted to know what I could do. I had a bag with me. It's got a hoof knife in it, and some salve. I sang to him, the way my mother did with the old kodo. One of his feet stopped moving. It might have been that he was tired.",
        } },
        { kind = "say", text = "He'll come at you, when you go down there. He'll come up out of the black water, and he won't stop. You'll have to do what I'd have done if I'd had something bigger with me. Go in behind the front leg. It's quick there." },
        { kind = "emote", text = "puts the cloth away." },
        { kind = "say", text = "It was cloudy, the night I went. I think about that. So you go when the moon's full. And when it's done, put your torches out for a minute, and let him have the light." },
      },
    },
  },
})
