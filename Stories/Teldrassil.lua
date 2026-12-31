local _, ns = ...

-- Bundled lore retelling: the growing of Teldrassil (Teldrassil). Original wording; facts from
-- the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:teldrassil",
  schema = 1,
  rev = 3,
  title = "The Tree That Nobody Blessed",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "The night elves lost eternity, and one proud druid thought he could grow them a new one. It is a very large tree.",
    zones = { "Teldrassil", "Darnassus" },
    faction = "Alliance",
    tone = "mythic",
    tags = { "world tree", "druid", "fandral", "darnassus", "pride" },
    suits = { "NightElf", "Alliance" },
  },
  background = {
    { heading = "Names", text = "Fandral Staghelm, who led the druids in Malfurion's absence.\nMalfurion Stormrage, lost in the Emerald Dream.\nNordrassil, the old World Tree.\nNozdormu, the bronze dragon who is lord of time.\nThe house inspector who tells it, invented for the tale. So is the neighbour with the garden." },
    { heading = "Places", text = "Teldrassil, a tree in the Veiled Sea off Kalimdor.\nDarnassus, the elven city in its crown.\nDarkshore, the coast facing it." },
    { heading = "Facts", text = "Nordrassil gave the night elves immortality. It was lost at the end of the Third War.\nFandral persuaded the ancients of Darkshore that it was time to grow a new tree.\nThe name of the tree means Crown of the Earth.\nThe dragons did not bless it. Nozdormu found the wish arrogant.\nThe elves did not get their immortality back.\nFurbolgs and grell on the tree have gone mad, and sea beasts come ashore in Darkshore to die." },
    { heading = "If asked...", text = "What is wrong with the tree? \"I'm not able to say. I wrote \"see roots\", and I couldn't see the roots.\"\nWould Malfurion have grown it? \"I'd have liked to put that to him. He's asleep.\"\nIs it safe to live there? \"What did you put on the form?\"\nHow big is it? \"I ran out of tape before breakfast.\"" },
    { heading = "Sources", text = "Teldrassil - https://warcraft.wiki.gg/wiki/Teldrassil\nFandral Staghelm - https://warcraft.wiki.gg/wiki/Fandral_Staghelm\nNordrassil - https://warcraft.wiki.gg/wiki/Nordrassil\nDarnassus - https://warcraft.wiki.gg/wiki/Darnassus\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You inspect houses before people buy them. This is your report on a tree. Polite, thorough, and more and more uneasy." },
        { kind = "emote", text = "knocks on the nearest log, puts an ear to it, and makes a face." },
        { kind = "say", text = "Never buy a house for the view. Look at what's holding it up. I've inspected barns, I did a lighthouse once, and this is the only time I've been asked to look over a tree with a city in it." },
        { kind = "say", text = "I'll take it from the top. The owners are night elves. They'd had a tree before, a smaller one, on a mountain, with a blessing from the dragons on it. As long as that stood, they didn't die of old age.", variants = {
          NightElf = "I'll take it from the top. The owners are my own people, so I got in for nothing. We'd had a tree before, on a mountain, with a blessing from the dragons on it. As long as that stood, we didn't die of old age.",
        } },
        { kind = "say", text = "It was lost in the war. They burned it themselves, to stop the demons, and it worked. They got up the next day and they'd all started to get older. I've seen people cope worse with a leaking roof." },
        { kind = "say", text = "Most of them did cope. The one you'd be dealing with is an Archdruid Staghelm. Fandral. I'd call him a motivated client." },
        { kind = "say", text = "He'd had a master, Malfurion, who'd have been the one to ask. He's asleep. They can't wake him. I did say I'd have preferred to speak to him." },
        { kind = "emote", text = "writes something down on the palm of one hand." },
        { kind = "say", text = "Anyway, they planted a new one, out in the sea off Darkshore, and all sang at it, and up it went. It's a remarkable piece of work. It's got lakes. I needed a boat to do the second floor." },
        { kind = "say", text = "Then they dressed up and waited for the dragons to come and sign it off." },
        { kind = "note", text = "Look up at the sky, hopefully. Keep it up for longer than is comfortable." },
        { kind = "say", text = "They didn't come. I asked to see something in writing, and it was a no. The one who's in charge of time told them they'd got a nerve.", variants = {
          Dwarf = "They didn't come. I asked to see something in writing, and it was a no. You'd never get a dwarf to move in without the paper. You'd never get him up a tree, but you take my point.",
        } },
        { kind = "say", text = "That's the first thing in my report. There's no blessing. They'll grow old in it like anybody else. I'd want that understood before you fall in love with the view." },
        { kind = "say", text = "I went round and talked to the neighbours. I always do. There's a woman up there with the nicest garden I ever saw, and she told me four times how happy she was." },
        { kind = "say", text = "She'd used to swap honey with the furbolgs next door. Bears, more or less, very decent. Then one spring they came to the fence and they didn't know her. She's put up a higher fence." },
        { kind = "say", text = "There's something in the roots. It's small and it giggles. I heard it myself, and I came straight back up." },
        { kind = "emote", text = "rubs their arms, although the fire is warm." },
        { kind = "say", text = "And I'd left my boat at Darkshore, so I walked along the beach there. It's covered in turtles. They're as big as this camp. They've come up out of the sea to die." },
        { kind = "say", text = "They were all facing the same way. I got my compass out, because it's a habit. They'd got their backs to the tree." },
        { kind = "note", text = "Put that down gently. Do not explain it." },
        { kind = "say", text = "I took it to Staghelm. He was charming. He said the tree was in perfect health, and he said it so nicely that I'd thanked him and got down two flights before I noticed that I hadn't asked him anything." },
        { kind = "say", text = "You can't look underneath, that's the trouble. With a house I'd have a board up." },
        { kind = "emote", text = "blows on the palm of the hand, as if to dry the ink." },
        { kind = "say", text = "They wanted one word from me at the bottom, sound or unsound. What would you put?" },
        { kind = "note", text = "Take a vote. Write down the result on your palm, and look unhappy with it." },
        { kind = "say", text = "I've still got the form. I've put \"large\"." },
      },
    },
  },
})
