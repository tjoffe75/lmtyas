local _, ns = ...

-- Bundled lore retelling: the return of Prince Arthas and the death of King Terenas (Tirisfal
-- Glades). Original wording; facts from the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:empty_hall",
  schema = 1,
  rev = 2,
  title = "Listen in the Empty Hall",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "In the ruins above the Undercity the last good hour of Lordaeron is still going on. You can hear it, if you stand still.",
    zones = { "Tirisfal Glades", "Undercity", "Ruins of Lordaeron" },
    faction = "Neutral",
    tone = "tragic",
    tags = { "lordaeron", "arthas", "terenas", "ghosts", "king" },
    suits = { "Scourge", "Human" },
  },
  background = {
    { heading = "Names", text = "Terenas Menethil, the last true king of Lordaeron.\nArthas, his son, a prince and once a paladin.\nUther the Lightbringer, who trained the prince.\nFrostmourne, the runeblade he brought home.\nThe guide who shows people round, invented for the tale." },
    { heading = "Places", text = "The Ruins of Lordaeron, in Tirisfal Glades.\nThe throne room, still standing.\nThe Undercity, the Forsaken city below.\nNorthrend, where the prince had gone to end the plague." },
    { heading = "Facts", text = "Terenas had reigned for fifty years.\nArthas sailed to Northrend after the undead. For months there was no word of him.\nThe Scourge drew back from Lordaeron, so the city believed that he had won.\nHe was welcomed with a festival. He knelt before the throne, rose, and killed his father.\nWhispers, bells and cheers can still be heard in the ruins." },
    { heading = "If asked...", text = "Can anyone hear them? \"Anyone who stands still. It's the standing still they find hard.\"\nDid the king know? \"I've heard it more times than I can count. He sounds pleased.\"\nWhere does he lie? \"They kept him in an urn. I'd rather not say what his son did with it, it isn't on the tour.\"" },
    { heading = "Sources", text = "Terenas Menethil II - https://warcraft.wiki.gg/wiki/Terenas_Menethil_II\nRuins of Lordaeron - https://warcraft.wiki.gg/wiki/Ruins_of_Lordaeron\nArthas Menethil - https://warcraft.wiki.gg/wiki/Arthas_Menethil\nUndercity - https://warcraft.wiki.gg/wiki/Undercity\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You show visitors round the ruins, and you have done it many times. Bright and practised, until the throne room." },
        { kind = "emote", text = "claps their hands twice, softly." },
        { kind = "say", text = "If you'll all come in out of the wind. Mind your heads. Welcome to Lordaeron. It's a short tour, and I'll ask you not to touch anything, or lean.", variants = {
          Scourge = "If you'll all come in out of the wind. Mind your heads. Welcome to Lordaeron, or as we call it, upstairs. It's a short tour, and I'll ask you not to touch anything, or lean.",
        } },
        { kind = "say", text = "Most people go through here at a run. The lifts to the Undercity are round the back, and they've got shopping. They miss the best part. Stand on this stone here, would you, and hold your breath." },
        { kind = "note", text = "Hold it with them. Let the fire be the only sound." },
        { kind = "say", text = "There. Did you get it? That's bells. It's faint, I know. You'll be wondering which tower, and the answer is that there hasn't been a bell in any of them for years." },
        { kind = "say", text = "The next bit's the crowd. It comes in under the bells. You can hear that they're cheering, and there'll be a woman laughing, just by your left ear." },
        { kind = "say", text = "That's the day the prince came home. Arthas. I'll give you some background while it warms up." },
        { kind = "say", text = "There'd been a plague, and the dead had got up and walked. The prince went after it by ship, up to Northrend, into the ice. They'd had no letter from him for months." },
        { kind = "say", text = "Then the dead went away. Every village sent in to say the same, they'd woken up and the road was empty. What would you have thought? They got the flags out." },
        { kind = "emote", text = "walks a few steps, and beckons the others after them." },
        { kind = "say", text = "This is the courtyard. Keep your voices down and you'll hear them talking as he goes by. They're saying he's lost weight. They're saying, what's he done to his hair?" },
        { kind = "say", text = "Somebody always says he smiled at her. Then there's another voice, that says no, he didn't." },
        { kind = "say", text = "Through here. It's a big door, it does that. This is the throne room, and that's the throne. King Terenas had been sitting in it for fifty years." },
        { kind = "emote", text = "stops being brisk." },
        { kind = "say", text = "I used to do this part with the sword. I had a stick. I've left it at home, these last few years." },
        { kind = "say", text = "He was glad, that's all. He was an old man and his boy was alive. I don't suppose he looked at what the boy was carrying." },
        { kind = "note", text = "Quietly. Nothing here has to be loud." },
        { kind = "say", text = "Arthas knelt down, just there, where you're standing. No, you're all right. Then he got up again, and he went up the steps." },
        { kind = "say", text = "You'll hear that as well, if you stay. I generally find I've something to see to in the corridor." },
        { kind = "emote", text = "looks at the floor for a moment, and then up, bright again." },
        { kind = "say", text = "The kingdom went the same week, near enough. And that's the end of the tour." },
        { kind = "say", text = "People ask me if it ever stops. It starts again in about a quarter of an hour. It goes right back to the bells. It hasn't been told.", variants = {
          Human = "People ask me if it ever stops. It starts again in about a quarter of an hour, right back at the bells. My family were in that crowd. I like to be here for the beginning of it.",
        } },
        { kind = "say", text = "Way out's on your right. You can wait for the bells again, if you'd like to. A lot of people do. I'm not in a rush." },
      },
    },
  },
})
