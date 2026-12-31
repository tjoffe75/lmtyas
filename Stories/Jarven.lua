local _, ns = ...

-- Bundled lore retelling: Jarven Thunderbrew and the stolen barrel (Dun Morogh). Original
-- wording; facts from the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:jarven",
  schema = 1,
  rev = 2,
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
    { heading = "Names", text = "Jarven Thunderbrew, who guards the cellar.\nMarleth Barleybrew, a rival brewer.\nThe judge, the clerk and the trial itself, invented for the tale." },
    { heading = "Places", text = "Thunderbrew Distillery, in Kharanos.\nBrewnall Village, where the Barleybrews live." },
    { heading = "Facts", text = "Two families of brewers cannot stand each other.\nMarleth sends a traveller to swap a barrel of Thunder Ale for one of hers.\nJarven is under strict orders not to touch the ale.\nIf someone brings him a mug of it he leaves his post to drink." },
    { heading = "If asked...", text = "Was he punished? \"It says \"night shift\". Then it says \"same cellar\".\"\nWhich ale is better? \"I'm to record that the jury was split.\"\nDid you do it? \"I'm the clerk. Strike that question out. I was only carrying a mug.\"" },
    { heading = "Sources", text = "Jarven Thunderbrew - https://warcraft.wiki.gg/wiki/Jarven_Thunderbrew\nMarleth Barleybrew - https://warcraft.wiki.gg/wiki/Marleth_Barleybrew\nBitter Rivals - https://warcraft.wiki.gg/wiki/Bitter_Rivals\nDistracting Jarven - https://warcraft.wiki.gg/wiki/Distracting_Jarven\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You are the clerk, reading the trial aloud from the record. Do the voices. Turn your head each time somebody else speaks." },
        { kind = "emote", text = "knocks three times on a log, unrolls a long paper, and clears their throat." },
        { kind = "say", text = "\"The Crown against Jarven Thunderbrew, guard. Kharanos, a Wednesday.\" I took this down myself. I've left the noises in." },
        { kind = "say", text = "\"It is said that on Monday there was a barrel of Thunder Ale in the cellar. On Tuesday there was a different barrel, and eleven people were ill. How does he plead?\" There's a note here. \"Prisoner is looking at the judge's mug.\"" },
        { kind = "say", text = "\"Was the door locked?\" \"It was, my lord.\" \"Had you an axe?\" \"I'd a big one, my lord.\" \"Then what in the name of the mountain happened?\"" },
        { kind = "emote", text = "takes off an invisible helmet, and turns it round in their hands." },
        { kind = "say", text = "\"Well, my lord, it's dark down there. It's quiet. There's two hundred barrels of the best ale in the world, and there's me, and I'm not to touch it.\"", variants = {
          Dwarf = "\"Well, my lord, it's dark down there. There's two hundred barrels of Thunder Ale, and there's me, and I'm not to touch it.\" The jury were all dwarves. I've written \"groaning\".",
        } },
        { kind = "say", text = "\"How long have you been at this post?\" \"Eleven years, my lord. You can hear it, you know. It breathes.\"" },
        { kind = "note", text = "Let the judge be a little moved. He tries to hide it." },
        { kind = "say", text = "\"Go on,\" said the judge. \"Somebody came down the steps with a mug, my lord. She said I looked thirsty.\"" },
        { kind = "say", text = "\"What did you say to that?\" \"I said halt, my lord.\" \"Good. What next?\" \"I said, is that for me?\"" },
        { kind = "anim", token = "CRY" },
        { kind = "say", text = "There was a delay there while he found a handkerchief." },
        { kind = "say", text = "\"I'd never been asked, my lord. Eleven years! They come down, they fetch one up, and I can hear them singing through the floor.\"" },
        { kind = "say", text = "\"I took it in behind the stairs. You can't just swallow a thing like that. You've to sit down with it. I may have shut my eyes.\"" },
        { kind = "say", text = "\"For how long?\" \"I couldn't say, my lord. When I opened them I loved everybody, and there was a barrel there that smelled of feet.\"" },
        { kind = "note", text = "Now the judge leans forward. He is wondering about something else." },
        { kind = "say", text = "\"This mug,\" said the judge. \"The one you were bribed with. Where did she get it?\" I've put \"Silence, one minute.\" I had the sand glass by me." },
        { kind = "say", text = "\"From upstairs, my lord. At our own bar. She paid. It was four coppers.\"" },
        { kind = "say", text = "\"Let me understand this. She bought our ale. She paid what we asked. She gave it to our guard. That was how she stole our ale?\" \"My lord puts it better than I could.\" Here the judge took off his spectacles." },
        { kind = "emote", text = "takes off a pair of spectacles that are not there, and rubs the bridge of the nose." },
        { kind = "say", text = "\"Case dismissed! The man's suffered enough! Will somebody get him a drink!\"" },
        { kind = "say", text = "That's the end of the proceedings. It's signed. It's got a ring on it from the bottom of a mug, and I'm fairly sure that's the judge's." },
        { kind = "emote", text = "rolls up the paper, and holds it well away from the beer." },
        { kind = "say", text = "They gave him his post back. It's nights now." },
      },
    },
  },
})
