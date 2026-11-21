local _, ns = ...

-- Bundled lore retelling: Naralex and the Wailing Caverns (The Barrens). Original wording;
-- facts from the cited warcraft.wiki.gg pages. Draft for owner review (04-07).
ns.Story.Register({
  id = "b:naralex",
  schema = 1,
  rev = 1,
  title = "The Dreamer of the Wailing Caverns",
  start = "main",
  meta = {
    author = "tjoffe75",
    lang = "en",
    summary = "A druid who hoped to make the Barrens green, and the nightmare that answered him from beneath the howling caves.",
    zones = { "The Barrens" },
    faction = "Neutral",
    tone = "eerie",
    tags = { "druid", "nightmare", "caverns", "dream" },
    suits = { "NightElf", "Tauren", "Alliance", "Horde" },
  },
  background = {
    { heading = "Names", text = "Naralex, a night elf druid.\nHis disciples, many of whom were driven mad.\nThe Druids of the Fang, the fallen ones.\nThe Emerald Dream, a green realm beyond the waking world.\nThe Emerald Nightmare, its darker twin." },
    { heading = "Places", text = "The Barrens, a hot dry plain.\nThe Wailing Caverns, in the Northern Barrens south of the Crossroads.\nThe Lushwater Oasis, beside the caves." },
    { heading = "Facts", text = "Naralex hoped the Emerald Dream could bring the Barrens back to forest.\nHe linked himself to the Dream, and the Nightmare overwhelmed him.\nMost of his disciples went mad and took the name Druids of the Fang.\nHe sleeps in the caverns and cannot wake by himself.\nThe caves, the water and the beasts nearby were warped by the Nightmare.\nAdventurers of both factions go to help him." },
    { heading = "If asked...", text = "Why do they call it the Wailing Caverns? \"Wind and steam howl in the tunnels, and it sounds like crying.\"\nIs Naralex a villain? \"No. A hopeful man who reached too far.\"\nCan he be woken? \"The tale says people are trying.\"\nIs the oasis safe? \"The water is, I am told. The caves are not.\"" },
    { heading = "Sources", text = "Naralex - https://warcraft.wiki.gg/wiki/Naralex\nWailing Caverns - https://warcraft.wiki.gg/wiki/Wailing_Caverns\nDruids of the Fang - https://warcraft.wiki.gg/wiki/Druids_of_the_Fang\nEmerald Nightmare - https://warcraft.wiki.gg/wiki/Emerald_Nightmare\nRetold in original words for lmtyas by tjoffe75." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Let the tale breathe. Think of wind, and of someone asleep." },
        { kind = "emote", text = "cups a hand to an ear, as if listening to something far away." },
        { kind = "say", text = "Hush a moment, friends. Listen. In the Barrens, the ground itself is said to sigh." },
        { kind = "say", text = "I heard this one from a traveller on the Crossroads road, and she had it from a Tauren hunter." },
        { kind = "say", text = "South of the Crossroads there are caves where steam and wind howl so loud, folk call them the Wailing Caverns.", variants = {
          Tauren = "A Tauren hunter told me the Earth Mother is unhappy beneath those caves, and the wind speaks for her.",
          Horde = "A Horde scout at the Crossroads told me the wind in those caves sounds like crying.",
        } },
        { kind = "say", text = "Once the Barrens were not a plain of dust. Once, the old tales say, they were green and full of trees." },
        { kind = "anim", token = "POINT" },
        { kind = "say", text = "A night elf druid named Naralex wanted to bring them back, and he was not a greedy or a proud man." },
        { kind = "say", text = "He knew of the Emerald Dream, a green realm that sleeps beside ours, and he believed it could heal the land.", variants = {
          NightElf = "My own people dream deeply, and the Dream is no stranger to us. We should have known its shadow too.",
          Alliance = "A night elf in Darnassus told me no one should walk in the Dream without a guide.",
        } },
        { kind = "say", text = "So he gathered disciples, and they went down into the caverns to join the waters there to the Dream." },
        { kind = "emote", text = "lowers their voice." },
        { kind = "say", text = "They sat in the dark and began their rite, and something answered. Not the green, but its twin." },
        { kind = "say", text = "They call it the Emerald Nightmare, and it took hold of him before he could pull away." },
        { kind = "say", text = "Naralex fell into sleep and could not wake. Some say he is still dreaming this very night." },
        { kind = "say", text = "And what he dreamed, the caves began to show. The water went sour and the creatures grew strange." },
        { kind = "say", text = "Serpents and raptors in the tunnels, they say, turned odd and mean, as if wearing a bad dream on their backs." },
        { kind = "anim", token = "KNEEL" },
        { kind = "say", text = "His disciples fared worse. Most lost their minds, and the survivors took a new name, the Druids of the Fang." },
        { kind = "say", text = "They guard the caves still, they say, out of loyalty or fear, and they will not let travellers pass." },
        { kind = "say", text = "I am told that brave folk from both sides have gone down there, Alliance and Horde alike, to help him.", variants = {
          Horde = "Orcs and Tauren among them, I am told, and none of them are proud of what they found.",
          Alliance = "Some from Stormwind and Ironforge too, my friend said, and not all came back the same.",
        } },
        { kind = "say", text = "The tale is not finished, and no one can tell you how it ends. That is why I tell it quietly." },
        { kind = "emote", text = "looks at the fire for a long time." },
        { kind = "say", text = "He meant only to heal the land. That is the part that stays with me every time I pass the Barrens." },
        { kind = "say", text = "So if the wind in the Barrens sounds like singing tonight, remember the dreamer under the hill." },
        { kind = "say", text = "And hope with me that someone is kind enough, and brave enough, to wake him. Good night, friends." },
        { kind = "anim", token = "BOW" },
      },
    },
  },
})
