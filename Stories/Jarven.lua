local _, ns = ...

-- Bundled lore retelling: Jarven Thunderbrew and the stolen barrel (Dun Morogh). Original
-- wording; facts from the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:jarven",
  schema = 1,
  rev = 1,
  title = "The Trial of Jarven the Guard",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "One barrel is missing from the best guarded cellar in Kharanos. The guard will now explain himself, and it will not help.",
    zones = { "Dun Morogh" },
    faction = "Alliance",
    tone = "humorous",
    tags = { "beer", "dwarf", "theft", "kharanos", "short" },
    suits = { "Dwarf", "Alliance" },
  },
  background = {
    { heading = "Names", text = "Jarven Thunderbrew, who guards the cellar.\nMarleth Barleybrew, a rival brewer.\nThe judge, an invented figure of the tale." },
    { heading = "Places", text = "Thunderbrew Distillery, in Kharanos.\nBrewnall Village, where the Barleybrews live." },
    { heading = "Facts", text = "Two families of brewers cannot stand each other.\nMarleth sends a traveller to swap a barrel of Thunder Ale for one of hers.\nJarven is under strict orders not to touch the ale.\nIf someone brings him a mug of it he leaves his post to drink." },
    { heading = "If asked...", text = "Was he punished? \"They gave him the night shift. In the same cellar.\"\nWhich ale is better? \"I am in Dun Morogh next week. I like them both.\"\nDid you do it? \"I was asked to bring a dwarf a drink. Since when is that a crime?\"" },
    { heading = "Sources", text = "Jarven Thunderbrew - https://warcraft.wiki.gg/wiki/Jarven_Thunderbrew\nMarleth Barleybrew - https://warcraft.wiki.gg/wiki/Marleth_Barleybrew\nBitter Rivals - https://warcraft.wiki.gg/wiki/Bitter_Rivals\nDistracting Jarven - https://warcraft.wiki.gg/wiki/Distracting_Jarven\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You are the judge, the guard and the witness. Turn your head each time you change." },
        { kind = "emote", text = "knocks three times on a log, and clears their throat." },
        { kind = "say", text = "Silence in the court! We are here in the matter of one barrel. It was in the cellar on Monday. On Tuesday there was another barrel in its place, and people were sick." },
        { kind = "say", text = "Jarven Thunderbrew! Was the door locked? It was, my lord. Did you have an axe? A big one, my lord. Then how, in the name of the mountain?" },
        { kind = "emote", text = "takes off an invisible helmet, and turns it round in their hands." },
        { kind = "say", text = "Well, my lord, it is dark down there. And it is quiet. And there are two hundred barrels of the finest ale in the world, and me. And I am not to touch it.", variants = {
          Dwarf = "Well, my lord, it is dark down there. And there are two hundred barrels of Thunder Ale, and me, and I am not to touch it. I ask every dwarf in this court to think about that.",
        } },
        { kind = "say", text = "Eleven years, my lord. You can hear it, you know. It breathes." },
        { kind = "note", text = "Let the judge be a little moved. He tries to hide it." },
        { kind = "say", text = "Go on, said the judge. And then a stranger came down the steps, my lord, with a mug. And said: you look thirsty." },
        { kind = "say", text = "And what did you say? I said: halt. And then? And then I said: is that for me?" },
        { kind = "anim", token = "CRY" },
        { kind = "say", text = "Nobody had ever asked me before, my lord. In eleven years. They come down, and they take a barrel, and they go up, and I hear them singing." },
        { kind = "say", text = "So I took it round behind the stairs, to drink it properly. You do not gulp a thing like that. You have a talk with it. I may have closed my eyes." },
        { kind = "say", text = "And how long were they closed? I could not say, my lord. When I opened them I was in love with everybody, and there was a barrel that smelled of feet." },
        { kind = "note", text = "Now the judge leans forward. He is wondering about something else." },
        { kind = "say", text = "And this mug, said the judge. The thing that you were bribed with. Where did the villain get it? And there was a silence in that court." },
        { kind = "say", text = "From upstairs, my lord. At our own bar. She paid for it. Four coppers." },
        { kind = "say", text = "So let me see, said the judge. She bought our ale, at our price. She gave it to our guard. And with that she stole our ale. The judge took off his glasses." },
        { kind = "say", text = "Case dismissed! He has suffered enough! And would somebody, for pity's sake, bring that poor man a drink?" },
      },
    },
  },
})
