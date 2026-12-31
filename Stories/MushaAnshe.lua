local _, ns = ...

-- Bundled lore retelling: Mu'sha and An'she, the twin eyes of the Earth Mother (Mulgore).
-- Original wording; facts from the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:musha_anshe",
  schema = 1,
  rev = 3,
  title = "The Two Eyes of the Earth Mother",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "A tauren myth of the sun and the moon, twin children of the Earth Mother, and the light that kept a brother alive.",
    zones = { "Mulgore" },
    faction = "Horde",
    tone = "mythic",
    tags = { "tauren", "myth", "sun", "moon" },
    suits = { "Tauren", "Horde" },
  },
  background = {
    { heading = "Names", text = "The Earth Mother, who shaped the world.\nAn'she, the sun, her right eye.\nMu'sha, the moon, his twin sister.\nElune, a name the night elves use for a moon spirit.\nThe Old Ones, whose corruption she fled.\nThe parent and the child of the telling, invented. So is the part about lying on the Earth Mother." },
    { heading = "Places", text = "Mulgore, the tauren homeland of green plains.\nThunder Bluff, where the elders tell the old stories.\nThe sky, where the twins now keep their watch." },
    { heading = "Facts", text = "In tauren myth the Earth Mother made the world a sanctuary for her children.\nAn'she is the sun and Mu'sha the moon.\nThe twins befriended the elements and sparred.\nCorruption spread, and An'she was gravely wounded.\nMu'sha's light kept him alive.\nThe Earth Mother gave herself to hold the shadows back.\nThe twins then took their places in the sky." },
    { heading = "If asked...", text = "Is Mu'sha the same as Elune? \"The night elves think so. I say what my mother said.\"\nIs it true? \"It gets them to sleep.\"\nWho told you? \"I was the one who wouldn't lie down, that time.\"\nWhy two eyes? \"So she can shut one.\"" },
    { heading = "Sources", text = "An'she - https://warcraft.wiki.gg/wiki/An'she\nElune - https://warcraft.wiki.gg/wiki/Elune\nEarth Mother - https://warcraft.wiki.gg/wiki/Earth_Mother\nMulgore - https://warcraft.wiki.gg/wiki/Mulgore\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You are putting a child to bed. The child keeps asking things. Leave a gap where the child speaks, and then answer." },
        { kind = "emote", text = "tucks a blanket in around somebody small, right up to the chin." },
        { kind = "say", text = "One story. One! Then it's eyes shut, and I mean it this time.", variants = {
          Tauren = "One story, and it's the one my mother told me, out on the plains, when I wouldn't sleep either. Then it's eyes shut, and I mean it.",
        } },
        { kind = "say", text = "See her up there? That's Mu'sha. She's the moon. She's got a brother called An'she, and he's the sun, and they're twins.", variants = {
          NightElf = "See her up there? The tauren call her Mu'sha. Yes, I know we say Elune. It might be the same lady, I couldn't tell you. She's got a brother in this one. He's called An'she, he's the sun, and they're twins.",
        } },
        { kind = "say", text = "No, you can't ever see them both at once. Well, yes, in the morning sometimes. Don't be clever." },
        { kind = "say", text = "Their mother's the Earth Mother. She made everything. She made the grass, and she made you. Yes, and kodos." },
        { kind = "say", text = "She wanted it to be a nice place, where the bad old things couldn't get in. The sun and the moon are her eyes, so she can keep a lookout. He's the right one." },
        { kind = "say", text = "I don't know how they can be her eyes and her children. It's a very old story. Do you want it or not?" },
        { kind = "emote", text = "listens, and sighs." },
        { kind = "say", text = "They played with everything. He liked fire and climbing on mountains, she liked water and wind. They made themselves spears and went at each other all day long, and when it thunders, that's them laughing about it." },
        { kind = "note", text = "Slower now, and quieter. The child has stopped wriggling." },
        { kind = "say", text = "Then something bad got in. It got into people, and it made them ill, and it made them unkind. The twins went off to find out where it was coming from." },
        { kind = "say", text = "An'she got hurt. It was a bad one. He fell down, and he went nearly all the way out, like that coal there." },
        { kind = "emote", text = "points at a coal that has almost gone dark." },
        { kind = "say", text = "Mu'sha stayed with him. She hasn't got as much light as he has, you can see that from here, but she gave him what she had and she kept on doing it." },
        { kind = "say", text = "He's fine. You saw him today." },
        { kind = "say", text = "Their mother, yes. I was coming to her. She saw them down there with the bad thing coming, and she got in between. She lay down on top of it, so it couldn't get any further." },
        { kind = "emote", text = "is quiet a little too long." },
        { kind = "say", text = "She's still there, sweetheart. You're lying on her." },
        { kind = "say", text = "The twins had to grow up a bit quickly after that. They went up into the sky, and they take turns, so there's always one of them awake. He does days." },
        { kind = "say", text = "I shouldn't think she minds. She can see him coming, every morning." },
        { kind = "say", text = "No. No more. That's the end of it." },
        { kind = "emote", text = "holds up a hand to keep everyone quiet, and watches." },
        { kind = "note", text = "Whisper the last line." },
        { kind = "say", text = "There. Gone. Don't anybody move that log." },
      },
    },
  },
})
