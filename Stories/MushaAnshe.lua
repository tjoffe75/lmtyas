local _, ns = ...

-- Bundled lore retelling: Mu'sha and An'she, the twin eyes of the Earth Mother (Mulgore).
-- Original wording; facts from the cited warcraft.wiki.gg pages. Draft for owner review (04-08).
ns.Story.Register({
  id = "b:musha_anshe",
  schema = 1,
  rev = 1,
  title = "The Two Eyes of the Earth Mother",
  start = "main",
  meta = {
    author = "tjoffe75",
    lang = "en",
    summary = "A tauren myth of the sun and the moon, twin children of the Earth Mother, and the light that kept a brother alive.",
    zones = { "Mulgore" },
    faction = "Horde",
    tone = "mythic",
    tags = { "tauren", "myth", "sun", "moon" },
    suits = { "Tauren", "Horde" },
  },
  background = {
    { heading = "Names", text = "The Earth Mother, who shaped the world.\nAn'she, the sun, her right eye.\nMu'sha, the moon, his twin sister.\nElune, a name the night elves use for a moon spirit.\nThe Old Ones, whose corruption she fled." },
    { heading = "Places", text = "Mulgore, the tauren homeland of green plains.\nThunder Bluff, where the elders tell the old stories.\nThe sky, where the twins now keep their watch." },
    { heading = "Facts", text = "In tauren myth the Earth Mother made the world a sanctuary for her children.\nAn'she is the sun and Mu'sha the moon.\nThe twins befriended the elements and sparred.\nCorruption spread, and An'she was gravely wounded.\nMu'sha's light kept him alive.\nThe Earth Mother gave herself to hold the shadows back.\nThe twins then took their places in the sky." },
    { heading = "If asked...", text = "Is Mu'sha the same as Elune? \"The night elves might say so. I only guess.\"\nIs it true? \"It is a myth, and myths are true in their own way.\"\nWho told you? \"The elders, at Thunder Bluff, near the fire.\"\nWhy two eyes? \"So the world is never watched by only one.\"" },
    { heading = "Sources", text = "An'she - https://warcraft.wiki.gg/wiki/An'she\nElune - https://warcraft.wiki.gg/wiki/Elune\nEarth Mother - https://warcraft.wiki.gg/wiki/Earth_Mother\nMulgore - https://warcraft.wiki.gg/wiki/Mulgore\nRetold in original words for lmtyas by tjoffe75." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Tell it like a myth: unhurried, warm, with room to breathe between the lines." },
        { kind = "emote", text = "looks up at the sky and then back to the fire." },
        { kind = "say", text = "Look up, friends. The sun is gone and the moon is rising. They have a story, those two." },
        { kind = "say", text = "I learned it in the grass of Mulgore, from tauren elders who had it from their elders.", variants = {
          Tauren = "The elders at Thunder Bluff told it to me as they tell it to their own children, and I was honoured.",
          Alliance = "A druid from Darnassus once sat beside me for this tale, and said nothing, but her eyes were shining.",
        } },
        { kind = "say", text = "In the beginning, the tauren say, there was the Earth Mother, and she shaped the world." },
        { kind = "say", text = "She made it a sanctuary, a safe cradle for her children, out of reach of the rot the Old Ones carried." },
        { kind = "anim", token = "POINT" },
        { kind = "say", text = "She had two children, twins. The brother is An'she, the sun, and he is her right eye." },
        { kind = "say", text = "The sister is Mu'sha, the moon, and with her light the tauren say the Earth Mother watches over the night.", variants = {
          NightElf = "My kin say the moon has her own name, Elune, and I will not claim to know if the two are the same. It is only a guess.",
        } },
        { kind = "emote", text = "smiles, remembering." },
        { kind = "say", text = "As they grew, they grew close to the world. An'she loved fire and mountain, Mu'sha water and wind." },
        { kind = "say", text = "They made weapons, as children will, and they sparred. The elders say the thunder was their laughter." },
        { kind = "say", text = "Then a shadow came among the people. The tauren say it was corruption, and it spread." },
        { kind = "anim", token = "KNEEL" },
        { kind = "say", text = "The twins went together to find where it began. They were brave, and young, and they did not turn back." },
        { kind = "say", text = "There An'she was badly wounded. The elders do not say it lightly, and neither shall I." },
        { kind = "say", text = "It was Mu'sha who held him. Her light kept him alive when nothing else could." },
        { kind = "emote", text = "lowers their voice." },
        { kind = "say", text = "And the Earth Mother, seeing her two in danger, gave herself up to hold that shadow at bay." },
        { kind = "say", text = "That is what the tauren mean by sacrifice, my friends. Not a loss, but a mother standing in a doorway." },
        { kind = "say", text = "The twins grew still, and then they rose. They took their places in the sky, sun by day, moon by night.", variants = {
          Horde = "Every Horde child I know has looked up at that sky and wondered which eye is looking back.",
        } },
        { kind = "say", text = "So when you feel the sun on your face, that is An'she, warm and alive, because his sister would not let go." },
        { kind = "say", text = "And when the moon rises over the grass, that is Mu'sha, still keeping watch over him and us." },
        { kind = "anim", token = "BOW" },
        { kind = "say", text = "That is the tale as the elders gave it to me. May the Earth Mother's eyes find you kindly. Good night." },
      },
    },
  },
})
