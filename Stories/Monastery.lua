local _, ns = ...

-- Bundled lore retelling: the Scarlet Monastery (Tirisfal Glades). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:monastery",
  schema = 1,
  rev = 1,
  title = "Are You Clean?",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "A brother at a monastery gate had one question for everyone who came. It was a good question, the first year.",
    zones = { "Tirisfal Glades", "Scarlet Monastery" },
    faction = "Neutral",
    tone = "eerie",
    tags = { "scarlet crusade", "plague", "fear", "lordaeron", "dungeon", "short" },
    suits = { "Human", "Scourge", "Dwarf" },
  },
  background = {
    { heading = "Names", text = "The Scarlet Crusade, who wear red and hunt the undead.\nMograine, the commander at the monastery.\nSally Whitemane, the High Inquisitor, who truly rules it.\nThe brother at the gate and the things that happen to him are invented for the tale." },
    { heading = "Places", text = "The Scarlet Monastery, in the northeast of Tirisfal Glades.\nBefore the war it was a house of learning for priests." },
    { heading = "Facts", text = "The plague of undeath came to Lordaeron in the grain.\nAfter the war the Scarlet Crusade made the old monastery its fortress.\nIt came to believe that every stranger might carry the plague, and every other people above all.\nIts riders have killed whole villages that they took to be infected.\nAs a girl Whitemane saw her family die of the plague, and had to destroy them when they rose." },
    { heading = "If asked...", text = "Are they all mad? \"No. That is the bad part. They are frightened, and they are many.\"\nDid the Crusade never do any good? \"It did. Ask in Hearthglen. Then ask in the villages.\"\nWhere is the brother now? \"I asked for him at the gate. It was not a success.\"" },
    { heading = "Sources", text = "Scarlet Monastery - https://warcraft.wiki.gg/wiki/Scarlet_Monastery\nScarlet Crusade - https://warcraft.wiki.gg/wiki/Scarlet_Crusade\nHigh Inquisitor Whitemane - https://warcraft.wiki.gg/wiki/High_Inquisitor_Whitemane\nScarlet Commander Mograine - https://warcraft.wiki.gg/wiki/Scarlet_Commander_Mograine\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "The question comes back several times. Ask it calmly, and look at a new person each time." },
        { kind = "say", text = "There was a brother at the gate of the old monastery, up in Tirisfal. He had one task. He asked everybody who came the same question: are you clean?" },
        { kind = "say", text = "It was a good question, that year. The plague was in the bread. A man could come to your gate smiling, and be dead by evening, and get up again at midnight.", variants = {
          Scourge = "It was a good question, that year. The plague was in the bread. A man could come to your gate smiling, and be dead by evening, and get up again at midnight. Some of us remember it.",
        } },
        { kind = "say", text = "So he asked, and he looked at their hands, and he let most of them in. There was soup. There were books. It was a kind house, and always had been." },
        { kind = "say", text = "Then one of those who had said yes was not clean. And after that night there were a good many empty beds. The brothers put on red, and they began to ask more loudly." },
        { kind = "say", text = "They asked the farmers: are you clean? The farmers had dirt under their nails. The gate stayed shut." },
        { kind = "say", text = "They asked the dwarves and the elves, old friends, who had come to help. But who can tell, with a dwarf? The gate stayed shut.", variants = {
          Dwarf = "They asked us, and the elves. We had come to help. But who can tell, they said, with a dwarf? The gate stayed shut.",
        } },
        { kind = "emote", text = "looks closely at the hands of the nearest listener." },
        { kind = "say", text = "Once they rode out and asked a whole village. The village said yes. They did not believe it. I will not tell you about that village." },
        { kind = "say", text = "And then they began to ask indoors. The cook had a cough. The boy who rang the bell had looked too long at the graves. There are rooms in that house now where they ask all night." },
        { kind = "say", text = "Whitemane does the asking, the High Inquisitor. When she was a girl she lost her family twice in one night. First they died, and then they got up. I think she has been afraid every hour since." },
        { kind = "say", text = "And our brother at the gate? He washed. He washed before prayers and after prayers. He washed until his hands were as red as his coat." },
        { kind = "emote", text = "rubs one hand with the other, slowly, and does not stop." },
        { kind = "say", text = "One night there was nobody outside. Nobody had come for weeks. And he heard somebody ask, quite close to him: are you clean?" },
        { kind = "say", text = "It was his own voice. And he found that he did not know." },
        { kind = "note", text = "Stop rubbing your hands. Wait a little." },
        { kind = "say", text = "If you go up there, you will meet a new man at the gate, in red. He will not wait for your answer. But look at his hands." },
      },
    },
  },
})
