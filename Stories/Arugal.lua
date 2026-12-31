local _, ns = ...

-- Bundled lore retelling: Shadowfang Keep (Silverpine Forest). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:arugal",
  schema = 1,
  rev = 3,
  title = "The Worst Wizard in Dalaran",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "Everybody in Dalaran could do an impression of Arugal, and he could hear them laughing. Then a king asked him for help.",
    zones = { "Silverpine Forest", "Shadowfang Keep" },
    faction = "Neutral",
    tone = "tragic",
    tags = { "arugal", "worgen", "gilneas", "wizard", "dungeon", "short" },
    suits = { "Human", "Scourge", "Alliance" },
  },
  background = {
    { heading = "Names", text = "Arugal, a wizard of Dalaran and royal archmage of Gilneas.\nKing Genn Greymane, who asked him for help.\nUr, a mage who had studied the worgen before him.\nBaron Silverlaine, the lord of the keep.\nThe worgen, wolves that walk like men.\nInvented for the tale: the pot washer who tells it, the impression, the shouting on the wall and the wolves at the table." },
    { heading = "Places", text = "Shadowfang Keep, on the bluff above Pyrewood. It was Silverlaine's keep before.\nThe Greymane Wall, on the border of Gilneas.\nDalaran, the city of wizards." },
    { heading = "Facts", text = "Dalar Dawnweaver, once a mage of Dalaran, calls Arugal a charlatan who hid weak magic behind enchanted things.\nKing Genn Greymane asked him to help hold the wall against the Scourge.\nArugal warned him about the worgen. The king chose to use them.\nThey beat the undead, and then they turned on the soldiers and spread the curse.\nThey killed Baron Silverlaine and his family. Arugal, mad with guilt, took them as his children." },
    { heading = "If asked...", text = "Was he really that bad? \"He was bad at it for years. Then he was good at it for one night.\"\nWhy don't they bite him? \"I think they like him. Nobody else did.\"\nIs the baron still there? \"It's his house. Where else would he go?\"\nDo you still do the impression? \"I did it tonight. That's the last time. I always say that.\"" },
    { heading = "Sources", text = "Arugal - https://warcraft.wiki.gg/wiki/Arugal\nShadowfang Keep - https://warcraft.wiki.gg/wiki/Shadowfang_Keep\nBaron Silverlaine - https://warcraft.wiki.gg/wiki/Baron_Silverlaine\nDalar Dawnweaver - https://warcraft.wiki.gg/wiki/Dalar_Dawnweaver\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "The listeners are your friends in the kitchen. First they laugh at him, and later they cheer for him. Do the impression as well and as cruelly as you can." },
        { kind = "emote", text = "pushes a ring on to every finger, sticks out their stomach, and jingles." },
        { kind = "say", text = "\"STAND BACK! It is I, ARUGAL! And I shall now light... this CANDLE!\"" },
        { kind = "emote", text = "waves both hands at a candle, goes red in the face, and finally blows on it." },
        { kind = "note", text = "Let them laugh. Do it again if they like it." },
        { kind = "say", text = "That's how we did him, down in the kitchen in Dalaran. I washed up for the wizards. He'd hardly any magic of his own, it was all in the rings, and you could hear him coming down the corridor. Clank, clank, clank.", variants = {
          Scourge = "That's how we did him, down in the kitchen in Dalaran, when I still had the lungs for it. I washed up for the wizards. He'd hardly any magic of his own, it was all in the rings, and you could hear him coming down the corridor. Clank, clank.",
        } },
        { kind = "say", text = "He always ate by himself. We used to wonder if he could hear us laughing." },
        { kind = "say", text = "He could." },
        { kind = "say", text = "He went home to Gilneas, and the king made him his wizard. And then the dead came. There's a great wall there, and they came up to it in their thousands, and they started climbing up on top of each other." },
        { kind = "say", text = "\"Wizard!\" said the king. \"Do something!\" And the whole army turned round and looked at Arugal. I think you know how they looked at him." },
        { kind = "say", text = "He'd got a dead man's book with him. There were wolves in it, big as horses, that walk on two legs. \"I can fetch them here, sire,\" he said. \"I don't think I can send them back.\" The king had another look over the wall. \"Fetch them,\" he said." },
        { kind = "emote", text = "lifts both hands. This time they do not shake, and nothing jingles." },
        { kind = "say", text = "And they came! They went over that wall like a river! They tore the dead to bits! When the sun came up there was nothing moving out there at all, and every soldier on the wall was shouting his name! Shout it! ARUGAL!" },
        { kind = "note", text = "Get them all to shout. Lift your arms for more." },
        { kind = "say", text = "Louder! He's waited for this all his life! ARUGAL!" },
        { kind = "emote", text = "stands with both eyes shut, smiling, and listens to it." },
        { kind = "note", text = "Let the noise die away by itself. Then, very quietly:" },
        { kind = "say", text = "The wolves could hear it as well." },
        { kind = "say", text = "They'd run out of dead men, you see. There was only the one kind left. The kind that was shouting." },
        { kind = "say", text = "He ran in among them, screaming at them to stop. They went round him. They were very careful about it. They killed the man on his left, and they killed the man on his right, and they never so much as tore his sleeve." },
        { kind = "say", text = "Then they were gone, over the hills. He followed them all night, to a big house in Silverpine with the lamps still lit. A baron lived there with his family. There wasn't a sound. The wolves were sitting round the dining table." },
        { kind = "say", text = "They'd left him a chair." },
        { kind = "note", text = "Give that a moment." },
        { kind = "say", text = "He'd never had anyone to eat with before. He sat down." },
        { kind = "say", text = "That's Shadowfang Keep. He's up there tonight. He calls them his children, and he's quite mad, and somebody's got to go up there and put a stop to it." },
        { kind = "emote", text = "takes off the rings, one by one, and looks at them." },
        { kind = "say", text = "So go. But you'll hear him before you see him. Clank, clank, clank. And when you do, will you do something for me?" },
        { kind = "say", text = "Don't laugh." },
      },
    },
  },
})
