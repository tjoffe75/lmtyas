local _, ns = ...

-- Bundled lore retelling: Stalvan Mistmantle (Duskwood). Original wording; facts from the
-- cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:stalvan",
  schema = 1,
  rev = 2,
  title = "The Ring of Manor Mistmantle",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "A fortune-teller's warning, a dark manor on a hill and a tutor who lost himself to grief. Two tellings of one terrible night.",
    zones = { "Duskwood", "Westfall", "Elwynn Forest" },
    faction = "Alliance",
    tone = "eerie",
    tags = { "ghost", "mystery", "grudge", "undead" },
    suits = { "Human", "Alliance" },
  },
  background = {
    { heading = "Names", text = "Stalvan Mistmantle, a former tutor, now undead.\nMadame Eva, the fortune-teller of Darkshire.\nAlyssa, her granddaughter.\nMarshal Haggard, who keeps papers at Eastvale Logging Camp.\nTilloa, a girl in the tale, remembered by a single flower.\nThe watchman who tells it, invented for the tale, like his talks in Moonbrook." },
    { heading = "Places", text = "Darkshire, the gloomy town of Duskwood.\nManor Mistmantle, north of Darkshire.\nThe Moonbrook schoolhouse in Westfall.\nThe Lion's Pride Inn in Goldshire.\nEastvale Logging Camp in Elwynn Forest." },
    { heading = "Facts", text = "Stalvan came from Silverpine Forest and later lived in Stormwind.\nHe taught at Moonbrook and tutored a family.\nA killing with an axe ended that life; the lore itself is unclear on the details.\nHe withdrew to the manor, was consumed by grief and anger, and became undead by unknown means.\nMadame Eva read a threat to Alyssa in the cards and sent travellers after him.\nPapers about him were left in Moonbrook, Goldshire, Stormwind and Eastvale.\nIn the quests his ring ends up with Madame Eva." },
    { heading = "If asked...", text = "Is Stalvan real? \"I've stood at his gate.\"\nWhat happened that night? \"I've got two stories and an axe. You work it out.\"\nWho is Madame Eva? \"She reads cards. I've stopped laughing about it.\"\nIs the manor still dark? \"There's a light upstairs some nights. We leave it alone.\"" },
    { heading = "Sources", text = "Stalvan Mistmantle - https://warcraft.wiki.gg/wiki/Stalvan_Mistmantle\nMadame Eva - https://warcraft.wiki.gg/wiki/Madame_Eva\nManor Mistmantle - https://warcraft.wiki.gg/wiki/Manor_Mistmantle\nThe Legend of Stalvan - https://warcraft.wiki.gg/wiki/The_Legend_of_Stalvan\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You have stood guard in Darkshire. You report, and you do not like being asked about the hill." },
        { kind = "emote", text = "sits down where they can see the road." },
        { kind = "say", text = "I'll tell it, but I'm sitting here while I do, and if I stop talking then you all stop talking." },
        { kind = "say", text = "I did a few winters with the Watch in Darkshire. It's cold, the pay's late, and the first thing they teach you is which lights in the wood to leave alone.", variants = {
          Human = "I did a few winters with the Watch in Darkshire, same as my father. It's cold, the pay's late, and the first thing they teach you is which lights in the wood to leave alone.",
          Horde = "I had this from a deserter out of Darkshire. He'd done a few winters with the Watch. It's cold, he said, the pay's late, and the first thing they teach you is which lights in the wood to leave alone.",
          Scourge = "I did a few winters with the Watch in Darkshire, when I was still breathing. The pay was late then, too. First thing they teach you is which lights in the wood to leave alone.",
        } },
        { kind = "say", text = "There's a house north of the town. They don't tell you about the house. You find out because the patrol goes round it, and you ask why." },
        { kind = "say", text = "One evening Madame Eva came out to us in her slippers. She reads cards. I don't hold with cards, but I'd never seen her run before, and she's not a young woman." },
        { kind = "say", text = "It was Alyssa, her granddaughter. She'd laid the cards for the girl and got a name out of them. Stalvan Mistmantle, up at the house." },
        { kind = "anim", token = "POINT" },
        { kind = "say", text = "Well, the Watch can't march on a man because of a card. She hired some travellers instead, and sent them round to find out who he'd been.", variants = {
          Dwarf = "Well, the Watch can't march on a man because of a card. I offered to go up and knock. They wouldn't have it. She hired some travellers instead, and sent them round to find out who he'd been.",
        } },
        { kind = "emote", text = "turns their head toward the dark, waits, and turns back." },
        { kind = "say", text = "They came home with two stories, and I can't make the one fit the other." },
      },
      choice = {
        prompt = "Which do you want, the talk or the letters?",
        options = {
          { label = "The rumour from Moonbrook", target = "rumour" },
          { label = "The letters he left behind", target = "letters" },
        },
      },
    },
    rumour = {
      lines = {
        { kind = "say", text = "Moonbrook, then. That's out in Westfall. He taught school there. There are people walking about who can do sums because of Stalvan Mistmantle." },
        { kind = "say", text = "Good teacher. Never raised his voice. He'd come down from Silverpine, kept himself to himself, and after a while a family took him on to teach at their house." },
        { kind = "say", text = "That's where they stop. You can buy them another ale. They look at the door, and all you get is that there was an axe, and it was night." },
        { kind = "emote", text = "rubs the back of their neck." },
        { kind = "say", text = "I asked if it was the girl. I don't know why I said girl. The fellow put his ale down and went home." },
        { kind = "say", text = "After that he was up at the house with the shutters closed. Somebody must have sold him bread, at first." },
      },
      next = "manor",
    },
    letters = {
      lines = {
        { kind = "say", text = "There's a letter he wrote at the Lion's Pride in Goldshire and never sent. It's got a ring on it from somebody's mug." },
        { kind = "say", text = "The rest is bits of a journal. Some of it was in Stormwind, and some had got as far as the logging camp at Eastvale, where Marshal Haggard had it in a drawer under his socks." },
        { kind = "say", text = "He's got lovely handwriting. I noticed that before anything else. You could teach from it." },
        { kind = "say", text = "It starts out about lessons. By the last page he's saying he's wept more than he ever made anybody bleed, and you're meant to feel sorry for him." },
        { kind = "emote", text = "wipes their hands on their knees." },
        { kind = "say", text = "I did, for about half a page. Then I thought, hang on, whose blood?" },
      },
      next = "manor",
    },
    manor = {
      lines = {
        { kind = "say", text = "I went up with them as far as the gate. That's as far as I was paid for.", variants = {
          Horde = "My deserter went up with them as far as the gate. That was as far as he was paid for.",
        } },
        { kind = "say", text = "It stinks up there. The garden's gone to slime, and there are things walking about in the hall that used to have names. There's one flower, in all that. The Tear of Tilloa." },
        { kind = "say", text = "I don't know who Tilloa was. I've asked." },
        { kind = "say", text = "They were in there for most of an hour. You could hear that he still had the axe." },
        { kind = "say", text = "Eva got his ring. She held it in her fist and asked were they sure, and they said yes, and she asked again." },
        { kind = "say", text = "They still lock up early in Darkshire. You ask them what for, seeing as he's dead, and they'll tell you he was dead before." },
        { kind = "emote", text = "gets up, and has one more look at the road." },
        { kind = "say", text = "It's all right. It was a deer." },
      },
    },
  },
})
