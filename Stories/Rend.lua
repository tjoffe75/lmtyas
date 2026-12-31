local _, ns = ...

-- Bundled lore retelling: Blackrock Spire (Burning Steppes). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:rend",
  schema = 1,
  rev = 3,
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
    { heading = "Names", text = "Rend Blackhand, who calls himself Warchief.\nBlackhand, his father, the first Warchief of the Horde.\nOrgrim Doomhammer, who killed Blackhand and took his place.\nThrall, the Warchief in Orgrimmar.\nThe chair mender who tells it and everything that is said over the chair, invented for the tale." },
    { heading = "Places", text = "Blackrock Spire, the upper part of Blackrock Mountain." },
    { heading = "Facts", text = "Rend and his brother Maim served Doomhammer, and never forgave him.\nWhen the Second War was lost they escaped to Blackrock Mountain, and Rend named himself Warchief.\nMessengers from Draenor asked him to join their war. He laughed, and meant to gather up those who were left.\nHis followers are called the Dark Horde. There are ogres and forest trolls among them.\nThe black dragon Nefarian holds the top of the mountain, and Rend serves him." },
    { heading = "If asked...", text = "Is his claim good? \"His father was Warchief. So was the one who killed his father. I just do the legs.\"\nWhat happened to his brother? \"I didn't ask. There was only the one chair.\"\nWould he have made a good Warchief? \"He'd have made a very steady one. He doesn't get up.\"" },
    { heading = "Sources", text = "Rend Blackhand - https://warcraft.wiki.gg/wiki/Rend_Blackhand\nBlackrock Spire - https://warcraft.wiki.gg/wiki/Blackrock_Spire\nDark Horde - https://warcraft.wiki.gg/wiki/Dark_Horde\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You mend chairs. You were sent for. Dry and friendly, and never unkind about him." },
        { kind = "emote", text = "walks all the way round a chair, presses on one arm, and sucks their teeth." },
        { kind = "say", text = "They wanted a chair mended. It was at the top of Blackrock Spire. They'd carry my tools. I should have wondered about that, but you don't get much call for upholstery in a mountain." },
        { kind = "say", text = "It's a big black iron thing with skulls. One leg was short. There was an orc sitting in it, and he said he was the Warchief of the Horde." },
        { kind = "say", text = "I said I'd just come from the Warchief of the Horde. I'd done him some benches, down in Orgrimmar. Thrall, big lad, very civil.", variants = {
          Orc = "I said, \"Chief, I had supper with the Warchief on Tuesday.\" I'd done some benches for Thrall, down in Orgrimmar. It went very quiet. There's a lot of us up there still, you know. They've all got cousins down the hill.",
        } },
        { kind = "say", text = "\"That is not possible,\" he said. \"I am sitting in the chair.\"" },
        { kind = "anim", token = "SIT" },
        { kind = "say", text = "That's Rend. Rend Blackhand. His father was the first Warchief there ever was, and that's quite true. He told me before I'd got my coat off. I had it again at breakfast." },
        { kind = "say", text = "He didn't get up. I had to do it with him in it. You hear a lot when you're lying under a chair." },
        { kind = "say", text = "Doomhammer had killed his father, he said, and took over. I said, what did you do? He'd let it pass. He was biding his time. It came out that Doomhammer had had a very large hammer." },
        { kind = "emote", text = "lies down on one side, and squints up at something with a screw between their teeth." },
        { kind = "say", text = "He'd bided all through the war. When it was lost he brought the ones who were left up here. He'd looked round the hall, he said, and sat down, and there hadn't been a single objection. I looked round the hall myself. There wouldn't be." },
        { kind = "say", text = "There'd been a messenger come, from the old world, there was a new war on and would he join in. He'd laughed at him. He was going to wait and see what was left." },
        { kind = "say", text = "\"There were a lot of your people in the camps, about then,\" I said. \"Behind fences.\" He'd been going to see to that. He was waiting for the right moment." },
        { kind = "say", text = "Thrall did it, of course. He'd just gone and done it. He hadn't even known there was a moment." },
        { kind = "note", text = "Lower your voice, and glance up at the ceiling." },
        { kind = "say", text = "I heard something heavy turn over, upstairs. I asked if they'd got the builders in. He went a bit stiff. It was the landlord, he said." },
        { kind = "say", text = "It's a dragon. It's a black one, and he's got the top floors. I've never known a Warchief who had a landlord. I didn't say so. I did look at the ogres on the stairs, and I thought that they'd got the look of people who were waiting to be paid." },
        { kind = "say", text = "Don't take it that he's soft. He could have pulled my arms off. He says he'll come down one of these days and have the whole Horde back, and I shouldn't like to be on the stairs when he does." },
        { kind = "say", text = "I'd got the leg level by then. I said to him, just for something to say, \"What'll you do with it? When you've got it?\"" },
        { kind = "note", text = "Leave a gap. He is really thinking about it." },
        { kind = "say", text = "He thought about that for so long that I'd packed up." },
        { kind = "say", text = "\"I would be Warchief,\" he said." },
        { kind = "emote", text = "gets up, dusts both knees, and gives the chair a last push to see if it rocks." },
        { kind = "say", text = "It doesn't wobble now. It was good work. I'd have liked him to stand up, just the once, so that I could do the seat." },
        { kind = "say", text = "If you do get to the top of those stairs, he'll start by telling you about his father. I'd let him get to the end." },
      },
    },
  },
})
