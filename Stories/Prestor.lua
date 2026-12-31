local _, ns = ...

-- Bundled lore retelling: Katrana Prestor and the missing king (Stormwind City). Original
-- wording; facts from the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:prestor",
  schema = 1,
  rev = 2,
  title = "The Lady at the King's Ear",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "The king has been lost for years, the council is polite, and the bad news never gets through. Who is that lovely lady by the throne?",
    zones = { "Stormwind City", "Burning Steppes" },
    faction = "Alliance",
    tone = "eerie",
    tags = { "stormwind", "onyxia", "court", "secret", "dragon" },
    suits = { "Human", "Alliance" },
  },
  background = {
    { heading = "Names", text = "Katrana Prestor, a noblewoman at court.\nVarian Wrynn, the king who vanished.\nAnduin, his son, a boy of ten on the throne.\nBolvar Fordragon, who rules in the boy's name.\nMarshal Windsor, a soldier who asked questions.\nThe coal girl, and her friend who tells it, invented for the tale. You may think that they are one and the same." },
    { heading = "Places", text = "Stormwind Keep, with its throne room.\nThe Burning Steppes, where Windsor's trail ends." },
    { heading = "Facts", text = "The king was on his way to Theramore when he was taken.\nLady Prestor advises both the boy and Bolvar. Help for the villages is always refused.\nShe is Onyxia, daughter of Deathwing. The court does not know it.\nShe turned the nobles against the stonemasons, and a queen died of it.\nWindsor found out, and was captured by the Dark Irons." },
    { heading = "If asked...", text = "Is it true? \"I wouldn't know. I wasn't there. She wasn't there.\"\nWhy does nobody notice? \"You go to say it, and then you wonder what you were going to say.\"\nWhat became of Windsor? \"He's in irons under Blackrock. My friend thinks of him when she can't sleep.\"" },
    { heading = "Sources", text = "Onyxia - https://warcraft.wiki.gg/wiki/Onyxia\nVarian Wrynn - https://warcraft.wiki.gg/wiki/Varian_Wrynn\nReginald Windsor - https://warcraft.wiki.gg/wiki/Reginald_Windsor\nBolvar Fordragon - https://warcraft.wiki.gg/wiki/Bolvar_Fordragon\nThe Missing Diplomat - https://warcraft.wiki.gg/wiki/The_Missing_Diplomat\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "It happened to \"a friend of yours\". It did not. Slip now and then, and correct yourself. Stop talking whenever somebody walks past." },
        { kind = "emote", text = "looks over both shoulders, then beckons everyone closer." },
        { kind = "say", text = "I had a friend who carried the coal up at Stormwind Keep. It was a friend. I've never worked there, my knees are like this from gardening." },
        { kind = "say", text = "You know the king went off on a ship and didn't get where he was going. That's years back. They still lay his place at table. My friend said you'd to dust the fork.", variants = {
          Human = "You know our king went off on a ship and didn't get where he was going. That's years back. They still lay his place at table. I'd to dust the... my friend did. She'd to dust the fork.",
        } },
        { kind = "say", text = "There's the boy on the throne, and he's ten, and his feet don't touch the floor. There's Lord Bolvar on the one side of him, and he's a good man, he used to say thank you for the coal. On the other side there's Lady Prestor." },
        { kind = "say", text = "She's lovely to look at. Black hair. Beautiful hands. She doesn't give orders. She'll just bend down a bit when somebody's talking, and say something in their ear." },
        { kind = "emote", text = "leans over to a neighbour, whispers nothing at all, and smiles." },
        { kind = "say", text = "People don't see you when you've got a coal bucket. I might've been a chair. She might." },
        { kind = "say", text = "A rider came in from Redridge one night, he was grey with dust. There's orcs in the hills, he said, the town can't hold. Lord Bolvar was up and reaching for his gloves." },
        { kind = "say", text = "She said, \"Are we quite sure? It'd be such a shame to frighten people.\" He stopped. He rubbed his forehead, like this. He put the gloves down, and he asked what we were having for supper." },
        { kind = "note", text = "Rub your own forehead as you say it, as if you had forgotten something." },
        { kind = "say", text = "It was the same with Westfall, and it was the same with Duskwood. There'd be a letter begging for soldiers. She'd read it all the way through, and say it was very sad, and hand it to the girl for the fire." },
        { kind = "emote", text = "drops something small into the fire, and watches it burn." },
        { kind = "say", text = "I can read, as it happens. She can. She read a few of those on the back stairs." },
        { kind = "say", text = "You'd think, well, she's hard. That's what my friend thought the first winter. They're all a bit hard, up there." },
        { kind = "say", text = "Only there was the fire. She'd have it lit in July. She'd sit right up on top of it, you couldn't have stood where she sat. One time a coal rolled out on the good rug, and my friend went for the tongs." },
        { kind = "say", text = "The lady picked it up. In her fingers. She popped it back on and she carried on with her letter." },
        { kind = "note", text = "Leave a pause. Do not explain it." },
        { kind = "say", text = "There wasn't a mirror in that room. There was a cat in the kitchen that'd fight a dog, and it wouldn't so much as cross her doorway. I'm only telling you what I noticed. What she noticed." },
        { kind = "say", text = "Then there was the evening they'd put the lamp behind her chair. I'd my head down in the grate. I looked up, and I saw the wall." },
        { kind = "emote", text = "raises both arms a little, and lets them hang there, bent, like something folded." },
        { kind = "say", text = "I dropped the bucket." },
        { kind = "say", text = "She'd never looked at me before, not in all that time. She turned her head round and she looked. \"Clumsy,\" she said. She was ever so nice about it." },
        { kind = "say", text = "My friend didn't stop for her wages. She didn't stop for her coat." },
        { kind = "say", text = "There was a soldier who worked it out as well. Marshal Windsor. He went out east to get proof, and I believe he got it, and now he's in irons under Blackrock Mountain. When they told her ladyship, she went into black for a week. It suits her.", variants = {
          Dwarf = "There was a soldier who worked it out as well. Marshal Windsor. He went out east to get proof, and the Dark Irons have him now, in a cell under Blackrock. When they told her ladyship, she went into black for a week. It suits her.",
        } },
        { kind = "say", text = "I've not said what she is. You can't say I've said." },
        { kind = "note", text = "Look at somebody you do not know well. Hold it a moment too long." },
        { kind = "say", text = "If you're from one of those villages, and you've written, and you've written, and you're wondering why there's nobody come. They were good letters. I thought you should know that somebody read them." },
        { kind = "emote", text = "sits up suddenly, and speaks loudly to no one in particular." },
        { kind = "say", text = "That's right! Marigolds! You want to put them in before the frost!" },
      },
    },
  },
})
