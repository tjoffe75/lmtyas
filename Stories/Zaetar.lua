local _, ns = ...

-- Bundled lore retelling: Zaetar and Theradras (Desolace). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:zaetar",
  schema = 1,
  rev = 3,
  title = "Why Nothing Grows in Desolace",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "A keeper of the forest was sent to stop the thief who had killed the land. He looked at her, and forgot what he had come for.",
    zones = { "Desolace", "Maraudon" },
    faction = "Neutral",
    tone = "mythic",
    tags = { "desolace", "centaur", "cenarius", "love", "earth" },
    suits = { "Tauren", "NightElf" },
  },
  background = {
    { heading = "Names", text = "Zaetar, first son of Cenarius.\nRemulos, his handsome brother.\nTheradras, a princess of the earth.\nThe five khans, first of the centaur.\nThe midwife who tells it, invented for the tale." },
    { heading = "Places", text = "Mashan'she, a green land once. We call it Desolace.\nMaraudon, the caves where Zaetar lies." },
    { heading = "Facts", text = "Tauren shamans heard whispers under the ground and thought that it was the Earth Mother.\nThey woke Theradras. She drank the life of the land to grow strong.\nZaetar came to imprison her, and loved her instead.\nTheir children were the centaur. He could not hide his horror, and they killed him.\nShe keeps his body and his spirit in her caves. Green things grow only there." },
    { heading = "If asked...", text = "Am I a good listener? \"You asked me that over the top of the last bit.\"\nAre the centaur sorry? \"Every day. It hasn't made them any nicer.\"\nDid she love him? \"She was pleased to see him. I've known marriages start with less.\"\nWhat does Cenarius say? \"No one's told him. She's afraid somebody will.\"" },
    { heading = "Sources", text = "Zaetar - https://warcraft.wiki.gg/wiki/Zaetar\nPrincess Theradras - https://warcraft.wiki.gg/wiki/Princess_Theradras\nMaraudon - https://warcraft.wiki.gg/wiki/Maraudon\nRemulos - https://warcraft.wiki.gg/wiki/Remulos\nDesolace - https://warcraft.wiki.gg/wiki/Desolace\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You have been a midwife for thirty years. Use plain words. There is not much that shocks you." },
        { kind = "emote", text = "washes their hands slowly in the air, up to the elbows." },
        { kind = "say", text = "Everybody looks at the baby. Don't. Look at the father. I've been a midwife for thirty years, and it's his face that'll tell you how it's going to go." },
        { kind = "say", text = "Hold on to that. This is about Desolace." },
        { kind = "say", text = "It wasn't always called Desolace. The tauren called it Mashan'she, and the grass there came up to your waist.", variants = {
          Tauren = "It wasn't always called Desolace. We called it Mashan'she, and the grass there came up to your waist.",
        } },
        { kind = "say", text = "Their shamans heard a voice in the ground, a woman's, very faint, and they took it for the Earth Mother. I'd have done the same. Somebody calls out from down there, you help first and ask after." },
        { kind = "say", text = "They sang to her until she woke up, and she was somebody else. Theradras. A princess of the stone. She'd been asleep since before there were people, and she was starving." },
        { kind = "say", text = "She ate the country. Rivers first, then the leaves. It took her one night." },
        { kind = "emote", text = "dries their hands on their knees." },
        { kind = "say", text = "The forest folk felt it go. Cenarius has sons. One's Remulos, and he's the handsome one. The other was Zaetar, and people used to tell Zaetar what a good listener he was." },
        { kind = "say", text = "Who's been told that? Hands up. You want to watch yourselves." },
        { kind = "note", text = "Let them put their hands up. Then point at each one." },
        { kind = "say", text = "Zaetar said he'd go and have a word with her. He took a chain down into her cave, to lock her up with." },
        { kind = "say", text = "She'd got all of it inside her. The whole spring. He'd gone down there expecting a monster, and she was lit up like a hayfield." },
        { kind = "say", text = "She was pleased to see him, too. I don't suppose he'd had a lot of that." },
        { kind = "say", text = "His brother came and shouted at him about it. I've never known that work." },
        { kind = "say", text = "He stayed. They thought they might put the land right between them, her with all that life in her and him knowing how things grow. They'd start with a family." },
        { kind = "note", text = "Slower. This is your trade. You have stood in that room." },
        { kind = "say", text = "There were five of them, and they had hooves. They came out screaming, and they'd started on each other before they were dry. Those were the first centaur. You'll have met the grandchildren." },
        { kind = "say", text = "I've had fathers faint. I've had them laugh, and walk out, and one went and mended a fence. You say to them, it's all right, have another look. They have another look, and it comes." },
        { kind = "say", text = "He had another look." },
        { kind = "emote", text = "shakes their head, very slightly." },
        { kind = "say", text = "Babies look straight up at you. They're finding out what they are. He put his hand out to them, he did try, but they'd seen it by then." },
        { kind = "say", text = "They killed him. They were an hour old, and that was old enough." },
        { kind = "say", text = "They were sorry straight after, and they still are. That cave's the holiest place they've got, and they'll run you down if you go anywhere near it." },
        { kind = "say", text = "She kept him. She kept the body, and she's got his spirit in there as well, and she won't let go of it. She's never sent word to his father. She's frightened of what he'd say." },
        { kind = "say", text = "It's green in there. In all of Desolace it's the one place. There's a waterfall, and ferns, and flowers coming up thick all round where he's lying." },
        { kind = "say", text = "I've thought about going in, just to tell him. It's all right, I'd say. You did have another look. With some fathers it takes a week." },
      },
    },
  },
})
