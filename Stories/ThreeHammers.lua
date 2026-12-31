local _, ns = ...

-- Bundled lore retelling: the War of the Three Hammers (Ironforge and Blackrock Mountain).
-- Original wording; facts from the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:three_hammers",
  schema = 1,
  rev = 3,
  title = "Three Hammers, One Mountain",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "Three dwarf clans, one empty throne, and a thane so angry that something in the fire heard him.",
    zones = { "Dun Morogh", "Ironforge", "Searing Gorge", "Burning Steppes" },
    faction = "Alliance",
    tone = "heroic",
    tags = { "dwarf", "war", "clan", "ragnaros", "blackrock" },
    suits = { "Dwarf", "Gnome", "Alliance" },
  },
  background = {
    { heading = "Names", text = "Modimus Anvilmar, the High King who belonged to no clan.\nMadoran Bronzebeard, thane of the Bronzebeards.\nKhardros Wildhammer, thane of the Wildhammers.\nThaurissan, sorcerer-thane of the Dark Irons.\nModgud, his wife, a sorceress.\nRagnaros, the Firelord.\nThe relation who tells it, invented for the tale." },
    { heading = "Places", text = "Ironforge, the mountain city in Dun Morogh.\nGrim Batol, the Wildhammers' second home, now cursed.\nBlackrock Mountain, with the Searing Gorge to its north and the Burning Steppes to its south.\nAerie Peak, in the Hinterlands, where the Wildhammers live now.\nThe Thandol Span, the great bridge north of the Wetlands." },
    { heading = "Facts", text = "The war broke out when the old king died, more than two centuries before the orcs came.\nThe Bronzebeards were the largest clan and kept Ironforge.\nThe Wildhammers built Grim Batol. The Dark Irons went south.\nYears later Thaurissan attacked Ironforge while Modgud attacked Grim Batol.\nKhardros killed Modgud, and her dying curse ruined the city.\nThaurissan tried a great spell and called up Ragnaros by mistake.\nThe blast killed him and made Blackrock Mountain. Ragnaros enslaved the clan." },
    { heading = "If asked...", text = "Who started it? \"Well, I wouldn't like to say. Downstairs.\"\nWhy did the king's son not take over? \"They were fighting before anyone could find the crown.\"\nAre the clans friends now? \"Two of them. They built a bridge, it's lovely.\"\nDid anybody ever go first? \"I only asked tonight.\"\nIs Ragnaros still down there? \"Put your hand on the mountain. It's warm.\"" },
    { heading = "Sources", text = "War of the Three Hammers - https://warcraft.wiki.gg/wiki/War_of_the_Three_Hammers\nModgud - https://warcraft.wiki.gg/wiki/Modgud\nMadoran Bronzebeard - https://warcraft.wiki.gg/wiki/Madoran_Bronzebeard\nKhardros Wildhammer - https://warcraft.wiki.gg/wiki/Khardros_Wildhammer\nBlackrock Mountain - https://warcraft.wiki.gg/wiki/Blackrock_Mountain\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Tell it like gossip about your own relations. You know them all. You have a side, and you pretend that you have not." },
        { kind = "emote", text = "settles down comfortably, and checks who is listening." },
        { kind = "say", text = "You haven't seen a family till you've seen one where somebody's died and left a mountain." },
        { kind = "say", text = "The old king was Modimus Anvilmar. Lovely man. He had three clans under one roof in Ironforge, and as long as he was at the head of the table they passed each other the salt.", variants = {
          Dwarf = "The old king was Modimus Anvilmar. My gran still puts a cup out for him. He had three clans under one roof in Ironforge, and as long as he was at the head of the table they passed each other the salt.",
        } },
        { kind = "say", text = "You had the Bronzebeards. Big family, very respectable, and didn't they let you know it. You had the Wildhammers, who were never indoors, and when they were there was mud in the butter." },
        { kind = "say", text = "And the Dark Irons had the downstairs. They had money. You'd go down to borrow a cup of something and there'd be chanting, and they'd only open the door this much." },
        { kind = "emote", text = "shows how much, with a finger and thumb." },
        { kind = "emote", text = "divides the circle into three with a finger, one side after another." },
        { kind = "say", text = "You're the Bronzebeards, over there, so sit up straight. You're the Wildhammers, get your boots off that. And you're the Dark Irons. We're not going to say anything about it. Just don't look at each other." },
        { kind = "say", text = "Well, he died. They hadn't even got the crown on his boy before somebody said something about somebody's beard." },
        { kind = "say", text = "It went on for years! In the corridors! You had to put armour on to go to the pantry. The Bronzebeards won it, there were just more of them, and the other two were told to find somewhere else." },
        { kind = "say", text = "The Wildhammers took it very well, considering. They went off and built Grim Batol, and it was gorgeous, and I'm told they hardly mentioned it again." },
        { kind = "say", text = "The Dark Irons went south and did nicely for themselves. But Thaurissan, that's their thane, he'd sit there in his own hall, off his own gold plates, and talk about Ironforge. Every night. You feel for the guests." },
        { kind = "say", text = "One day he and his wife set out to get the lot. He took half the army to Ironforge, and she took the other half to Grim Batol." },
        { kind = "emote", text = "leans in, and drops their voice." },
        { kind = "say", text = "She was clever, his wife. Modgud. She could make the shadows get up and walk. That's what the Wildhammers met on their own stairs. Their thane went straight through the middle of it with his hammer, and he killed her." },
        { kind = "say", text = "She cursed the place while she was dying. They scrubbed it, they had people in, it made no difference. There hasn't been a Wildhammer living in it since." },
        { kind = "say", text = "Thaurissan had got right down to the forges in Ironforge before the Bronzebeards threw him out. Then somebody had to go and tell him about his wife.", variants = {
          Dwarf = "Thaurissan had got right down to the forges in Ironforge before we threw him out. Then somebody had to go and tell him about his wife.",
        } },
        { kind = "note", text = "Drop the gossip. You are sorry for him, and it surprises you." },
        { kind = "say", text = "I do feel for him there. I never expect to. All those years he'd been so angry, and it was about a house." },
        { kind = "say", text = "The two clans were coming south after him, and he'd run out of soldiers. He went down under his city and called into the fire for help, and I don't think he was particular about who came." },
        { kind = "say", text = "It was Ragnaros. The Firelord. Thaurissan was dead before he'd finished the sentence, and the mountains blew open for miles around. You can see it from anywhere down there. That's what Blackrock is." },
        { kind = "say", text = "His people belong to that thing now. The children do as well, and there isn't one of them who's ever set foot in Ironforge." },
        { kind = "emote", text = "picks a bit of fluff off one sleeve, and does not look up." },
        { kind = "say", text = "The others saw the sky go red, and they turned round and went home. They get on very well these days, the Bronzebeards and the Wildhammers. They've built a bridge." },
        { kind = "say", text = "They don't visit the Dark Irons. It's been more than two hundred years. I did ask once, and I was told it's not for us to go first." },
        { kind = "note", text = "Look at the three sides of the circle, one after another. Then ask it as if you meant it. Wait to see if somebody moves." },
        { kind = "say", text = "Well? You're all sat here. Would one of you like to go first?" },
      },
    },
  },
})
