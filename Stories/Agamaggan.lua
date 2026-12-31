local _, ns = ...

-- Bundled lore retelling: Razorfen Kraul (The Barrens). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:agamaggan",
  schema = 1,
  rev = 3,
  title = "Do Not Lean on the Thorns",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "The thorns in the south of the Barrens are somebody. He ran straight at the demons, so that small things might live.",
    zones = { "The Barrens", "Razorfen Kraul" },
    faction = "Horde",
    tone = "mythic",
    tags = { "quilboar", "agamaggan", "demigod", "tauren", "dungeon", "short" },
    suits = { "Tauren", "NightElf", "Horde" },
  },
  background = {
    { heading = "Names", text = "Agamaggan, the great boar, one of the old wild gods.\nThe quilboar, who call him their father.\nCharlga Razorflank, the crone who rules the Kraul.\nThe former butcher who tells it and the old tauren with the axe, invented for the tale. So are the old one who read the sign and the little one with the stick." },
    { heading = "Places", text = "Razorfen Kraul, a city of giant thorns in the south of the Barrens." },
    { heading = "Facts", text = "Agamaggan fought the Burning Legion ten thousand years ago, with the other wild gods, and killed thousands.\nHe fell, but it let others reach the Well of Eternity, and the world was saved.\nThorns are said to have grown where his blood fell. The largest thicket is the Razorfen, which the quilboar hold to be his body.\nCharlga tells her people that he can be brought back with blood.\nShe is thought to have dealings with agents of the Scourge." },
    { heading = "If asked...", text = "Is it true that the thorns bleed? \"I had it on my knife. I've sold the knife.\"\nCan he come back? \"Not the way she's going about it. I don't think he'd like what he saw.\"\nDo the quilboar hate us? \"One of them read my sign. What would you do?\"" },
    { heading = "Sources", text = "Agamaggan - https://warcraft.wiki.gg/wiki/Agamaggan\nRazorfen Kraul - https://warcraft.wiki.gg/wiki/Razorfen_Kraul\nCharlga Razorflank - https://warcraft.wiki.gg/wiki/Charlga_Razorflank\nQuilboar - https://warcraft.wiki.gg/wiki/Quilboar\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You used to be a pork butcher. You are not one now, and this is why. Plain and a little embarrassed." },
        { kind = "emote", text = "offers a plate of sausages round the circle, and does not take one." },
        { kind = "say", text = "Those are mutton. I should say so at the start, because people remember my shop. Best bacon in Ratchet. It said that over the door." },
        { kind = "say", text = "A quilboar came in one day. You don't see them in towns. She was old and she had a stick, and she stood and read the sign for a long time, and then she looked at the hooks. She never said a word. She went out again backwards." },
        { kind = "say", text = "It bothered me. I asked an old tauren I bought my wood from. He put his axe down and said, \"You know who the thorns are, don't you?\"" },
        { kind = "note", text = "Ask the listeners as well. Let a few of them guess before you go on." },
        { kind = "say", text = "Do you? Have a guess, go on. I said brambles." },
        { kind = "note", text = "From here on it is the old tauren's story. Slower." },
        { kind = "say", text = "You'll have seen them, in the south of the Barrens. Briars as thick as a mast. I'd always thought it was just bad land." },
        { kind = "say", text = "There were gods about in the old days, he said, wild ones, animals. When the demons came they all went to meet them, and one was a boar. Agamaggan. A boar the size of a hill. The others had a plan. He had it explained to him twice." },
        { kind = "emote", text = "lowers their head, and scrapes one foot along the ground." },
        { kind = "say", text = "He ran at them. That's what a boar does. I've stood in a pen with an angry one, and I can tell you that you don't discuss it." },
        { kind = "say", text = "He went through them by the thousand. They were hanging off his sides, and he shook himself, and the bristles flew out like spears. He'd run so far in that there was a lane behind him, and the rest of them used it. That lane is how the war was won." },
        { kind = "say", text = "He didn't come back up it. There were just too many. He went to his knees, and then over on his side, and the old man said that the ground jumped here, where we were standing." },
        { kind = "note", text = "Look at your own hand, and close it slowly." },
        { kind = "say", text = "Thorns grew up out of the blood. They closed over the top of him. And there were these little ones who'd been running along behind him the whole way, trying to keep up, and they crept in under there, in between the ribs." },
        { kind = "say", text = "Nothing could get at them. He was dead, and nothing could get at them. That's the quilboar. They've lived in there since." },
        { kind = "say", text = "The old man had fought them all his life. He had a scar from here to here. \"That,\" he said, \"was a good father.\"", variants = {
          Tauren = "He'd fought them all his life, the same as my own uncles did. He had a scar from here to here. \"That,\" he said, \"was a good father.\" I've never heard one of us say it before or after.",
        } },
        { kind = "say", text = "I went home and took the sign down." },
        { kind = "say", text = "There's a crone in charge in there now, Charlga Razorflank. She tells them he can be woken up again if he has enough blood. It's why they come out at night. She's had visitors, pale gentlemen with a smell on them. I don't believe they care for him at all." },
        { kind = "say", text = "You're going in, I expect. People do. I'm not telling you not to. They'll come at you with their heads down, and now you know who they get it from." },
        { kind = "emote", text = "takes the plate back, and counts what is left on it." },
        { kind = "say", text = "I nicked a thorn once with my knife, by accident, on the way past. It bled. I said sorry to it, and I felt a fool, and I looked up, and there was a very small one watching me from inside. It had a stick. It was guarding him." },
      },
    },
  },
})
