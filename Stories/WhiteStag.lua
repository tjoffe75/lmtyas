local _, ns = ...

-- Bundled lore retelling: Malorne and Elune (Moonglade). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:white_stag",
  schema = 1,
  rev = 2,
  title = "The Stag Who Chased the Moon",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "Everyone agrees that the White Stag won the Moon. Nobody agrees how. Tonight your listeners choose the telling.",
    zones = { "Moonglade", "Mulgore" },
    faction = "Neutral",
    tone = "mythic",
    tags = { "elune", "malorne", "cenarius", "moon", "myth" },
    suits = { "NightElf", "Tauren" },
  },
  background = {
    { heading = "Names", text = "Malorne, the White Stag. The tauren call him Apa'ro.\nElune, the moon. The tauren call her Mu'sha.\nCenarius, their son, lord of the forest.\nYsera, the green dragon who fostered him.\nThe couple who can't agree, and the tauren who was asked, invented for the tale." },
    { heading = "Places", text = "Moonglade, the druids' valley in the north.\nThunder Bluff, where the tauren telling hangs on a tent wall." },
    { heading = "Facts", text = "Malorne walked the world when it was new.\nIn the tauren myth hunters chase him, and he bargains with the moon for her help.\nIn another version he falls in love at the first nightfall and chases her until he reaches her.\nBoth tellings end with their son, Cenarius.\nYsera raised Cenarius, so some take her for his mother." },
    { heading = "If asked...", text = "Which version is true? \"Mine. Don't write that down.\"\nIs Malorne dead? \"He fell in the old war, fighting for his son. We agree about that one, and we don't tell it.\"\nWhy Mu'sha? \"It's what the tauren call her. She's never said which she prefers.\"" },
    { heading = "Sources", text = "Malorne - https://warcraft.wiki.gg/wiki/Malorne\nThe White Stag and the Moon - https://warcraft.wiki.gg/wiki/The_White_Stag_and_the_Moon\nCenarius - https://warcraft.wiki.gg/wiki/Cenarius\nElune - https://warcraft.wiki.gg/wiki/Elune\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You have been married for a very long time. Your other half tells this story differently, and is wrong. Best under a clear sky." },
        { kind = "emote", text = "looks up for the moon, and moves over to get a better view." },
        { kind = "say", text = "There's two ways to tell this, and I've been married to the other one for thirty years." },
        { kind = "say", text = "We agree about the stag. I'll start with him, it's safer. This was when the world was new, and he was white all over, and as big as a hill. Things came up green wherever he'd put his feet.", variants = {
          NightElf = "We agree about the stag. This was when the world was new. Malorne, we call him. He was white all over, and as big as a hill, and things came up green wherever he'd put his feet.",
          Tauren = "We agree about the stag. This was when the world was new. Apa'ro, we call him. He was white all over, and as big as a hill, and things came up green wherever he'd put his feet.",
        } },
        { kind = "say", text = "We agree about the moon as well. There she is, look. Or she's behind that. The two of them fell in love, there's no arguing with it, because there was a baby." },
        { kind = "say", text = "It's how they met. At home I'm told that it started with a hunt. I say it started when it got dark. We've had this out in front of guests." },
        { kind = "anim", token = "TALKQ" },
        { kind = "say", text = "You choose, and I'll tell it fair, whichever it is. I'll do my best." },
      },
      choice = {
        prompt = "How did they meet?",
        options = {
          { label = "The hunt", target = "hunt" },
          { label = "The first night", target = "night" },
        },
      },
    },
    hunt = {
      lines = {
        { kind = "say", text = "Oh, you want that one. Fine. It's the tauren who tell it like this, and they're hunters, so there you are." },
        { kind = "say", text = "There were some hunters who'd caught everything there was. They'd got all the songs about it. The only one they hadn't had was him, so they went after him, singing, for days." },
        { kind = "say", text = "He was quicker than they were, but there were a lot of them. They got him going uphill, and they kept him going uphill, until there wasn't any more hill." },
        { kind = "emote", text = "drums two fingers on one knee, faster and faster, and stops." },
        { kind = "say", text = "So he jumped. You'd have jumped. He went straight up into the night, and he got his antlers caught in the stars. He hung there like washing." },
        { kind = "say", text = "She was sitting right next to him. And he says, very stiff, all four legs dangling, \"Madam, if you'd be good enough to get me down, you may name your price.\"" },
        { kind = "note", text = "Wait. Let them guess the price." },
        { kind = "say", text = "She said, \"Love me, then.\" Well! I will admit that's good. I've always liked her in this one." },
        { kind = "say", text = "She picked him out of it, one star at a time, and I don't believe she rushed. The hunters stood about for a bit and went home." },
      },
      next = "son",
    },
    night = {
      lines = {
        { kind = "say", text = "Thank you. You've got taste. Now, think about it, there must have been a first night, mustn't there? They'd only ever had daytime. And one evening the light starts to go, and it keeps on going." },
        { kind = "say", text = "They thought that was it. Every bird, every mouse, they all lay down where they were and waited to be dead." },
        { kind = "say", text = "He was frightened too. That's the part I like. He's as big as a hill and he's standing there in the dark with his knees knocking." },
        { kind = "emote", text = "holds one hand out in the dark, and watches it shake." },
        { kind = "say", text = "Then there's a bit of silver on the ground, just in front of him. He looks at it. There's another bit, further on. He puts his foot on that one, and there's another." },
        { kind = "say", text = "She walked him all the way through it like that, till the morning. Then he looked up to see who'd been so nice." },
        { kind = "say", text = "That was him done for. He ran after her every night from then on, right across the sky, and people told him, you can't catch that, it's the moon. He'd got a little bit faster every time." },
        { kind = "note", text = "No joke on the next line. Say it to one person." },
        { kind = "say", text = "One night she stopped and waited for him. She'd never done it for anyone before." },
      },
      next = "son",
    },
    son = {
      lines = {
        { kind = "say", text = "Either way, there was a son. Cenarius. Antlers from his father, and leaves growing in his beard, and he taught the first druids everything they know.", variants = {
          NightElf = "Either way, there was a son. Cenarius. Antlers from his father, and leaves growing in his beard, and he taught our first druids everything they know. I was brought up on it.",
        } },
        { kind = "say", text = "She couldn't stay down here to bring him up, being the moon. There was a green dragon, Ysera, who took him in and raised him as her own. People forget about her. She'll have done all the washing." },
        { kind = "emote", text = "leans back, and finds the moon again." },
        { kind = "say", text = "I asked a tauren once which one of us had got it right. He said, \"What were you two doing when you met?\"" },
        { kind = "say", text = "I was lost. I'd been out after mushrooms and it got dark, and somebody came along with a lamp. And I'm told I was making a noise like something you'd hunt." },
        { kind = "emote", text = "smiles at nobody in particular." },
        { kind = "say", text = "I haven't passed that on at home." },
      },
    },
  },
})
