local _, ns = ...

-- Bundled lore retelling: the return of Prince Arthas and the death of King Terenas (Tirisfal
-- Glades). Original wording; facts from the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:empty_hall",
  schema = 1,
  rev = 1,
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
    { heading = "Names", text = "Terenas Menethil, the last true king of Lordaeron.\nArthas, his son, a prince and once a paladin.\nUther the Lightbringer, who trained the prince.\nFrostmourne, the runeblade he brought home.\nThe old guard, an invented figure of the tale." },
    { heading = "Places", text = "The Ruins of Lordaeron, in Tirisfal Glades.\nThe throne room, still standing.\nThe Undercity, the Forsaken city below.\nNorthrend, where the prince had gone to end the plague." },
    { heading = "Facts", text = "Terenas had reigned for fifty years.\nArthas sailed to Northrend after the undead. For months there was no word of him.\nThe Scourge drew back from Lordaeron, so the city believed that he had won.\nHe was welcomed with a festival. He knelt before the throne, rose, and killed his father.\nWhispers, bells and cheers can still be heard in the ruins." },
    { heading = "If asked...", text = "Can anyone hear them? \"Anyone who stands still. Most people are in a hurry to get downstairs.\"\nDid the king know? \"I think he was simply glad. I hope so.\"\nWhere does he lie? \"They say his ashes were kept in an urn. His son threw them to the wind.\"" },
    { heading = "Sources", text = "Terenas Menethil II - https://warcraft.wiki.gg/wiki/Terenas_Menethil_II\nRuins of Lordaeron - https://warcraft.wiki.gg/wiki/Ruins_of_Lordaeron\nArthas Menethil - https://warcraft.wiki.gg/wiki/Arthas_Menethil\nUndercity - https://warcraft.wiki.gg/wiki/Undercity\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "This tale is about sounds. Before you start, wait until the circle is quiet." },
        { kind = "emote", text = "raises one finger, and listens." },
        { kind = "say", text = "Do you hear the fire? The wind? Good. Keep listening like that. You will need it for this one." },
        { kind = "say", text = "Up in Tirisfal lie the ruins of Lordaeron. The Forsaken live underneath, so all day long there are feet hurrying through to the way down.", variants = {
          Scourge = "You know the ruins over our heads. We hurry through them every day on the way down, and hardly anyone stops.",
        } },
        { kind = "say", text = "I met an old guard there who told me to stop hurrying. Stand in the entry, she said. Stand still, and count your breaths." },
        { kind = "emote", text = "breathes in, and slowly out again." },
        { kind = "say", text = "And then there are bells. Faint, as if they rang on the far side of a hill. There is no bell in that tower. I looked." },
        { kind = "say", text = "After the bells comes the cheering. A great crowd, very far away, and very happy. That is what makes your neck go cold. How happy they are." },
        { kind = "say", text = "They had reason to be. You must understand how things stood. A plague had come, and the dead had got up and walked." },
        { kind = "say", text = "Their prince had gone after it, over the sea, into the ice. Arthas, the king's only son. For months nobody heard a word." },
        { kind = "say", text = "Then the dead drew back. Village after village woke up to an empty road. He has done it, people said. The boy has done it." },
        { kind = "note", text = "Say that last line as they would have said it, full of joy." },
        { kind = "say", text = "So on the day he came home they rang everything that could be rung. That is what you hear. It is the last good hour of Lordaeron." },
        { kind = "say", text = "Now walk on, the guard told me. Go through the courtyard. You will hear people whispering, the way folk do when a great man goes by." },
        { kind = "say", text = "He is thinner, they say. He is so pale. What has he done with his hair? He did not smile. Did he smile at you?" },
        { kind = "emote", text = "turns their head, as if somebody had just walked past." },
        { kind = "say", text = "And so you come to the throne room. The throne is still there. The old king sat in it for fifty years, and that day he sat a little straighter." },
        { kind = "say", text = "Every parent here can finish this part without me. He saw his child coming through the door alive. I do not think he saw anything else." },
        { kind = "say", text = "He did not see the sword, for one thing. Or he saw it, and thought: what a fine blade. He has earned it." },
        { kind = "note", text = "Slowly now. Nothing in this part needs to be loud." },
        { kind = "say", text = "The prince went down on one knee, as a son should. The hall was quiet. All of them were waiting for something kind to be said." },
        { kind = "say", text = "Then he stood up, and he kept coming." },
        { kind = "emote", text = "closes their eyes." },
        { kind = "say", text = "I will not tell you what is heard next. The guard would not tell me either. She said: you go in, you hear it, you come out." },
        { kind = "say", text = "I will say only that a king died there by his own son's hand, and that the kingdom did not live much longer than he did." },
        { kind = "say", text = "But this is what I carried away with me. The hall does not begin at the murder. It begins at the bells." },
        { kind = "say", text = "Day after day it rings them again, and cheers again, and hopes again, as if this time he might come home.", variants = {
          Human = "Day after day it rings them again, and cheers again. My people lost that kingdom, and still I catch myself hoping that this time he comes home.",
        } },
        { kind = "say", text = "I asked the guard why she stands there. She said that she had been in the crowd. She said she likes to hear the first part." },
        { kind = "emote", text = "listens to the night a little longer, then nods." },
        { kind = "say", text = "So when you pass through on your way down, do not hurry so. Give them the bells, at least. They were very happy." },
      },
    },
  },
})
