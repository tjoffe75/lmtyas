local _, ns = ...

-- Bundled lore retelling: Dorn Plainstalker's Test of Faith (Thousand Needles). Original wording;
-- facts from the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:test_of_faith",
  schema = 1,
  rev = 1,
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
    { heading = "Names", text = "Dorn Plainstalker, a hermit who tests people.\nThe young bull, an invented figure of the tale." },
    { heading = "Places", text = "The Weathered Nook, a cave high over Thousand Needles." },
    { heading = "Facts", text = "Dorn asks those who find him to leap from a plank over the canyon.\nHe promises nothing.\nThose who leap do not die. They stand before him again.\nIt is the first of several tests." },
    { heading = "If asked...", text = "What catches you? \"He asked that as well.\"\nDid you jump? \"I am a storyteller. I held his coat.\"\nMay I try it at home? \"No.\"" },
    { heading = "Sources", text = "Dorn Plainstalker - https://warcraft.wiki.gg/wiki/Dorn_Plainstalker\nTest of Endurance - https://warcraft.wiki.gg/wiki/Test_of_Endurance\nThe Weathered Nook - https://warcraft.wiki.gg/wiki/The_Weathered_Nook\nThousand Needles - https://warcraft.wiki.gg/wiki/Thousand_Needles\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Two voices. The old one never uses more than a few words. The young one never uses fewer than twenty." },
        { kind = "emote", text = "leans forward carefully, looks down over an edge that is not there, and leans back again." },
        { kind = "say", text = "In the Thousand Needles, right at the top, there is a cave. An old tauren sits in it. And outside the cave there is a plank. It goes out over nothing, and then it stops." },
        { kind = "say", text = "A young bull came all the way up to be tested. He was big. He was brave. He had killed a thing with four heads. I am ready, he said. And the old one pointed. Jump." },
        { kind = "say", text = "Ah, said the young one." },
        { kind = "anim", token = "COWER" },
        { kind = "say", text = "He went and had a look. It is very far, down there. He saw an eagle, from above. He came back. Is there a rope, he asked. No, said the old one." },
        { kind = "say", text = "Is there water at the bottom? No. Hay? No. Has anyone done it before? Yes. And how are they? The old one thought about it. Lighter, he said.", variants = {
          Tauren = "Is there water at the bottom? No. Hay? No. I only ask, he said, because we are not a people of the air. The old one looked at him. No, he said.",
        } },
        { kind = "say", text = "I believe in the Earth Mother, said the young one. With all my heart! Good, said the old one. She is down there." },
        { kind = "note", text = "Let the young one get cleverer and cleverer. It does not help." },
        { kind = "say", text = "He said that a sensible faith would surely use the stairs. He said that he had a cousin who was much more faithful. He said that it was going to rain." },
        { kind = "say", text = "The old one made tea. The sun went down. The young one had run out of reasons, and it was very quiet, and he was standing on the plank. He could not have told you how he got there." },
        { kind = "emote", text = "shuffles forward by one tiny step, with both arms spread." },
        { kind = "say", text = "What must I believe in, he called. He did not sound clever any more. And the old one said: it does not matter so much. But do it now." },
        { kind = "emote", text = "shuts both eyes tight, and leans, and leans." },
        { kind = "note", text = "Stay leaning. Hold it longer than is comfortable. Then open one eye." },
        { kind = "say", text = "And he was standing in the cave. On his own two hooves. The tea was still hot." },
        { kind = "say", text = "I flew, he whispered. No, said the old one. I fell. No. So what did I do? And the old one gave him a cup. You stopped talking, he said. That was the test." },
      },
    },
  },
})
