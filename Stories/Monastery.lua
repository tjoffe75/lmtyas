local _, ns = ...

-- Bundled lore retelling: the Scarlet Monastery (Tirisfal Glades). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:monastery",
  schema = 1,
  rev = 2,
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
    { heading = "Names", text = "The Scarlet Crusade, who wear red and hunt the undead.\nMograine, the commander at the monastery.\nSally Whitemane, the High Inquisitor, who truly rules it.\nThe soap seller who tells it, the brother at the gate and what happens to him are invented for the tale." },
    { heading = "Places", text = "The Scarlet Monastery, in the northeast of Tirisfal Glades.\nBefore the war it was a house of learning for priests." },
    { heading = "Facts", text = "The plague of undeath came to Lordaeron in the grain.\nAfter the war the Scarlet Crusade made the old monastery its fortress.\nIt came to believe that every stranger might carry the plague, and every other people above all.\nIts riders have killed whole villages that they took to be infected.\nAs a girl Whitemane saw her family die of the plague, and had to destroy them when they rose." },
    { heading = "If asked...", text = "Are they all mad? \"No. I'd feel better if they were. They were always very civil about the soap.\"\nDid the Crusade never do any good? \"They did, up at Hearthglen. I'd ask there first, and then I'd ask in the villages.\"\nWhere is the brother now? \"I didn't see him the last time I went by. I didn't stop.\"" },
    { heading = "Sources", text = "Scarlet Monastery - https://warcraft.wiki.gg/wiki/Scarlet_Monastery\nScarlet Crusade - https://warcraft.wiki.gg/wiki/Scarlet_Crusade\nHigh Inquisitor Whitemane - https://warcraft.wiki.gg/wiki/High_Inquisitor_Whitemane\nScarlet Commander Mograine - https://warcraft.wiki.gg/wiki/Scarlet_Commander_Mograine\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You sell soap from door to door. Friendly patter, and a new pair of hands each time you ask the question." },
        { kind = "emote", text = "takes hold of the nearest listener's hand, turns it over, and tuts." },
        { kind = "say", text = "Soap! Lavender, pine tar, plain. I go door to door. I'll tell you about the best customer I ever had, and why I don't call there any more." },
        { kind = "say", text = "It was the big monastery up in Tirisfal. They'd have been priests, scholars, that sort. They kept a brother on the gate, and he'd one question for everybody. \"Are you clean?\"" },
        { kind = "say", text = "I thought that was marvellous. I said, \"Sir, I'm the man you want.\"" },
        { kind = "say", text = "It was a fair thing to ask, that year. The plague was in the bread. You could have a fellow walk up smiling, and he'd be dead at supper, and by midnight he'd be back on his feet.", variants = {
          Scourge = "It was a fair thing to ask, that year. The plague was in the bread. You could have a fellow walk up smiling, and he'd be dead at supper, and by midnight he'd be back on his feet. I was in excellent spirits that morning, myself.",
        } },
        { kind = "say", text = "He'd look at your hands, and in you went. There was soup. They bought two bars a month." },
        { kind = "say", text = "One of those who'd said yes was wrong about it. There were forty empty beds in that house the next day. When I came by, they'd all gone into red, and they took ten bars." },
        { kind = "say", text = "\"Are you clean?\" they'd ask the farmers. A farmer's got dirt under his nails, it's what he's for. The gate stayed shut." },
        { kind = "say", text = "There were some dwarves who'd come to help, and elves, with bandages. \"How can you tell, with a dwarf?\" the brother said to me. I said a bit of pine tar would do it. He didn't laugh. The gate stayed shut.", variants = {
          Dwarf = "There were some of us who'd come to help, with bandages. \"How can you tell, with a dwarf?\" the brother said. He said it to my face. I'd sold him forty bars by then. The gate stayed shut.",
        } },
        { kind = "emote", text = "takes another listener's hand, and looks at it for much longer." },
        { kind = "say", text = "They rode out one day and asked a village. I'd customers there. The village said it was clean." },
        { kind = "say", text = "I don't have that village on my round now." },
        { kind = "say", text = "The order went up to a crate. They'd started asking indoors. The cook had a cough. The boy who rang the bell had been looking out at the graves. There's a room where they ask you all night long. A lady called Whitemane does the asking." },
        { kind = "say", text = "She'd been a girl when it took her family. They died, and then she had to do it to them again. I sold her a bar of the lavender once. She held it as if it might go off." },
        { kind = "note", text = "Let go of the hand. The patter runs down from here." },
        { kind = "say", text = "I went in at the gate for the last time in the autumn. He was washing. He'd a bucket there. He did it before prayers, and he did it after, and his hands had come up the same red as his coat." },
        { kind = "emote", text = "rubs one hand with the other, slowly, and does not stop." },
        { kind = "say", text = "He told me that there'd been nobody at the gate for a month. He'd been standing there the night before, and he'd heard it, right by his ear. \"Are you clean?\"" },
        { kind = "say", text = "It was his own voice. He'd turned round to answer, he said, and he hadn't known what to say. He asked me. He held them out." },
        { kind = "note", text = "Stop rubbing your hands. Wait a little." },
        { kind = "say", text = "I said they were lovely. I left him the crate." },
        { kind = "say", text = "There's a new one on the gate, I'm told. He doesn't stop for the answer." },
        { kind = "emote", text = "looks into an empty sample case, and closes the lid." },
        { kind = "say", text = "I do candles now." },
      },
    },
  },
})
