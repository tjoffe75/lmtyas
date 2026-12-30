local _, ns = ...

-- Bundled lore retelling: Blackrock Spire (Burning Steppes). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:rend",
  schema = 1,
  rev = 1,
  title = "The Other Warchief",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "There are two Warchiefs of the Horde. One has a city and a great many troubles. The other one has a chair.",
    zones = { "Burning Steppes", "Searing Gorge", "Blackrock Spire" },
    faction = "Horde",
    tone = "humorous",
    tags = { "orc", "rend", "warchief", "dark horde", "dungeon", "short" },
    suits = { "Orc", "Troll", "Horde" },
  },
  background = {
    { heading = "Names", text = "Rend Blackhand, who calls himself Warchief.\nBlackhand, his father, the first Warchief of the Horde.\nOrgrim Doomhammer, who killed Blackhand and took his place.\nThrall, the Warchief in Orgrimmar.\nThe uncle and what he sees and hears are invented for the tale." },
    { heading = "Places", text = "Blackrock Spire, the upper part of Blackrock Mountain." },
    { heading = "Facts", text = "Rend and his brother Maim served Doomhammer, and never forgave him.\nWhen the Second War was lost they escaped to Blackrock Mountain, and Rend named himself Warchief.\nMessengers from Draenor asked him to join their war. He laughed, and meant to gather up those who were left.\nHis followers are called the Dark Horde. There are ogres and forest trolls among them.\nThe black dragon Nefarian holds the top of the mountain, and Rend serves him." },
    { heading = "If asked...", text = "Is his claim good? \"His father was Warchief. So was the man who killed his father. And then Thrall. Pick one.\"\nWhat happened to his brother? \"He is not there any more. I would not ask Rend about it.\"\nWould he have made a good Warchief? \"He has had many years to show us.\"" },
    { heading = "Sources", text = "Rend Blackhand - https://warcraft.wiki.gg/wiki/Rend_Blackhand\nBlackrock Spire - https://warcraft.wiki.gg/wiki/Blackrock_Spire\nDark Horde - https://warcraft.wiki.gg/wiki/Dark_Horde\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Dry and friendly. You are not making fun of him. You are only telling what he did." },
        { kind = "say", text = "There are two Warchiefs of the Horde. My uncle has served under both of them, so I may say so." },
        { kind = "say", text = "One of them has a city, and a great many troubles. The other one has a chair. It stands near the top of Blackrock Spire, and the one who sits in it is called Rend." },
        { kind = "say", text = "Rend is the son of Blackhand, who was the first Warchief of all. That is quite true. He will tell you so himself. He tells everyone at breakfast." },
        { kind = "say", text = "Then Doomhammer killed Blackhand and took his place. And Rend said nothing about it, because Doomhammer had a very large hammer." },
        { kind = "say", text = "So he waited. He is good at that. He waited through a whole war. And when it was lost, he took the orcs who were left up into the mountain. He sat down in the chair, and said: now I am Warchief.", variants = {
          Orc = "So he waited. He is good at that. He waited through a whole war. And when it was lost, he took those of us who were left up into the mountain. He sat down in the chair, and said: now I am Warchief.",
        } },
        { kind = "say", text = "Nobody argued. My uncle looked around the hall. There were not so many left to argue." },
        { kind = "emote", text = "sits up very straight, with both hands on the arms of a chair that is not there." },
        { kind = "say", text = "Then came a messenger from Draenor. The war was on again, would he join it? And Rend laughed. He would wait, he said, and pick up what was left over." },
        { kind = "say", text = "Years went by. Down in the lowlands the orcs sat in camps, behind fences. Rend was going to do something about that. He was waiting for the right moment." },
        { kind = "say", text = "And then a young one named Thrall went and broke the fences. He had not even asked. And the people followed him over the sea, and built a city." },
        { kind = "say", text = "My uncle brought the news up himself. He said: there is another Warchief. And Rend said: that is not possible. I am sitting in the chair." },
        { kind = "say", text = "He is not alone up there. He has ogres, and trolls, and a landlord. The landlord is a black dragon. My uncle thought about that. A Warchief with a landlord. He packed the same night." },
        { kind = "note", text = "A little more serious here." },
        { kind = "say", text = "Do not mistake me. He is strong, and so are those who guard the stairs. And he means to come down one day and take the Horde." },
        { kind = "say", text = "My uncle asked him once what he would do with it, when he had it. Rend was quiet for a long time. And then he said: I would be Warchief." },
        { kind = "say", text = "So that is who you will meet, when you have climbed all those stairs. And when he tells you who his father was, let him finish. It is all he has." },
      },
    },
  },
})
