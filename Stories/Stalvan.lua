local _, ns = ...

-- Bundled lore retelling: Stalvan Mistmantle (Duskwood). Original wording; facts from the
-- cited warcraft.wiki.gg pages. Draft for owner review (04-06).
ns.Story.Register({
  id = "b:stalvan",
  schema = 1,
  rev = 1,
  title = "The Ring of Manor Mistmantle",
  start = "main",
  meta = {
    author = "tjoffe75",
    lang = "en",
    summary = "A fortune-teller's warning, a dark manor on a hill and a tutor who lost himself to grief. Two tellings of one terrible night.",
    zones = { "Duskwood", "Westfall", "Elwynn Forest" },
    faction = "Alliance",
    tone = "eerie",
    tags = { "ghost", "mystery", "grudge", "undead" },
    suits = { "Human", "Alliance" },
  },
  background = {
    { heading = "Names", text = "Stalvan Mistmantle, a former tutor, now undead.\nMadame Eva, the fortune-teller of Darkshire.\nAlyssa, her granddaughter.\nMarshal Haggard, who keeps papers at Eastvale Logging Camp.\nTilloa, a girl in the tale, remembered by a single flower." },
    { heading = "Places", text = "Darkshire, the gloomy town of Duskwood.\nManor Mistmantle, north of Darkshire.\nThe Moonbrook schoolhouse in Westfall.\nThe Lion's Pride Inn in Goldshire.\nEastvale Logging Camp in Elwynn Forest." },
    { heading = "Facts", text = "Stalvan came from Silverpine Forest and later lived in Stormwind.\nHe taught at Moonbrook and tutored a family.\nA killing with an axe ended that life; the lore itself is unclear on the details.\nHe withdrew to the manor, was consumed by grief and anger, and became undead by unknown means.\nMadame Eva sensed her granddaughter was in danger and sent adventurers after him.\nPapers about him were left in Moonbrook, Goldshire, Stormwind and Eastvale.\nIn the quests his ring ends up with Madame Eva." },
    { heading = "If asked...", text = "Is Stalvan real? \"Real enough that Darkshire still locks its doors.\"\nWhat happened that night? \"Nobody agrees. That is why I tell two versions.\"\nWho is Madame Eva? \"A fortune-teller who reads the cards and trusts them.\"\nIs the manor still dark? \"So they say. I never went close.\"" },
    { heading = "Sources", text = "Stalvan Mistmantle - https://warcraft.wiki.gg/wiki/Stalvan_Mistmantle\nMadame Eva - https://warcraft.wiki.gg/wiki/Madame_Eva\nManor Mistmantle - https://warcraft.wiki.gg/wiki/Manor_Mistmantle\nThe Legend of Stalvan - https://warcraft.wiki.gg/wiki/The_Legend_of_Stalvan\nRetold in original words for lmtyas by tjoffe75." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Speak low and slow. Let the fire do some of the work." },
        { kind = "emote", text = "pokes the embers and lets the shadows grow." },
        { kind = "say", text = "Come closer, friends, and keep your backs to the fire. This tale belongs to the dark." },
        { kind = "say", text = "I heard it on the road south, from folk who would not say it after sundown.", variants = {
          Human = "My grandmother in Darkshire told me this, and she never said it after sundown.",
          Alliance = "A Stormwind carter told me this on the road, and he would not say it after sundown.",
          Horde = "A Forsaken traveller told me this in the Undercity, and she smiled as she did.",
        } },
        { kind = "say", text = "In Duskwood, where the trees lean in and the sun gives up early, there is a town called Darkshire." },
        { kind = "say", text = "In Darkshire lives Madame Eva, who reads the cards and has never once been told she was wrong." },
        { kind = "say", text = "One night the cards showed her something that frightened her. Her granddaughter was in danger." },
        { kind = "anim", token = "POINT" },
        { kind = "say", text = "The danger had a name. Stalvan Mistmantle, who keeps a house on the hill north of the town." },
        { kind = "say", text = "So she sent travellers out to follow his trail, and they came back with scraps of paper and bad dreams.", variants = {
          Scourge = "The dead of Darkshire say the trail still smells of old paper and colder grief.",
          Dwarf = "My kin say a dwarf would have gone straight up the hill and asked him politely to leave.",
        } },
        { kind = "emote", text = "lowers their voice almost to a whisper." },
        { kind = "say", text = "And here the tale splits, as such tales do, because nobody agrees on what happened to the man." },
      },
      choice = {
        prompt = "Which telling do you want tonight?",
        options = {
          { label = "The rumour from Moonbrook", target = "rumour" },
          { label = "The letters found at the manor", target = "letters" },
        },
      },
    },
    rumour = {
      lines = {
        { kind = "say", text = "In Moonbrook, they remember the schoolhouse and the quiet man who taught there." },
        { kind = "say", text = "He was polite and clever, they say, and he came from the cold woods of Silverpine." },
        { kind = "say", text = "He tutored a family on the side, and he was welcome in their house, for a time." },
        { kind = "say", text = "Then something went wrong. The Moonbrook folk will only say it was a terrible night, and an axe." },
        { kind = "emote", text = "stares into the flames for a moment." },
        { kind = "say", text = "Some say it was grief that broke him. Others say pride. I say nobody was there to see." },
        { kind = "say", text = "He left the village and shut himself inside his manor, and the dark settled in with him." },
      },
      next = "manor",
    },
    letters = {
      lines = {
        { kind = "say", text = "Others tell it from the papers. A letter never sent, left behind at the Lion's Pride Inn in Goldshire." },
        { kind = "say", text = "Pages of a journal, scattered like seeds from Stormwind to the logging camp at Eastvale." },
        { kind = "say", text = "Marshal Haggard kept a bundle of them, and he did not like to read them twice." },
        { kind = "say", text = "The writer says his tears outweigh the blood he spilled, and he asks you to believe him." },
        { kind = "emote", text = "shakes their head slowly." },
        { kind = "say", text = "Do you believe him? I do not know. Grief has a way of making liars of honest men." },
        { kind = "say", text = "But the letters agree on one thing: he went home to the manor, and he never left it alive." },
      },
      next = "manor",
    },
    manor = {
      lines = {
        { kind = "say", text = "Whichever telling you keep, they all arrive at the same gate, north of Darkshire." },
        { kind = "say", text = "The garden is rotten, the halls are full of things that used to be men, and the walls are cold." },
        { kind = "say", text = "Only one thing lives there, a single flower in the garden. They call it the Tear of Tilloa.", variants = {
          Human = "A woman in Darkshire told me the flower is still there, and nobody dares to pick it.",
          Alliance = "Stormwind scouts swear one flower still blooms there, and that none of them will pick it.",
        } },
        { kind = "anim", token = "KNEEL" },
        { kind = "say", text = "The travellers climbed that hill, and Stalvan did not come down to meet them kindly." },
        { kind = "say", text = "They say his ring went back to Madame Eva, and she held it a long time without a word." },
        { kind = "say", text = "She told them the cards had gone quiet. The danger was over, but the grief was not." },
        { kind = "emote", text = "lets the silence stand and watches the fire settle." },
        { kind = "say", text = "The manor still stands on its hill, and Darkshire locks its doors at night. Sleep well, friends." },
        { kind = "anim", token = "BOW" },
      },
    },
  },
})
