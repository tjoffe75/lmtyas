local _, ns = ...

-- Bundled lore retelling: Razorfen Kraul (The Barrens). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:agamaggan",
  schema = 1,
  rev = 1,
  title = "Do Not Lean on the Thorns",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "The thorns in the south of the Barrens are somebody. He ran straight at the demons, so that small things might live.",
    zones = { "The Barrens", "Razorfen Kraul" },
    faction = "Horde",
    tone = "mythic",
    tags = { "quilboar", "agamaggan", "demigod", "tauren", "dungeon", "short" },
    suits = { "Tauren", "NightElf", "Horde" },
  },
  background = {
    { heading = "Names", text = "Agamaggan, the great boar, one of the old wild gods.\nThe quilboar, who call him their father.\nCharlga Razorflank, the crone who rules the Kraul." },
    { heading = "Places", text = "Razorfen Kraul, a city of giant thorns in the south of the Barrens." },
    { heading = "Facts", text = "Agamaggan fought the Burning Legion ten thousand years ago, with the other wild gods, and killed thousands.\nHe fell, but it let others reach the Well of Eternity, and the world was saved.\nThorns are said to have grown where his blood fell. The largest thicket is the Razorfen, which the quilboar hold to be his body.\nCharlga tells her people that he can be brought back with blood.\nShe is thought to have dealings with agents of the Scourge." },
    { heading = "If asked...", text = "Is it true that the thorns bleed? \"There is something red that drips in there. I have not tasted it.\"\nCan he come back? \"Not that way. He would not know his own children.\"\nDo the quilboar hate us? \"They were taught to. It is an old lesson, on both sides.\"" },
    { heading = "Sources", text = "Agamaggan - https://warcraft.wiki.gg/wiki/Agamaggan\nRazorfen Kraul - https://warcraft.wiki.gg/wiki/Razorfen_Kraul\nCharlga Razorflank - https://warcraft.wiki.gg/wiki/Charlga_Razorflank\nQuilboar - https://warcraft.wiki.gg/wiki/Quilboar\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Tell it as an elder would, without hurry. The first line should sound like plain good advice." },
        { kind = "say", text = "Do not lean on the thorns, down there in the south. I mean it kindly. They are somebody." },
        { kind = "say", text = "Long ago, when the demons first came into the world, the old wild gods went out to meet them. There was a stag. There was a bear. And there was a boar as big as a hill." },
        { kind = "say", text = "Agamaggan was his name. He was not the wise one. When the others made plans, he looked at the enemy and scraped at the ground." },
        { kind = "say", text = "And when the day came he did the one thing he knew. He ran straight at them." },
        { kind = "emote", text = "lowers their head, and scrapes one foot along the ground." },
        { kind = "say", text = "He broke them by the hundred, and then by the thousand. They hung on him like dogs, and he went on running. He shook himself, and thorns flew from his back like rain." },
        { kind = "say", text = "He ran so far in among them that there was a road behind him. Others took that road, and because of it the world was saved. The songs are mostly about those others." },
        { kind = "say", text = "But there were always more demons. At last he went down, first on his knees and then on his side. And the ground jumped, as far away as here." },
        { kind = "note", text = "Slowly. Look at your own hand, and close it." },
        { kind = "say", text = "His blood ran out over the land. And wherever it fell, thorns came up, as high as towers. They grew up around him and closed, like a hand." },
        { kind = "say", text = "And in under the thorns crept the small ones. The quilboar. His children, they say. They went in beneath his ribs, where nobody could reach them. He was dead, and he still kept them safe." },
        { kind = "say", text = "The tauren have fought the quilboar for as long as they have had stories. But even they will say it: that was a good father.", variants = {
          Tauren = "My people have fought the quilboar for as long as we have had stories. But I will say it, here by the fire: that was a good father.",
        } },
        { kind = "say", text = "And now there is an old crone in there, Charlga Razorflank. She tells them that he can live again. He only needs blood, she says. Other people's. So they come out at night with knives." },
        { kind = "say", text = "There are those who have seen guests go in to her. Pale ones, who smell of graves. I do not think he would have liked them." },
        { kind = "say", text = "He ran at the demons so that small things might live. Somebody ought to tell his children. They will not listen to you. You will have to go in with a sword, like everyone before you." },
        { kind = "say", text = "But mind how you walk. You will be walking in under his ribs. And if you cut a thorn, and it bleeds, then say that you are sorry." },
      },
    },
  },
})
