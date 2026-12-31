local _, ns = ...

-- Bundled lore retelling: Ragefire Chasm (Orgrimmar). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:ragefire",
  schema = 1,
  rev = 2,
  title = "The Polite Man by the Cave",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "Under Orgrimmar there is a cult, and beside the cave there is a tent. The man in the tent is so very worried.",
    zones = { "Orgrimmar", "Ragefire Chasm" },
    faction = "Horde",
    tone = "eerie",
    tags = { "orc", "warlock", "cult", "burning blade", "dungeon", "short" },
    suits = { "Orc", "Troll", "Horde" },
  },
  background = {
    { heading = "Names", text = "Neeru Fireblade, a warlock with a tent in the Cleft of Shadow.\nThe Searing Blade, the cult in the caves under the city.\nThe Burning Blade, the larger cult that Neeru leads in secret.\nThrall, the Warchief.\nThe cobbler who tells it, the shelf of boots and the red mud, invented for the tale." },
    { heading = "Places", text = "The Cleft of Shadow, the darkest part of Orgrimmar.\nRagefire Chasm, the hot caves below it." },
    { heading = "Facts", text = "The Searing Blade hide in Ragefire Chasm and plan to bring down the Horde.\nNeeru says that he uses his art only against demons.\nIn secret he leads the Burning Blade, and the Searing Blade serve the same masters.\nHe sends Thrall's loyal fighters into the caves, to be rid of them and to test the cult.\nThrall knows whom Neeru serves. Neeru does not know that he knows." },
    { heading = "If asked...", text = "Why does Thrall not seize him? \"He wants to see who else comes to that tent. I've got my own opinion about it.\"\nAre there only cultists down there? \"There's troggs. They don't leave boots.\"\nDid the cobbler get a reward? \"I was told I'd done well, and I was told to be quiet.\"" },
    { heading = "Sources", text = "Ragefire Chasm - https://warcraft.wiki.gg/wiki/Ragefire_Chasm\nNeeru Fireblade - https://warcraft.wiki.gg/wiki/Neeru_Fireblade\nSearing Blade - https://warcraft.wiki.gg/wiki/Searing_Blade\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You are the cobbler. You count things in boots. Low and even, like someone who has already been told to keep quiet." },
        { kind = "emote", text = "turns a boot over in both hands, and runs a thumb along the sole." },
        { kind = "say", text = "I had my bench in the Cleft of Shadow. That's the dark end of Orgrimmar. It's cheap. People bring you their boots on the way down to the caves, and they say they'll pick them up after." },
        { kind = "say", text = "There's a shelf for the ones who don't." },
        { kind = "say", text = "Across from me there was a tent, and there was a very polite gentleman in it. Neeru Fireblade. He was a warlock and he was ever so sorry about it. He only did it to demons, he told me. He told me that for most of an afternoon." },
        { kind = "say", text = "There's a cult down those caves. The Searing Blade. It's right under the city, they pray to demons down there and they'd like to see us all go up in smoke. You'd have thought that he'd lost a relative, the way he took it.", variants = {
          Horde = "There's a cult down those caves. The Searing Blade. They're under our own beds, praying to demons, and they'd like to see us all go up in smoke. You'd have thought that he'd lost a relative, the way he took it.",
        } },
        { kind = "say", text = "There'd be a young one come by, with a new axe. He'd step out. \"Brave one,\" he'd say, \"I hardly like to ask.\"" },
        { kind = "emote", text = "puts a hand on their heart, and looks deeply worried." },
        { kind = "say", text = "Down they went. Some of them came back up with a head in a bag, and he thanked them, and he meant it. I heeled a lot of those. Some didn't come back. \"Such a waste,\" he'd say. He'd look over at my shelf." },
        { kind = "say", text = "I had thirty pairs on it by midsummer. You get to know a boot. These were good lads. You could see they'd stood straight. They were the sort that'd do anything for the Warchief." },
        { kind = "say", text = "I started to think about that. It'd be one of the Warchief's best who went down, and he'd be dead, or else it'd be some fellow in the cult who hadn't been quick enough. It came out nicely for somebody whichever way it went." },
        { kind = "note", text = "Slow down. You are sorry you ever worked it out." },
        { kind = "say", text = "Then there was the mud. It's red down there. You don't get it anywhere else in the city. He'd have callers, late on, when I was packing up, and they'd bow right down to him. I looked at their feet." },
        { kind = "say", text = "They were his. That lot in the cave were his own people. He'd been sending our boys down to sort out which of his were any good." },
        { kind = "say", text = "I left my lamp burning. I ran up to the Warchief's hall in my apron with one of the boots in my hand, and I told it all to the guard at the door. I could hardly breathe. He heard me out. He nodded." },
        { kind = "say", text = "\"Yes,\" he said. \"We know.\"" },
        { kind = "emote", text = "opens their mouth, and closes it again." },
        { kind = "say", text = "Thrall's known for a long time. He's leaving him there to see who else comes to that tent. \"You'd rather have a snake on the step,\" the guard said, \"than have to look for it.\" I can see that. I'm not stupid." },
        { kind = "say", text = "I said, \"What about these?\" I held up the boot. He told me that I'd done well and I wasn't to mention it to anyone." },
        { kind = "note", text = "Look at the feet of the ones who are going in." },
        { kind = "say", text = "I'll see to those for you before you go down. No, I'll do it now, it's just the heel. The cult's real. They're a bad lot, and somebody has to." },
        { kind = "say", text = "He'll be stood outside when you come up. He'll want to know how it went. I'd look at his face when you tell him you're all alive. He's got lovely manners, and it takes him just a moment." },
        { kind = "emote", text = "hands back a boot that is not there, and wipes both hands on the apron." },
        { kind = "say", text = "You can pay me after." },
      },
    },
  },
})
