local _, ns = ...

-- Bundled lore retelling: Malorne and Elune (Moonglade). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:white_stag",
  schema = 1,
  rev = 1,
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
    { heading = "Names", text = "Malorne, the White Stag. The tauren call him Apa'ro.\nElune, the moon. The tauren call her Mu'sha.\nCenarius, their son, lord of the forest.\nYsera, the green dragon who fostered him." },
    { heading = "Places", text = "Moonglade, the druids' valley in the north.\nThunder Bluff, where the tauren telling hangs on a tent wall." },
    { heading = "Facts", text = "Malorne walked the world when it was new.\nIn the tauren myth hunters chase him, and he bargains with the moon for her help.\nIn another version he falls in love at the first nightfall and chases her until he reaches her.\nBoth tellings end with their son, Cenarius.\nYsera raised Cenarius, so some take her for his mother." },
    { heading = "If asked...", text = "Which version is true? \"Yes.\"\nIs Malorne dead? \"He fell in the old war, saving his son. That is a tale for another fire.\"\nWhy Mu'sha? \"It is the tauren name for the moon. It is much older than any of us.\"" },
    { heading = "Sources", text = "Malorne - https://warcraft.wiki.gg/wiki/Malorne\nThe White Stag and the Moon - https://warcraft.wiki.gg/wiki/The_White_Stag_and_the_Moon\nCenarius - https://warcraft.wiki.gg/wiki/Cenarius\nElune - https://warcraft.wiki.gg/wiki/Elune\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Best on a clear night. If the moon is up, begin by looking at it." },
        { kind = "emote", text = "leans back, and searches the sky for the moon." },
        { kind = "say", text = "There she is, or there she would be. Take a good look at her. This is a love story, and she is in it." },
        { kind = "say", text = "In the first days there was a stag. I do not mean a large deer. When he stood on a hill, the hill looked smaller." },
        { kind = "say", text = "He was white all over, and where he walked, things grew. The elves call him Malorne. To the tauren he is Apa'ro.", variants = {
          Tauren = "He was white all over, and where he walked, things grew. We call him Apa'ro. The elves say Malorne.",
          NightElf = "He was white all over, and where he walked, things grew. We call him Malorne. Our tauren friends say Apa'ro.",
        } },
        { kind = "say", text = "Now, everyone agrees that he won the love of the moon. The elves say so, and the tauren say so, and those two do not agree on much." },
        { kind = "say", text = "But how he did it? Ah. I have heard two tellings, and I have seen grown druids raise their voices over it." },
        { kind = "say", text = "The tauren, who are hunters, say that it began with a hunt. The other telling says it began with the very first night." },
        { kind = "anim", token = "TALKQ" },
        { kind = "say", text = "I will not choose for you. I want to sleep in this camp. So tell me, which shall it be?" },
      },
      choice = {
        prompt = "Which telling do they want?",
        options = {
          { label = "The hunt", target = "hunt" },
          { label = "The first night", target = "night" },
        },
      },
    },
    hunt = {
      lines = {
        { kind = "say", text = "The hunt, then. Picture the plains with the grass as high as your chest, and hunters running through it, singing." },
        { kind = "say", text = "They were the first and the best of them, and they had killed everything worth a song. Everything but one." },
        { kind = "say", text = "They ran him for days. He was faster than they were. But they were many, and they were patient, and they did not need to love him to follow him." },
        { kind = "emote", text = "drums two fingers on one knee, like hooves far away." },
        { kind = "say", text = "They drove him up, and up, until there was no more hill. There was only sky in front of him, with the moon sitting in it." },
        { kind = "say", text = "He leapt. What else could he do? He leapt clean into the night, and his great antlers caught among the stars, and there he hung." },
        { kind = "say", text = "So the White Stag spoke to the moon, and he was too proud to beg. Free me, he said, and ask what you like for it." },
        { kind = "say", text = "And she looked at him for a while, all tangled up in her sky. And she asked him to love her." },
        { kind = "note", text = "Let them smile at this. It is a good bargain." },
        { kind = "say", text = "So she lifted him out, star by star, and the hunters went home hungry. And he kept his side of the bargain. They say it was no hardship." },
      },
      next = "son",
    },
    night = {
      lines = {
        { kind = "say", text = "The first night, then. Picture a world that has only ever known the day. And then, one evening, the light goes out." },
        { kind = "say", text = "Nobody had told them about evening. Every living thing lay down, quite sure that this was the end." },
        { kind = "say", text = "And the stag was afraid too. He was as big as a hill, and he stood in the black wood and shook." },
        { kind = "emote", text = "shivers, and looks from side to side." },
        { kind = "say", text = "Then something silver touched the ground in front of him. A little farther on, it touched the ground again. It was showing him the path." },
        { kind = "say", text = "He followed it all night. And when he looked up to see who had been so kind, well, that was that." },
        { kind = "say", text = "He began to chase her. Now you may say that is foolish, and you would not be the first. Many have loved the moon, and it has done them no good." },
        { kind = "say", text = "She comes when she likes. She goes when she likes. You cannot catch her in a net or keep her in a bowl of water." },
        { kind = "say", text = "But he ran every night, right across the sky, and every night he ran a little faster. Until one night he did not have to run any more." },
        { kind = "note", text = "Say the next line simply. No smile this time." },
        { kind = "say", text = "She had waited for him. In all her nights she had never waited for anybody." },
      },
      next = "son",
    },
    son = {
      lines = {
        { kind = "say", text = "So there you have it. And here the two tellings meet again, like two paths at a spring." },
        { kind = "say", text = "For the stag and the moon had a son. He had his father's antlers, and hooves, and green growing things for a beard." },
        { kind = "say", text = "He was Cenarius. He grew up to teach the first druids, so every druid who ever healed your foot owes something to that night.", variants = {
          NightElf = "He was Cenarius. He grew up to teach our first druids. So we are, all of us, a little in debt to a stag who would not give up.",
        } },
        { kind = "say", text = "But the moon cannot stay on the ground, and a child needs somebody who can. So a green dragon named Ysera took him in and raised him." },
        { kind = "emote", text = "draws a circle in the air, slowly, and lets the hand fall." },
        { kind = "say", text = "I once asked a tauren which telling was the true one. He thought about it all through supper." },
        { kind = "say", text = "Then he said: my people hunt, so we remember a hunt. The elves were afraid of the dark, so they remember a light. She is up there. Ask her." },
        { kind = "emote", text = "bows their head to the moon." },
        { kind = "say", text = "So go outside the firelight later, if you cannot sleep. If something white moves between the trees, let it pass. He is only on his way to her." },
      },
    },
  },
})
