local _, ns = ...

-- Bundled lore retelling: Dorn Plainstalker's Test of Faith (Thousand Needles). Original wording;
-- facts from the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:test_of_faith",
  schema = 1,
  rev = 2,
  title = "A Good Reason Not to Jump",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "An old tauren points at a plank over the abyss and says: jump. A young one has a few questions first.",
    zones = { "Thousand Needles" },
    faction = "Horde",
    tone = "humorous",
    tags = { "tauren", "faith", "cliff", "trial", "short" },
    suits = { "Tauren", "Horde" },
  },
  background = {
    { heading = "Names", text = "Dorn Plainstalker, a hermit who tests people.\nThe young one who tells it, invented for the tale. So are all the questions." },
    { heading = "Places", text = "The Weathered Nook, a cave high over Thousand Needles." },
    { heading = "Facts", text = "Dorn asks those who find him to leap from a plank over the canyon.\nHe promises nothing.\nThose who leap do not die. They stand before him again.\nIt is the first of several tests." },
    { heading = "If asked...", text = "What catches you? \"I asked that! I asked it four ways!\"\nDid you jump? \"I stopped talking. It turned out to be the same thing.\"\nMay I try it at home? \"He said no. He says that to most things.\"" },
    { heading = "Sources", text = "Dorn Plainstalker - https://warcraft.wiki.gg/wiki/Dorn_Plainstalker\nTest of Endurance - https://warcraft.wiki.gg/wiki/Test_of_Endurance\nThe Weathered Nook - https://warcraft.wiki.gg/wiki/The_Weathered_Nook\nThousand Needles - https://warcraft.wiki.gg/wiki/Thousand_Needles\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You were the young one, and you still cannot stop talking. Rattle on, all in one breath if you can. The old one never uses more than a few words." },
        { kind = "emote", text = "leans forward carefully, looks down over an edge that is not there, and leans back again." },
        { kind = "say", text = "I've got a few questions. That's what I said to him. I've always got a few questions, I had them at school. I'd come all the way up the Thousand Needles to be tested, I'd killed a thing with four heads, I was ready for anything!" },
        { kind = "say", text = "It's a cave, right at the top, there's an old tauren in it, he's called Dorn, he doesn't say much. There's a plank outside. It goes out over the edge and then it stops. He pointed at it." },
        { kind = "say", text = "\"Jump,\" he said." },
        { kind = "anim", token = "COWER" },
        { kind = "say", text = "I went and had a look. I'm interested in planks. I saw an eagle. I saw the top of it." },
        { kind = "say", text = "I came back and said was there a rope? \"No.\" I said, is there water down there? \"No.\" Is there hay, at all? \"No.\" I said, has anyone ever done it? He said, \"Yes.\" I said, how were they, after?" },
        { kind = "say", text = "He thought about that one. \"Lighter,\" he said.", variants = {
          Tauren = "He thought about that one. \"Lighter,\" he said. I said with respect, look at us, we're not a people who go in for the air, I'm four hundred pounds before breakfast. \"Yes,\" he said.",
        } },
        { kind = "say", text = "I said I had complete faith in the Earth Mother. I wanted that understood. \"Good,\" he said. \"She's down there.\"" },
        { kind = "note", text = "Get cleverer and cleverer. It does not help." },
        { kind = "say", text = "I said, wouldn't it show even more faith to take the stairs? I said I'd a cousin who was far more religious than me and I could have him here by Thursday. I said my knee. I said it looked like rain, I said a wet plank's a danger to everyone." },
        { kind = "say", text = "He made tea. He made one cup." },
        { kind = "say", text = "I told him about my childhood. I was up to when I was nine. The sun went down. It got quiet, and it took me a while to work out why that was, and it was that I'd stopped. I was on the plank. I couldn't tell you how." },
        { kind = "emote", text = "shuffles forward by one tiny step, with both arms spread." },
        { kind = "say", text = "I said, \"What have I got to believe in?\" It came out very small." },
        { kind = "say", text = "\"It doesn't matter much,\" he said. \"Go on.\"" },
        { kind = "emote", text = "shuts both eyes tight, and leans, and leans." },
        { kind = "note", text = "Stay leaning. Hold it longer than is comfortable. Then open one eye." },
        { kind = "say", text = "I was in the cave. I'd got both my hooves on the floor. There was steam coming off the tea, it was the same tea." },
        { kind = "say", text = "I said, \"I flew!\" \"No,\" he said. I said, \"I fell?\" \"No.\" I said, \"What did I do, then?\" He gave me the cup." },
        { kind = "say", text = "\"You were quiet,\" he said." },
        { kind = "note", text = "Sit in complete silence for a moment. Look proud of it. Then burst." },
        { kind = "say", text = "I've got a few questions about that." },
      },
    },
  },
})
