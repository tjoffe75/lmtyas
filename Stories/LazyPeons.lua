local _, ns = ...

-- Bundled lore retelling: the peons of the Valley of Trials (Durotar). Original wording; facts
-- from the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:lazy_peons",
  schema = 1,
  rev = 2,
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
    { heading = "Names", text = "Foreman Thazz'ril, who is in charge of the lumber.\nThe recruit, a young fighter with a blackjack.\nThe peon and his dream, and the child with the stick, invented for the tale." },
    { heading = "Places", text = "The Valley of Trials, where young orcs begin." },
    { heading = "Facts", text = "The peons cut wood in the valley. They are always taking naps.\nThazz'ril lends out his blackjack, and has recruits wake them with it.\nThey go straight back to work. Later they lie down again." },
    { heading = "If asked...", text = "Does it hurt? \"It hurt him. \"Ow,\" he said. I've still got the stick somewhere.\"\nWhat does zug zug mean? \"It means yes. It means he's heard you. It doesn't mean both.\"\nWho builds everything, then? \"They do. Go and have a look at the gate.\"" },
    { heading = "Sources", text = "Lazy Peons - https://warcraft.wiki.gg/wiki/Lazy_Peons\nLazy Peon - https://warcraft.wiki.gg/wiki/Lazy_Peon\nForeman Thazz'ril - https://warcraft.wiki.gg/wiki/Foreman_Thazz'ril\nValley of Trials - https://warcraft.wiki.gg/wiki/Valley_of_Trials\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You were the child with the stick. You are still sorry. Talk softly, because in this story somebody is asleep." },
        { kind = "emote", text = "lies down with both hands under their head, demonstrates a snore, and sits up again." },
        { kind = "say", text = "My first job was hitting people. I was very young. This was in Durotar, down in the Valley of Trials. A foreman gave me a stick and said, \"Wake up the peons.\"" },
        { kind = "say", text = "They cut the wood. They're meant to. You'll find one under every tree with his axe for a pillow, and you give him a tap on the head and he goes back to work. I did eleven before lunch.", variants = {
          Orc = "They cut the wood. They're meant to. We've all had that stick, haven't we? You find one under a tree with his axe for a pillow, and you give him a tap. My cousin had it the year before me, from the same foreman. Thazz'ril. He's still there.",
        } },
        { kind = "say", text = "The twelfth one talked in his sleep." },
        { kind = "anim", token = "SLEEP" },
        { kind = "say", text = "I'd got the stick up. He was smiling. He said, \"Bring them in.\" It was in a big voice, not a peon voice. He was the Warchief! He was in there on the throne, with the wolf and everything." },
        { kind = "say", text = "I ought to have hit him. I sat down." },
        { kind = "note", text = "Do him in a deep, slow, contented voice, with the eyes shut." },
        { kind = "say", text = "\"Ten thousand humans,\" he said. \"At the gate.\" He thought about that. He scratched himself. \"Everybody have a sit down first,\" he said." },
        { kind = "say", text = "It worked, too! You could tell from his face. The whole Horde was sitting down, and then the humans saw it and it looked so nice that they all sat down. The war was over. \"Is there pig?\" he said. There was pig." },
        { kind = "say", text = "They must have been cheering him. He'd put on a modest look. Then I suppose somebody asked him a question, because he went serious, and one hand came up off the grass. Like this." },
        { kind = "note", text = "Raise one hand like a great leader. Hold it until it is quite still around the fire." },
        { kind = "say", text = "I leaned right in. I've never wanted to hear anything so much. He opened his mouth to tell them." },
        { kind = "say", text = "The foreman was behind me. \"What are you waiting for?\" he said." },
        { kind = "emote", text = "claps both hands together, once, as loudly as possible." },
        { kind = "say", text = "\"Ow,\" he said. \"What you want?\"" },
        { kind = "say", text = "I told him he was supposed to work. I was so red that my ears hurt. He sat there and he felt the bump. He was looking about on the ground, as if he'd dropped something." },
        { kind = "say", text = "\"There was a thing,\" he said to me. \"It was good. It had a pig in it.\"" },
        { kind = "say", text = "I said I was sorry. \"Zug zug,\" he said. He picked up his axe, and he went off and built Orgrimmar." },
        { kind = "say", text = "They did, you know. It's all theirs, every gate and every plank. I've gone in under those walls with a sword on my back and people cheering. I look up, and I think, I hit you." },
        { kind = "emote", text = "lies down again, puts both hands under their head, and closes their eyes." },
        { kind = "say", text = "I've tried it since, under the same tree. I only ever get the wolf." },
      },
    },
  },
})
