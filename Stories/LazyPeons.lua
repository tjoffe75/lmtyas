local _, ns = ...

-- Bundled lore retelling: the peons of the Valley of Trials (Durotar). Original wording; facts
-- from the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:lazy_peons",
  schema = 1,
  rev = 1,
  title = "The Dream of a Sleeping Peon",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "Under a tree in Durotar an orc is asleep, and he is having the best dream of his life. Somebody is coming with a stick.",
    zones = { "Durotar" },
    faction = "Horde",
    tone = "humorous",
    tags = { "peon", "orc", "sleep", "work", "short" },
    suits = { "Orc", "Horde" },
  },
  background = {
    { heading = "Names", text = "The peon, an invented figure of the tale.\nForeman Thazz'ril, who is in charge of the lumber.\nThe recruit, a young fighter with a blackjack." },
    { heading = "Places", text = "The Valley of Trials, where young orcs begin." },
    { heading = "Facts", text = "The peons cut wood in the valley. They are always taking naps.\nThazz'ril lends out his blackjack, and has recruits wake them with it.\nThey go straight back to work. Later they lie down again." },
    { heading = "If asked...", text = "Does it hurt? \"It is a very old custom. They have thick heads and good hearts.\"\nWhat does zug zug mean? \"Yes. Or no. Or that he was not listening.\"\nWho builds everything, then? \"They do. That is the odd thing about it.\"" },
    { heading = "Sources", text = "Lazy Peons - https://warcraft.wiki.gg/wiki/Lazy_Peons\nLazy Peon - https://warcraft.wiki.gg/wiki/Lazy_Peon\nForeman Thazz'ril - https://warcraft.wiki.gg/wiki/Foreman_Thazz'ril\nValley of Trials - https://warcraft.wiki.gg/wiki/Valley_of_Trials\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Speak softly and lovingly, like a lullaby, until the stick comes down." },
        { kind = "emote", text = "lies down with both hands under their head, and smiles at the sky." },
        { kind = "say", text = "Hush. Not so loud. There is somebody asleep in this tale." },
        { kind = "say", text = "He is lying under a tree in the Valley of Trials, with his axe for a pillow. And he dreams that he is Warchief.", variants = {
          Orc = "He is lying under a tree in the Valley of Trials. We have all walked past him. He has his axe for a pillow, and he dreams that he is Warchief.",
        } },
        { kind = "say", text = "He has the big chair. He has the wolf. A captain comes in and says: Warchief, there are ten thousand humans at the gate! What shall we do?" },
        { kind = "say", text = "And he thinks about it, on his throne. And he says: have a sit down first." },
        { kind = "anim", token = "SLEEP" },
        { kind = "say", text = "And so the whole Horde has a sit down. It works. The humans see how nice it looks, and they sit down, too. The war is over by lunch. And there is lunch." },
        { kind = "say", text = "They cheer for him. They carry in a pig. They ask: great one, what is your secret? And he gets up, slowly, and lifts his hand, and there is a hush over all the world." },
        { kind = "note", text = "Raise one hand like a great leader. Hold it until it is quite still around the fire." },
        { kind = "say", text = "And he opens his mouth to tell them." },
        { kind = "emote", text = "claps both hands together, once, as loudly as possible." },
        { kind = "say", text = "Ow, he says. What you want?" },
        { kind = "note", text = "Now everything is ordinary. A flat, cheerful voice." },
        { kind = "say", text = "And there stands some child with a stick, very red in the face. The foreman says that you should work, it says. And it is sorry, and it runs off, to hit the next one." },
        { kind = "say", text = "He sits there. He feels the bump. It was right on the tip of his tongue. It was the wisest thing that any orc has ever thought of, and there is only a bit of it left. Something about a pig." },
        { kind = "say", text = "Zug zug, he says. And he gets up, and he picks up his axe, and he builds Orgrimmar." },
        { kind = "say", text = "They did, you know. Every wall and gate of it. The heroes were out being heroes. So go gently, if you find one asleep. He may be close to the end this time." },
      },
    },
  },
})
