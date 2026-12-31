local _, ns = ...

-- Bundled lore retelling: the Drowned City (Stranglethorn Vale). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:minloth",
  schema = 1,
  rev = 3,
  title = "The Man Who Hurt the Sea",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "A troll city stood on this shore, and its master could tell the water what to do. Then the owner of the water noticed.",
    zones = { "Stranglethorn Vale", "The Drowned City" },
    faction = "Neutral",
    tone = "mythic",
    tags = { "troll", "gurubashi", "sea", "kraken", "dungeon", "short" },
    suits = { "Troll", "Horde" },
  },
  background = {
    { heading = "Names", text = "Min'loth, a witch doctor of the Gurubashi.\nNeptulon, the lord of the tides.\nThe krakens, who serve him.\nThe diver who tells it, the trick with the fish and the old troll who reads the stone and the bubbles that stop are invented for the tale." },
    { heading = "Places", text = "I'lalai, Min'loth's city, on the coast of Stranglethorn. It is called the Drowned City now, and lies in the sea west of Grom'gol.\nZul'Kunda, a ruin in the north of Stranglethorn." },
    { heading = "Facts", text = "I'lalai belonged to the Gurubashi Empire, and Min'loth worked his rites there.\nHis magic of the water, or the plans behind it, made Neptulon angry.\nNeptulon sent the krakens. Min'loth wounded them, as no mortal had done for ages.\nThey sent the sea over the city. Before it fell he spoke to his pupils, and his words were cut in stone.\nElsewhere the water drew back. Over I'lalai it stayed." },
    { heading = "If asked...", text = "What were his last words? \"They're on the rubbing. The man who read it won't say, and I've stopped asking.\"\nIs there anyone left down there? \"The fish all went. I didn't stay to see what for.\"\nWhat was he trying to do? \"Carry on. He'd moved the sea about for years and it'd never minded.\"" },
    { heading = "Sources", text = "I'lalai - https://warcraft.wiki.gg/wiki/I'lalai\nMin'loth - https://warcraft.wiki.gg/wiki/Min'loth\nDrowned City - https://warcraft.wiki.gg/wiki/Drowned_City\nThe Third Troll Legend - https://warcraft.wiki.gg/wiki/The_Third_Troll_Legend\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You dive for salvage, and you talk the way you breathe: short, then long. Best told within sight of water." },
        { kind = "emote", text = "breathes in, holds it for longer than is comfortable, and lets it out through the nose." },
        { kind = "say", text = "Two minutes. I used to have three." },
        { kind = "say", text = "I dive. Wrecks, anchors, whatever people have dropped. West of Grom'gol it's flat and clear and there's nothing on the chart. I went down after a lost chain. I landed on a roof." },
        { kind = "say", text = "It's a city. I'lalai. It was a Gurubashi place when they had the whole jungle, and it stood on dry land. I've been in the front doors. I've sat on the steps.", variants = {
          Troll = "It's a city. I'lalai. It was ours, it was a Gurubashi place when we had the whole jungle, and it stood on dry land. I've been in the front doors. I sat on the steps and I felt that I ought to have wiped my feet.",
        } },
        { kind = "say", text = "There was a witch doctor ran it, name of Min'loth, and he could do things with water. He'd pick up the bay in the morning. All of it. He'd have a look at the fish and put it down again. They used to bring the children." },
        { kind = "say", text = "I've worked in water my whole life. You don't do that. It isn't yours. You ask, you go in, you get out." },
        { kind = "emote", text = "holds up one finger, and listens." },
        { kind = "say", text = "It belongs to Neptulon. He's down where it's black. He noticed somebody was moving his things about." },
        { kind = "say", text = "He didn't come up himself. He sent the krakens." },
        { kind = "note", text = "Look out over the water, or where it would be. Then up." },
        { kind = "say", text = "You know a wave. A wave's got a front and a back. They were up on the walls, the whole town, and they saw the sea stand up, and it hadn't got a back." },
        { kind = "emote", text = "raises both arms slowly, as high as they will go." },
        { kind = "say", text = "He walked down the beach. There wasn't anybody with him. I've seen that beach, I have swum along it. It's about two hundred steps. You'd have plenty of time on the way to change your mind." },
        { kind = "say", text = "He threw everything he had at them, and he hurt them. Krakens! There's marks on the rock down there that I can't account for. It had been an age of the world since anything had made them bleed." },
        { kind = "say", text = "Everybody on that wall breathed in. Do it with me. Go on. In! And hold it." },
        { kind = "note", text = "Hold your own breath for as long as you can, and say the next line on what is left of it." },
        { kind = "say", text = "That's the bit I always think about when I'm down there. They thought he'd done it." },
        { kind = "emote", text = "lets the breath go, all at once." },
        { kind = "say", text = "You can let go now. They didn't get to." },
        { kind = "say", text = "He had nothing left. He turned round. He had some pupils with him up at the top of the beach, and he had time to say one thing to them, and then it came down." },
        { kind = "say", text = "The pupils got away, or one did, because somebody carved it. It's on a stone up in Zul'Kunda. I made a rubbing. I showed it to an old troll who can read that sort of thing. He read it twice. He gave me back my paper and went off and sat on his own.", variants = {
          Troll = "The pupils got away, or one did, because somebody carved it. It's on a stone up in Zul'Kunda. I can read it. I went up there on purpose. You'll have to forgive me, I'm not going to say it this close to the water.",
        } },
        { kind = "say", text = "The water went back, after. It went back everywhere else. You can see the old line on the cliffs. It never went off the city. I've had my hand flat on that roof, and you'd swear there was something leaning on the other side of the sea." },
        { kind = "say", text = "I don't go now. It's not the depth. I was on those steps one time, and I had about a minute left, and the fish all went." },
        { kind = "emote", text = "looks at the water for a moment, and moves their feet a little further from it." },
        { kind = "say", text = "I looked up. My bubbles were on their way to the top, like they always are. And about halfway, they stopped. All of them. Something had picked them up to have a look." },
      },
    },
  },
})
