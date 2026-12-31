local _, ns = ...

-- Bundled lore retelling: Shadowfang Keep (Silverpine Forest). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:arugal",
  schema = 1,
  rev = 2,
  title = "The Worst Wizard in Dalaran",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "They laughed at Arugal in Dalaran. Then a king asked him for help, and he did the greatest thing of his life.",
    zones = { "Silverpine Forest", "Shadowfang Keep" },
    faction = "Neutral",
    tone = "tragic",
    tags = { "arugal", "worgen", "gilneas", "wizard", "dungeon", "short" },
    suits = { "Human", "Scourge", "Alliance" },
  },
  background = {
    { heading = "Names", text = "Arugal, a wizard of Dalaran and royal archmage of Gilneas.\nUr, a mage who had studied the worgen before him.\nBaron Silverlaine, the lord of the keep.\nThe worgen, wolves that walk like men.\nThe dishwasher who tells it and the man on the wall, both invented for the tale." },
    { heading = "Places", text = "Shadowfang Keep, on the bluff above Pyrewood. It was Silverlaine's keep before.\nThe Greymane Wall, on the border of Gilneas.\nDalaran, the city of wizards." },
    { heading = "Facts", text = "Dalar Dawnweaver, once a mage of Dalaran, calls Arugal a charlatan who hid weak magic behind enchanted things.\nKing Genn Greymane asked him to help hold the wall against the Scourge.\nArugal warned him about the worgen. The king chose to use them.\nThey beat the undead, and then they turned on the soldiers and spread the curse.\nThey killed Baron Silverlaine and his family. Arugal, mad with guilt, took them as his children." },
    { heading = "If asked...", text = "Was he really that bad? \"He was bad at it for years. Then he was good at it for one night.\"\nWhy do they obey him? \"I don't know that they do. They don't bite him, that's all I can tell you.\"\nIs the baron still there? \"It's his house. Where else would he go?\"" },
    { heading = "Sources", text = "Arugal - https://warcraft.wiki.gg/wiki/Arugal\nShadowfang Keep - https://warcraft.wiki.gg/wiki/Shadowfang_Keep\nBaron Silverlaine - https://warcraft.wiki.gg/wiki/Baron_Silverlaine\nDalar Dawnweaver - https://warcraft.wiki.gg/wiki/Dalar_Dawnweaver\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You washed pots for the wizards in Dalaran. You don't like wizards. You liked this one a little, and it still bothers you." },
        { kind = "say", text = "I washed dishes in Dalaran for six years, so don't tell me about wizards. They leave their plates floating." },
        { kind = "say", text = "Arugal always ate alone. The others did an impression of him at table, the voice and the walk, and it was a good one too. One of them said he wouldn't trust him with a chamber pot. I laughed. We all did." },
        { kind = "say", text = "Thing is, they had a point. He clanked when he walked, he was wearing that many rings, and it was the rings doing the magic. When he took them off to wash his hands he couldn't have lit a candle." },
        { kind = "say", text = "In the end he packed up and went home to Gilneas, and wouldn't you know it, they made him royal archmage. I don't suppose they'd ever met a proper one." },
        { kind = "say", text = "Then the dead came, and that was the end of Dalaran and all those clever people. I got out because I was down at the lake with the pans. I've still got one of them.", variants = {
          Scourge = "Then the dead came. I won't say who with, we've all got a past. That was the end of Dalaran and all those clever people. I was down at the lake with the pans at the time. I didn't get out, as it happens.",
        } },
        { kind = "say", text = "Next place they got to was the Greymane Wall. They didn't climb it. They just kept arriving, and the ones at the back walked up on top of the ones at the front." },
        { kind = "say", text = "King Greymane's up there watching this, and he looks round for his wizard." },
        { kind = "emote", text = "straightens up, and brushes crumbs off a robe they are not wearing." },
        { kind = "say", text = "Arugal had a dead man's notebooks. There were wolves in them that went about on two legs, and a way of fetching them here. He told the king they were savage and he didn't much like it. Credit where it's due." },
        { kind = "say", text = "Greymane had another look over the edge and told him to get on with it." },
        { kind = "say", text = "I've talked to a man who was on that wall. The wolves went right over his head, he said, and by morning there wasn't a dead man standing as far as he could see, and the whole garrison was shouting Arugal's name." },
        { kind = "say", text = "Shouting his name! I do hope he had a good long listen." },
        { kind = "note", text = "Have a drink, or poke the fire. Make them wait a little for the next line." },
        { kind = "say", text = "They hadn't stopped, you see. They'd only run out of dead ones." },
        { kind = "say", text = "My man lost two fingers and most of his friends. Some of the ones who got bitten were up again soon enough, with fur on. Then the pack went off into Silverpine and found a house with its lamps lit." },
        { kind = "say", text = "That was Baron Silverlaine's. He had his family there. I don't know any more about it than that, and I haven't asked." },
        { kind = "say", text = "By the time Arugal caught up with them it was over, and he went mad, if you want the short version. He moved in. He calls them his children." },
        { kind = "say", text = "What I can't get past is that they've never touched him. They'd eat you or me. He goes round that keep at night in all his rings, telling them how good they are, and they let him." },
        { kind = "say", text = "You're going up there, aren't you? Well, it wants doing. Only, if he asks who sent you, don't say it was anyone from the kitchen." },
      },
    },
  },
})
