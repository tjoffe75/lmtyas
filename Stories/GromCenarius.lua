local _, ns = ...

-- Bundled lore retelling: Grom Hellscream and Cenarius (Ashenvale), told from two sides.
-- Original wording; facts from the cited warcraft.wiki.gg pages. Draft for owner review (04-08).
ns.Story.Register({
  id = "b:grom_cenarius",
  schema = 1,
  rev = 1,
  title = "Blood in Ashenvale",
  start = "main",
  meta = {
    author = "tjoffe75",
    lang = "en",
    summary = "Axes in an old forest, a demigod's anger and a tainted fountain. Told as the orcs tell it, or as the night elves do.",
    zones = { "Ashenvale" },
    faction = "Neutral",
    tone = "tragic",
    tags = { "orc", "demigod", "warsong", "forest" },
    suits = { "Orc", "Horde", "NightElf", "Alliance" },
  },
  background = {
    { heading = "Names", text = "Grom Hellscream, who led the Warsong.\nCenarius, a demigod of the wild, a keeper of the forest.\nMannoroth, a pit lord of the Burning Legion.\nThrall, who led the orcs across the sea and urged caution.\nThe night elves, who guard Ashenvale." },
    { heading = "Places", text = "Ashenvale, the great forest of Kalimdor.\nA fountain whose place the tales do not name." },
    { heading = "Facts", text = "After the orcs landed in Kalimdor, the Warsong clan cut timber in Ashenvale.\nNight elves who objected were driven off.\nCenarius, thinking them scouts of the Legion, struck back with treants and night elves.\nThe clan drank from a fountain tainted by Mannoroth's blood.\nThrall had warned them against it.\nThe taint stirred their old rage, and they killed Cenarius.\nThe night elves hardened against the Horde." },
    { heading = "If asked...", text = "Where is the fountain? \"No one tells it, and I will not make it up.\"\nWas Grom a villain? \"A proud man who drank at the wrong well.\"\nWas Cenarius wrong? \"He guarded a forest he thought was under siege.\"\nWhat came after? \"Anger, on both sides, for a long time.\"" },
    { heading = "Sources", text = "Cenarius - https://warcraft.wiki.gg/wiki/Cenarius\nGrommash Hellscream - https://warcraft.wiki.gg/wiki/Grommash_Hellscream\nMannoroth - https://warcraft.wiki.gg/wiki/Mannoroth\nWarsong clan - https://warcraft.wiki.gg/wiki/Warsong_clan\nAshenvale - https://warcraft.wiki.gg/wiki/Ashenvale\nRetold in original words for lmtyas by tjoffe75." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Be fair to both sides. This is a sad tale, not a battle cry. Keep the harm off stage." },
        { kind = "emote", text = "rests a hand on a log beside the fire, as if it were an old tree." },
        { kind = "say", text = "Friends, this is a tale of a forest, and two proud peoples who met in it on the worst possible terms." },
        { kind = "say", text = "I have heard it from both sides of the fire, and they do not agree on every word.", variants = {
          Orc = "An orc elder told me this at a Warsong camp, and he did not tell it to flatter his own clan.",
          NightElf = "A sentinel in Ashenvale told me this one, and her eyes still go to the treeline when she tells it.",
        } },
        { kind = "say", text = "Ashenvale is old, and very green, and the night elves tend it as they would tend a sleeping child." },
        { kind = "anim", token = "POINT" },
        { kind = "say", text = "Then the orcs came across the sea to Kalimdor, with Thrall to lead them and a new land to settle." },
        { kind = "say", text = "Among them was Grom Hellscream, a loud man who led the Warsong, and he needed wood for his people.", variants = {
          Horde = "Every Horde camp I have sat in knows the name Grom, and the clan stories get bigger every night.",
          Alliance = "A Stormwind captain told me Grom was only a man in need of lumber. I did not argue.",
        } },
        { kind = "say", text = "The Warsong axes bit into Ashenvale, and the forest, they say, did not take it quietly." },
        { kind = "say", text = "Now, who spoke first, and who struck first? That depends on whom you ask." },
      },
      choice = {
        prompt = "Whose telling first?",
        options = {
          { label = "As the orcs tell it", target = "orcs" },
          { label = "As the night elves tell it", target = "elves" },
        },
      },
    },
    orcs = {
      lines = {
        { kind = "say", text = "The orcs say they were new to the land and in need. The clan had children to shelter and fires to feed." },
        { kind = "say", text = "They say they did not know the forest was sacred, and that no one stopped to tell them." },
        { kind = "say", text = "Those who objected, so the orcs remember, were driven off, but they say the first anger came from the trees." },
        { kind = "emote", text = "shrugs slowly, palms open." },
        { kind = "say", text = "Then came Cenarius with treants and night elves, and the Warsong were hard pressed." },
        { kind = "say", text = "He is a demigod, they say, and no axe-bearer on earth could stand before him alone." },
        { kind = "say", text = "Grom, they say, was proud, but he was not a coward, and he did not mean to lose his people." },
      },
      next = "fountain",
    },
    elves = {
      lines = {
        { kind = "say", text = "The night elves say Ashenvale was never empty land. It was kept, and it was loved, long before any orc arrived." },
        { kind = "say", text = "They say the first cuts were made with no word asked, and the forest felt each one." },
        { kind = "say", text = "When the elves objected, they were driven away, and that, they say, is where the grief began." },
        { kind = "emote", text = "looks down at their open hands." },
        { kind = "say", text = "Cenarius, who guards the forest, believed these strangers were scouts of the Burning Legion." },
        { kind = "say", text = "So he came with treants and the sentinels to put an end to it, and the clan was nearly broken." },
        { kind = "say", text = "He was not cruel, they say. He was afraid, and the forest was all he had to lose." },
      },
      next = "fountain",
    },
    fountain = {
      lines = {
        { kind = "say", text = "And this is where both tellers go quiet. For the Warsong were losing, and a fountain lay close by." },
        { kind = "say", text = "Trolls had found it, they say, and its water was tainted with the blood of a pit lord named Mannoroth." },
        { kind = "say", text = "Thrall had warned them not to drink from any such well. The tale says the clan drank anyway.", variants = {
          Orc = "My elder bowed his head here, and said that no warning in the world is loud enough for a hungry rage.",
          NightElf = "A sentinel told me she could not hate them for it, only mourn that no one stopped the cup.",
        } },
        { kind = "anim", token = "KNEEL" },
        { kind = "say", text = "The blood stirred something old, and the Warsong found their strength again, and their fury with it." },
        { kind = "say", text = "In that fury they brought down Cenarius, the demigod of the forest. The tellers agree on this, and sorrow at it." },
        { kind = "say", text = "I will not say where the fountain lies. No one I trust will say, and I will not invent it." },
        { kind = "emote", text = "is quiet for a moment." },
        { kind = "say", text = "Mannoroth then bound Grom's clan to him, and the night elves, who had lost a guardian, hardened toward the Horde." },
        { kind = "say", text = "That is the price, friends: a forest, a demigod, a clan in chains, and a long cold anger on both sides." },
        { kind = "say", text = "It is a sad tale. If you pass through Ashenvale tonight, walk gently, and thank the trees for being patient." },
        { kind = "anim", token = "BOW" },
      },
    },
  },
})
