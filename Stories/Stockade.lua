local _, ns = ...

-- Bundled lore retelling: The Stockade (Stormwind City). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:stockade",
  schema = 1,
  rev = 1,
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
    { heading = "Names", text = "Bazil Thredd, once the right hand of Edwin VanCleef.\nWarden Thelwater, who runs the prison.\nThe Defias Brotherhood, who wear red cloth over their faces.\nThe guard and the officer, invented figures of the tale." },
    { heading = "Places", text = "The Stockade, the prison under the canals of Stormwind." },
    { heading = "Facts", text = "The prisoners rose, drove out the guards and hold the whole prison.\nThe rising was led by Bazil Thredd. After years alone he had begun to have visits from a stranger.\nThe gang once made scarves for themselves out of the prison's blankets.\nAmong the others are Kam Deepfury, blamed for the bridge at Thandol Span, Dextren Ward, who sold bodies from a graveyard, and Hamhock, an ogre with two heads.\nThe warden would rather not have his captain hear of it." },
    { heading = "If asked...", text = "Who was the visitor? \"A man named Maelik. We have it in writing now.\"\nDo the people of Stormwind know? \"No. And you did not hear it from me.\"\nWhat became of the guard? \"He was given a new post. It is a very quiet lighthouse.\"" },
    { heading = "Sources", text = "The Stockade - https://warcraft.wiki.gg/wiki/The_Stockade\nBazil Thredd - https://warcraft.wiki.gg/wiki/Bazil_Thredd\nWarden Thelwater - https://warcraft.wiki.gg/wiki/Warden_Thelwater\nKam Deepfury - https://warcraft.wiki.gg/wiki/Kam_Deepfury\nDextren Ward - https://warcraft.wiki.gg/wiki/Dextren_Ward\nHamhock - https://warcraft.wiki.gg/wiki/Hamhock\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You are a guard in front of an officer. Stand straight, look at nobody, and report it all as if it were quite normal." },
        { kind = "emote", text = "stands very straight, and salutes with the wrong hand." },
        { kind = "say", text = "Evening report from the Stockade, sir. All the prisoners are present. That is the good news." },
        { kind = "say", text = "It is more a question of where, sir. They are present in the corridors. They are present in the guardroom. One of them is present in my coat." },
        { kind = "say", text = "It began with the blankets. They complained of the cold, so we gave them wool blankets. And the next day they all had scarves. Red ones, sir. We thought it looked cheerful." },
        { kind = "say", text = "Then there was the visitor. Bazil Thredd had not had a visitor in years. And then a gentleman came to see him, again and again. We were happy for him, sir. We brought a second chair." },
        { kind = "say", text = "Looking back, sir, Thredd was the right hand of Edwin VanCleef. We might have asked the gentleman for his name." },
        { kind = "say", text = "So tonight I opened the door with the soup, and there they were. In all directions." },
        { kind = "say", text = "I told them to go back to their cells. They took a vote on it." },
        { kind = "say", text = "How many guards are still inside? None, sir. We withdrew in good order. I was the first one out, so I did not see much of the order." },
        { kind = "say", text = "Who is loose? A dwarf who blew up a bridge. A man who sold dead people. And an ogre with two heads. We have only one set of papers for him. The left head has been very reasonable." },
        { kind = "say", text = "No, sir, the city has noticed nothing. A lady on the canal asked about the screaming. I told her it was choir practice." },
        { kind = "say", text = "The warden is at the door, sir. He is holding it shut. He has been holding it since supper. And he begs you not to tell the captain." },
        { kind = "say", text = "Oh. You are the captain, sir." },
        { kind = "say", text = "Then I have nothing to report." },
        { kind = "note", text = "Step out of the guard now, and speak as yourself." },
        { kind = "say", text = "And that is why the warden wants some people who are brave, and who can keep their mouths shut. And here you all are, sitting by a fire with your swords on." },
        { kind = "say", text = "You will find the door by the canal. The key is in it. It has not been much use lately.", variants = {
          Dwarf = "You will find the door by the canal. The key is in it. It is human work, that lock. I say no more.",
        } },
      },
    },
  },
})
