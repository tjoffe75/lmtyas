local _, ns = ...

-- Bundled lore retelling: Pamela Redpath and Darrowshire (Eastern Plaguelands). Original wording;
-- facts from the cited warcraft.wiki.gg pages. Draft for owner review.
ns.Story.Register({
  id = "b:darrowshire",
  schema = 1,
  rev = 1,
  title = "The Doll of Darrowshire",
  start = "main",
  meta = {
    author = "tjoffe75",
    lang = "en",
    summary = "In a ruined village a little girl is still waiting for her father. She does not know why he is late.",
    zones = { "Eastern Plaguelands", "Western Plaguelands" },
    faction = "Neutral",
    tone = "eerie",
    tags = { "ghost", "child", "plague", "family", "lordaeron" },
    suits = { "Human", "Scourge", "Alliance", "Horde" },
  },
  background = {
    { heading = "Names", text = "Pamela Redpath, a little girl, now a ghost.\nCaptain Joseph Redpath, her father, who led the militia.\nDavil Crokford, a paladin born in the village.\nHorgus, a lord of ghouls.\nMarduk, a death knight.\nMarlene, Pamela's aunt, and Carlin, her uncle." },
    { heading = "Places", text = "Darrowshire, a ruined village in the south of the Eastern Plaguelands.\nSorrow Hill, over in the western half of the Plaguelands, where Marlene's ghost waited." },
    { heading = "Facts", text = "Darrowshire was cut off when the Scourge overran Lordaeron.\nSoldiers, militia and paladins defended it, and at first they won.\nCrokford killed Horgus and died of his wounds.\nMarduk tore out Redpath's spirit and turned it against the village.\nNobody in the village was spared.\nPamela's ghost sends travellers to look for a doll, which is in pieces.\nSome tell of travellers who fought the battle again, among ghosts, to free her father." },
    { heading = "If asked...", text = "Does she know that she is dead? \"I did not have the heart to ask. Would you?\"\nWas it her father's fault? \"No. It was done to him.\"\nIs the ending true? \"I was told so by someone who was crying. I believed them.\"\nCan I visit her? \"Yes. Bring the doll.\"" },
    { heading = "Sources", text = "Pamela Redpath - https://warcraft.wiki.gg/wiki/Pamela_Redpath\nDarrowshire - https://warcraft.wiki.gg/wiki/Darrowshire\nBattle of Darrowshire - https://warcraft.wiki.gg/wiki/Battle_of_Darrowshire\nJoseph Redpath - https://warcraft.wiki.gg/wiki/Joseph_Redpath\nDavil Lightfire - https://warcraft.wiki.gg/wiki/Davil_Lightfire\nRetold in original words for lmtyas by tjoffe75." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "This one is about a child who died. Check that your listeners are fine with that before you start." },
        { kind = "emote", text = "takes out an old rag doll and sits it down facing the fire." },
        { kind = "say", text = "She can listen too. This one is hers." },
        { kind = "say", text = "Far in the east of the Plaguelands there is a village where nobody lives. If you walk through it, somebody will say hello.", variants = {
          Scourge = "Far in the east of the Plaguelands there is a village where nobody lives. Even my kind walk past it quickly. If you do not, somebody will say hello.",
        } },
        { kind = "say", text = "She is about so high. She is polite. And you can see the wall behind her when she talks." },
        { kind = "emote", text = "holds out a flat hand, not very far above the ground." },
        { kind = "say", text = "Her name is Pamela, and she wants to know if you have seen her doll. She would look herself, but she is not allowed to go far." },
        { kind = "say", text = "Her father told her to wait in the house, you see. So she is waiting." },
        { kind = "note", text = "Leave a long pause here." },
        { kind = "say", text = "The village was called Darrowshire. When the dead came to Lordaeron, it was cut off, and nobody was coming to help.", variants = {
          Human = "The village was called Darrowshire. Farmers, mostly, people like mine. When the dead came to Lordaeron, nobody was coming to help.",
        } },
        { kind = "say", text = "So they helped themselves. Farmers and soldiers stood in one line, and Pamela's father, Captain Redpath, stood in front of it." },
        { kind = "say", text = "And here is a thing people forget. They were winning." },
        { kind = "say", text = "They threw the dead back once, and then again. A paladin from the village fought the lord of the ghouls and killed him." },
        { kind = "say", text = "It cost the paladin his life. But the line held, and the captain shouted, and they shouted back." },
        { kind = "emote", text = "moves the doll a little closer to the warmth." },
        { kind = "say", text = "Then a death knight rode up to the captain. He did not bother with a sword. He took hold of the man's soul, and he pulled." },
        { kind = "say", text = "What stood there afterwards had the captain's face. It turned round, towards the houses. And the others turned with it." },
        { kind = "note", text = "Do not describe what happened. Stop there, and let them understand." },
        { kind = "say", text = "I will not tell you the rest. Pamela does not know it, and she is listening." },
        { kind = "say", text = "She only knows that it was very loud, and then it was quiet, and that he is late." },
        { kind = "emote", text = "smooths the doll's hair with a thumb." },
        { kind = "say", text = "The doll was in pieces. An arm in one house, the head in another. A traveller spent a whole day looking for a bit of rag." },
        { kind = "say", text = "I asked why, with all the horrors of that land waiting outside. And I was told: because she asked nicely." },
        { kind = "say", text = "There is more. They say some travellers went back to that field and called the battle up again, ghosts and all." },
        { kind = "say", text = "They stood in the line beside the farmers. And this time, when the captain fell to the dark, somebody was there to set him free." },
        { kind = "say", text = "And a man came walking up to a house in Darrowshire, with no weapon in his hand, and he called a name." },
        { kind = "emote", text = "looks at the doll for a moment, and smiles." },
        { kind = "say", text = "I was not there. I cannot swear to it. But I know which ending I tell, and I tell it every time." },
        { kind = "say", text = "If somebody is waiting for you tonight, friends, do not be late." },
        { kind = "anim", token = "BOW" },
      },
    },
  },
})
