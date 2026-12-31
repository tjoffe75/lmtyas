local _, ns = ...

-- Bundled lore retelling: Naralex and the Wailing Caverns (The Barrens). Original wording;
-- facts from the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:naralex",
  schema = 1,
  rev = 2,
  title = "The Dreamer of the Wailing Caverns",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "A druid who hoped to make the Barrens green, and the nightmare that answered him from beneath the howling caves.",
    zones = { "The Barrens", "Wailing Caverns" },
    faction = "Neutral",
    tone = "eerie",
    tags = { "druid", "nightmare", "caverns", "dream" },
    suits = { "NightElf", "Tauren", "Alliance", "Horde" },
  },
  background = {
    { heading = "Names", text = "Naralex, a night elf druid.\nHis disciples, many of whom were driven mad.\nThe Druids of the Fang, the fallen ones.\nThe Emerald Dream, a green realm beyond the waking world.\nThe Emerald Nightmare, its darker twin.\nThe gardener who tells it, invented for the tale. So is the leaf in the jar." },
    { heading = "Places", text = "The Barrens, a hot dry plain.\nThe Wailing Caverns, in the Northern Barrens south of the Crossroads.\nThe Lushwater Oasis, beside the caves." },
    { heading = "Facts", text = "Naralex hoped the Emerald Dream could bring the Barrens back to forest.\nHe linked himself to the Dream, and the Nightmare overwhelmed him.\nMost of his disciples went mad and took the name Druids of the Fang.\nHe sleeps in the caverns and cannot wake by himself.\nThe caves, the water and the beasts nearby were warped by the Nightmare.\nAdventurers of both factions go to help him." },
    { heading = "If asked...", text = "Why do they call it the Wailing Caverns? \"Go and stand at the mouth of it. You'll see.\"\nIs Naralex a villain? \"No! He rushed it.\"\nCan he be woken? \"There's one down there who thinks so. Go and ask him.\"\nIs the oasis safe? \"The lilies are. I'd watch the turtles.\"" },
    { heading = "Sources", text = "Naralex - https://warcraft.wiki.gg/wiki/Naralex\nWailing Caverns - https://warcraft.wiki.gg/wiki/Wailing_Caverns\nDruids of the Fang - https://warcraft.wiki.gg/wiki/Druids_of_the_Fang\nEmerald Nightmare - https://warcraft.wiki.gg/wiki/Emerald_Nightmare\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You grow things for a living, and you have opinions. You are fond of him. You are also a bit cross with him." },
        { kind = "emote", text = "rubs some dirt between two fingers, and smells it." },
        { kind = "say", text = "I've had my hands in the ground in the Barrens. You couldn't grow a turnip in it." },
        { kind = "say", text = "There was a night elf called Naralex who thought you could. He didn't mean turnips, either. He wanted the whole of it green again, trees and all, the way it used to be.", variants = {
          NightElf = "There was one of ours, Naralex, who thought you could. He didn't mean turnips, either. He wanted the whole of it green again, trees and all, the way it used to be.",
        } },
        { kind = "say", text = "I'd have liked him. I know the sort, they talk to their seedlings. But you start with one bed! You put in some beans, and you see how they do." },
        { kind = "say", text = "He wanted a quicker way. There's a place the druids go when they sleep, the Emerald Dream, and it's all still growing in there as if we'd never come along and walked on it. He thought he could let a bit of it out." },
        { kind = "say", text = "He took his students to the caves south of the Crossroads, where there's water. The wind goes through there with a noise like a cow in labour. That's how they got the name, the Wailing Caverns.", variants = {
          Tauren = "He took his students to the caves south of the Crossroads, where there's water. The wind makes a dreadful noise in there. My aunts say it's the Earth Mother complaining about her back.",
        } },
        { kind = "say", text = "They sat down by the pool and he went to sleep. That was the plan. They'd keep watch, and he'd wake up, and it'd be spring." },
        { kind = "emote", text = "closes their eyes. After a moment one hand starts to twitch." },
        { kind = "say", text = "There's rot in the Dream. They call it the Nightmare. It's like any rot, it goes for whatever's soft, and he'd lain down and opened himself right up." },
        { kind = "say", text = "He hasn't woken. He's on a slab of rock down there, and I'm told he turns over sometimes." },
        { kind = "say", text = "Whatever he dreams gets into the water. There are raptors in there that are the wrong colour, and more snakes than you'd believe, and plants. I don't mind saying it was the plants that upset me." },
        { kind = "say", text = "I had a leaf off one. It kept trying to get out of the jar." },
        { kind = "note", text = "Give them time to look at your pockets." },
        { kind = "say", text = "The students got it worst, because they stayed with him. They'd promised to. Most of them have lost their minds. Druids of the Fang, they go by now, and they'll kill you if you try to wake him." },
        { kind = "say", text = "There's one who kept his head. He asks everyone who goes by for help. Orcs, dwarves, he's past caring." },
        { kind = "say", text = "People want me to say it was wicked, what Naralex did. It wasn't wicked. He was in a hurry. I've lost more plants to that than I ever have to frost." },
        { kind = "say", text = "You know the oasis up on top, by the caves? Palms and reeds and big fat lilies, right out there in the dust. Go and stand in it some time, it's like walking into somebody's washing." },
        { kind = "emote", text = "brushes the dirt off their hands." },
        { kind = "say", text = "That's him doing that, in his sleep. I only wish he'd started with beans." },
      },
    },
  },
})
