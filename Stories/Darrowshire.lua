local _, ns = ...

-- Bundled lore retelling: Pamela Redpath and Darrowshire (Eastern Plaguelands). Original wording;
-- facts from the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:darrowshire",
  schema = 1,
  rev = 3,
  title = "The Doll of Darrowshire",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "In a ruined village a little girl is still waiting for her father. She does not know why he is late.",
    zones = { "Eastern Plaguelands", "Western Plaguelands" },
    faction = "Neutral",
    tone = "eerie",
    tags = { "ghost", "child", "plague", "family", "lordaeron" },
    suits = { "Human", "Scourge", "Alliance", "Horde" },
  },
  background = {
    { heading = "Names", text = "Pamela Redpath, a little girl, now a ghost.\nCaptain Joseph Redpath, her father, who led the militia.\nDavil Crokford, a paladin born in the village.\nHorgus, a lord of ghouls.\nMarduk, a death knight.\nMarlene, Pamela's aunt, and Carlin, her uncle.\nThe traveller who tells it and the blue dress on the doll, invented for the tale." },
    { heading = "Places", text = "Darrowshire, a ruined village in the south of the Eastern Plaguelands.\nSorrow Hill, over in the western half of the Plaguelands, where Marlene's ghost waited." },
    { heading = "Facts", text = "Darrowshire was cut off when the Scourge overran Lordaeron.\nSoldiers, militia and paladins defended it, and at first they won.\nCrokford killed Horgus and died of his wounds.\nMarduk tore out Redpath's spirit and turned it against the village.\nNobody in the village was spared.\nPamela's ghost sends travellers to look for a doll, which is in pieces.\nSome tell of travellers who fought the battle again, among ghosts, to free her father." },
    { heading = "If asked...", text = "Does she know that she is dead? \"I didn't bring it up. Would you?\"\nWas it her father's fault? \"No. That was done to him.\"\nIs the ending true? \"I bought dinner for the woman who told me. She didn't want pudding.\"\nCan I visit her? \"Yes. Say hello back.\"\nWhat if I have seen the doll? \"Then you know the way. She'll say please.\"" },
    { heading = "Sources", text = "Pamela Redpath - https://warcraft.wiki.gg/wiki/Pamela_Redpath\nDarrowshire - https://warcraft.wiki.gg/wiki/Darrowshire\nBattle of Darrowshire - https://warcraft.wiki.gg/wiki/Battle_of_Darrowshire\nJoseph Redpath - https://warcraft.wiki.gg/wiki/Joseph_Redpath\nDavil Lightfire - https://warcraft.wiki.gg/wiki/Davil_Lightfire\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "This one is about a child who died. Check that your listeners are fine with that before you start." },
        { kind = "emote", text = "takes out a needle and some thread, and has trouble getting the one through the other." },
        { kind = "say", text = "This one's about a doll. I'm no good with children, so if I tell it wrong, that's why." },
        { kind = "say", text = "I'd cut across the south end of the Plaguelands to save a day. There's a village there called Darrowshire, all fallen in, and I was nearly through it when somebody said hello.", variants = {
          Scourge = "I'd cut across the south end of the Plaguelands to save a day. There's a village there called Darrowshire, all fallen in, and somebody said hello to me. People don't, as a rule. Not to me.",
        } },
        { kind = "say", text = "She was about up to here. I could see the door through her." },
        { kind = "emote", text = "holds a hand out flat, level with their belt." },
        { kind = "say", text = "Pamela, she's called. She wanted to know had I seen her doll. She couldn't go and look herself, because her father had told her to stay in the house till he got back." },
        { kind = "note", text = "Ask it in earnest, and look at their hands and their bags. Give them time to say no." },
        { kind = "say", text = "I said I'd ask everyone I met. It's a rag doll, with a blue dress on. Has anybody here seen it?" },
        { kind = "say", text = "I asked when that was. She said this morning." },
        { kind = "note", text = "Wait. Do not help them with it." },
        { kind = "say", text = "I had the rest from her uncle, Carlin. He's alive. He won't go there." },
        { kind = "say", text = "When the dead came through Lordaeron, the village got cut off. Her father was a captain, Joseph Redpath. He'd got some soldiers and a great many farmers, and he stood them all in a row in front of the houses." },
        { kind = "say", text = "It worked, too. Carlin gets loud when he tells you that. They threw them back twice! A local lad, a paladin, killed the thing that was leading the ghouls. He died of it, but they were holding." },
        { kind = "say", text = "Then a death knight rode up to the captain. He never drew his sword. He pulled the man's soul out, and what was left standing there turned round and looked at the houses." },
        { kind = "say", text = "Carlin stops there. I'm going to stop there as well." },
        { kind = "emote", text = "finds the hole in the needle at last." },
        { kind = "say", text = "She doesn't know. She told me it got very noisy, and then it didn't, and he's late." },
        { kind = "say", text = "I had people waiting for me, with money. I spent the whole of that day going through those houses for a doll." },
        { kind = "say", text = "It was in bits. The head was in one place and the rest was all over, and there were ghouls in the second house. I've been asked if it was worth it, for a doll. She'd said please." },
        { kind = "say", text = "I sat down on her step and sewed it up, and I can't sew. I put one arm on back to front." },
        { kind = "say", text = "She had a good look at it. She said that was how it used to be." },
        { kind = "emote", text = "pulls a stitch tight, and bites off the thread." },
        { kind = "say", text = "She was being kind." },
        { kind = "say", text = "I've met people who say you can go back. There's some way to call it all up again, the whole battle, and you stand in the row with the farmers. When the captain turns, you're there, and you get him loose." },
        { kind = "say", text = "One of them told me she'd watched him come up the path afterwards, with his hands empty. He called out, and the door opened." },
        { kind = "say", text = "I can't say if it's true. I bought her dinner." },
        { kind = "say", text = "I still go that way when I'm heading east. It doesn't save any time at all." },
      },
    },
  },
})
