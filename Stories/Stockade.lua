local _, ns = ...

-- Bundled lore retelling: The Stockade (Stormwind City). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:stockade",
  schema = 1,
  rev = 2,
  title = "Nothing to Report from the Stockade",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "A guard gives his evening report to an officer. All the prisoners are present. It is mostly a question of where.",
    zones = { "Stormwind City", "The Stockade" },
    faction = "Alliance",
    tone = "humorous",
    tags = { "prison", "stormwind", "defias", "riot", "dungeon", "short" },
    suits = { "Human", "Dwarf", "Alliance" },
  },
  background = {
    { heading = "Names", text = "Bazil Thredd, once the right hand of Edwin VanCleef.\nWarden Thelwater, who runs the prison.\nThe Defias Brotherhood, who wear red cloth over their faces.\nThe guard and the captain, invented figures of the tale. So are the scarves and the chair." },
    { heading = "Places", text = "The Stockade, the prison under the canals of Stormwind." },
    { heading = "Facts", text = "The prisoners rose, drove out the guards and hold the whole prison.\nThe rising was led by Bazil Thredd. After years alone he had begun to have visits from a stranger.\nThe gang once made scarves for themselves out of the prison's blankets.\nAmong the others are Kam Deepfury, blamed for the bridge at Thandol Span, Dextren Ward, who sold bodies from a graveyard, and Hamhock, an ogre with two heads.\nThe warden would rather not have his captain hear of it." },
    { heading = "If asked...", text = "Who was the visitor? \"A man called Maelik, sir. We've got it in writing now.\"\nDo the people of Stormwind know? \"No, sir. It's choir practice.\"\nWhat became of the guard? \"They've offered me a lighthouse, sir. I'm told it's very quiet.\"" },
    { heading = "Sources", text = "The Stockade - https://warcraft.wiki.gg/wiki/The_Stockade\nBazil Thredd - https://warcraft.wiki.gg/wiki/Bazil_Thredd\nWarden Thelwater - https://warcraft.wiki.gg/wiki/Warden_Thelwater\nKam Deepfury - https://warcraft.wiki.gg/wiki/Kam_Deepfury\nDextren Ward - https://warcraft.wiki.gg/wiki/Dextren_Ward\nHamhock - https://warcraft.wiki.gg/wiki/Hamhock\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You are a guard in front of an officer. Stand straight, look at nobody, and report it all as if it were quite normal." },
        { kind = "emote", text = "stands very straight, and salutes with the wrong hand." },
        { kind = "say", text = "Evening report from the Stockade, sir. All the prisoners are present. I thought I'd start with that." },
        { kind = "say", text = "It's more a question of where, sir. They're present in the corridors. They're present in the guardroom. One of them's present in my coat." },
        { kind = "say", text = "It was the blankets that started it. They'd said they were cold, so we gave them some nice wool ones. The next day they'd all got scarves. Red ones, sir. We thought it looked cheerful." },
        { kind = "say", text = "Then there was the visitor. Bazil Thredd hadn't had a visitor in years, sir, it was sad. There was a gentleman started coming, every week. We were pleased for him. We found them a second chair." },
        { kind = "say", text = "I've since been told that Thredd was the right hand of Edwin VanCleef. We could have asked the gentleman for his name, sir. It did come up. Everyone thought somebody else had." },
        { kind = "say", text = "I opened the door tonight with the soup, and there they all were." },
        { kind = "say", text = "I told them to go back to their cells, sir. They had a vote on it. It was quite close." },
        { kind = "say", text = "How many guards are still in there? None, sir. We withdrew in good order. I was at the front, so I didn't see much of the order." },
        { kind = "say", text = "Who's loose? There's a dwarf who blew up a bridge, sir. There's a man who sold dead people. There's an ogre with two heads, and we've only got papers for the one. The left head's been very reasonable." },
        { kind = "note", text = "Listen to a question that nobody else can hear. Look more and more unhappy." },
        { kind = "say", text = "No, sir, nobody in the city's noticed. There was a lady on the canal who asked about the screaming. I said it was choir practice. She wants to know if they do weddings." },
        { kind = "say", text = "It's the warden who's got the door, sir. He's holding it shut. He's been at it since supper. He asked me particularly not to let the captain know." },
        { kind = "say", text = "Oh. You're the captain, sir." },
        { kind = "emote", text = "salutes with the other hand, to be on the safe side." },
        { kind = "say", text = "Nothing to report, sir." },
        { kind = "note", text = "Step out of the guard now, and speak as yourself." },
        { kind = "say", text = "They want some people who are handy, and who won't talk about it after. I said I might know some. I'm looking at how you've all brought your swords to a campfire." },
        { kind = "say", text = "It's the door by the canal. The key's in it. It hasn't been a lot of use.", variants = {
          Dwarf = "It's the door by the canal. The key's in it. That's a human lock, and I had a look at it on my way past, and I've put a chair against it.",
        } },
      },
    },
  },
})
