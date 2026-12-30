local _, ns = ...

-- Bundled lore retelling: Shadowfang Keep (Silverpine Forest). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:arugal",
  schema = 1,
  rev = 1,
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
    { heading = "Names", text = "Arugal, a wizard of Dalaran and royal archmage of Gilneas.\nUr, a mage who had studied the worgen before him.\nBaron Silverlaine, the lord of the keep.\nThe worgen, wolves that walk like men." },
    { heading = "Places", text = "Shadowfang Keep, on the bluff above Pyrewood. It was Silverlaine's keep before.\nThe Greymane Wall, on the border of Gilneas.\nDalaran, the city of wizards." },
    { heading = "Facts", text = "Dalar Dawnweaver, once a mage of Dalaran, calls Arugal a charlatan who hid weak magic behind enchanted things.\nKing Genn Greymane asked him to help hold the wall against the Scourge.\nArugal warned him about the worgen. The king chose to use them.\nThey beat the undead, and then they turned on the soldiers and spread the curse.\nThey killed Baron Silverlaine and his family. Arugal, mad with guilt, took them as his children." },
    { heading = "If asked...", text = "Was he really that bad? \"Those who say so were beaten by the dead. He was not. Make of it what you like.\"\nWhy do they obey him? \"I do not know that they do. Perhaps nobody has asked them to stop.\"\nIs the baron still there? \"It is his house. Where else would he go?\"" },
    { heading = "Sources", text = "Arugal - https://warcraft.wiki.gg/wiki/Arugal\nShadowfang Keep - https://warcraft.wiki.gg/wiki/Shadowfang_Keep\nBaron Silverlaine - https://warcraft.wiki.gg/wiki/Baron_Silverlaine\nDalar Dawnweaver - https://warcraft.wiki.gg/wiki/Dalar_Dawnweaver\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Tell it kindly. He is a small man who got one great wish." },
        { kind = "say", text = "They used to laugh at Arugal in Dalaran. I want you to remember that when you look up at that keep." },
        { kind = "say", text = "He was a wizard of the middling sort. He wore rings and trinkets that did half the work for him. One of the others said he would not trust him with a chamber pot." },
        { kind = "say", text = "A man does not forget a thing like that. He went home to Gilneas, where nobody knew any better. There he was the royal archmage, and people stood up when he came in." },
        { kind = "say", text = "Then the dead came down through Lordaeron. Dalaran fell, and all the clever wizards with it. And the dead walked up to the wall of Gilneas, and began to pile up against it.", variants = {
          Scourge = "Then the dead came down through Lordaeron. We need not go into who. Dalaran fell, and all the clever wizards with it. And they walked up to the wall of Gilneas, and began to pile up against it.",
        } },
        { kind = "say", text = "And the king turned to Arugal and said: can you do something?" },
        { kind = "emote", text = "straightens up slowly, like someone who has never been asked before." },
        { kind = "say", text = "He could. He had read the notes of a dead mage, about wolves that walk like men, in some other place. He could call them here. He was less sure about sending them back." },
        { kind = "say", text = "And he said so. I give him that. He told the king they were savage. And the king looked at the wall, and said: call them." },
        { kind = "say", text = "It was the greatest spell of his life. They came, and they went through the dead like a scythe through wet grass. For one night, nobody in the world was laughing at Arugal." },
        { kind = "note", text = "Stop here. Let them enjoy it for a moment." },
        { kind = "say", text = "In the morning they had run out of dead. They had not run out of hunger." },
        { kind = "say", text = "They turned on the soldiers who had cheered for them. Those they bit got up again as wolves. And then they ran off into these woods, and saw a light on a hill." },
        { kind = "say", text = "That was Baron Silverlaine's house. He was at home, with his family. He had done nothing at all." },
        { kind = "say", text = "Arugal came in after them, when it was quiet. What do you say in such a room? And who do you say it to?" },
        { kind = "say", text = "There was nobody left but the wolves. They looked at him, and they did not bite. So he sat down on the floor among them, and he said: my children." },
        { kind = "say", text = "He lives up there still. He tells them that they are good, and that he meant well. So go in, if you must. But whatever he does, do not laugh at him." },
      },
    },
  },
})
