local _, ns = ...

-- Bundled lore retelling: Medivh and the tower in Deadwind Pass. Original wording; facts
-- from the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:karazhan",
  schema = 1,
  rev = 2,
  title = "The Tower in Deadwind Pass",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "A legend of the last Guardian, the door he helped open, and the tower in the dead pass that closed behind him.",
    zones = { "Deadwind Pass", "Stormwind City" },
    faction = "Neutral",
    tone = "tragic",
    tags = { "medivh", "tower", "guardian", "haunted" },
    suits = { "Human", "Scourge", "Alliance" },
  },
  background = {
    { heading = "Names", text = "Medivh, the final keeper of an old line of guardian mages.\nAegwynn, his mother, a Guardian before him.\nKhadgar, a young mage and apprentice.\nAnduin Lothar, a Stormwind champion.\nMoroes, steward of the tower.\nThe carter and his family, invented for the tale. So are the orders for wine." },
    { heading = "Places", text = "Deadwind Pass, a gloomy gap in the hills, south of Duskwood.\nKarazhan, Medivh's tower, also called the tower in the dead pass.\nStormwind City, where Medivh once served the king." },
    { heading = "Facts", text = "Medivh was the final keeper of the old guardian line, mages chosen to watch the world.\nHe was born with a dark presence inside him.\nHe helped open the Dark Portal for the Horde.\nHe died during the First War.\nTales disagree on who struck him down; Khadgar and Lothar are named most often.\nHis tower Karazhan closed itself after his death and is said to be haunted." },
    { heading = "If asked...", text = "Was Medivh evil? \"He helped us with the barrels. I don't know what the other one was.\"\nWho killed him? \"Lothar and the boy. Or there was a third. Buy me another.\"\nCan you visit the tower? \"The road's open. The horse won't do it.\"\nIs it really haunted? \"They pay on time.\"" },
    { heading = "Sources", text = "Medivh - https://warcraft.wiki.gg/wiki/Medivh\nKarazhan - https://warcraft.wiki.gg/wiki/Karazhan\nDeadwind Pass - https://warcraft.wiki.gg/wiki/Deadwind_Pass\nKhadgar - https://warcraft.wiki.gg/wiki/Khadgar\nAnduin Lothar - https://warcraft.wiki.gg/wiki/Anduin_Lothar\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You drove a cart for a living. Talk about the tower as a good customer. Do not try to be frightening." },
        { kind = "emote", text = "nods toward the hills, the way people nod at a neighbour's house." },
        { kind = "say", text = "My family had the carting for Deadwind Pass. Wine, candles, flour, all of it up that road to Karazhan. It was a good account. They paid on the day.", variants = {
          Scourge = "My family had the carting for Deadwind Pass, back when I was alive to be in the family. Wine, candles, flour, all of it up that road to Karazhan. It was a good account. They paid on the day.",
        } },
        { kind = "say", text = "A man called Medivh lived there. Grandad said good morning to him for years before anyone told him that was the Guardian, the one wizard who's meant to stand between us and whatever's out there." },
        { kind = "say", text = "The job ran in the family. His mother had it before him, Aegwynn, and the cook used to say she could have frightened a thunderstorm." },
        { kind = "say", text = "He was nice about it, Medivh. He knew the king, he ate at the king's table, and he'd still come out in the yard and take the other end of a barrel." },
        { kind = "emote", text = "starts to lift something heavy, stops halfway, and looks up." },
        { kind = "say", text = "Only some days he'd stop, like that, as if he'd been called. He'd put his end down and go in without a word, and they wouldn't see him for a month." },
        { kind = "say", text = "There was something in him. It had been there since before he was born, they worked out afterwards. I don't think he knew. I think he thought everyone had days like that." },
        { kind = "say", text = "You'll know what he did. He opened the Dark Portal, and the Horde came through it, and that was the First War and the end of the old Stormwind.", variants = {
          Horde = "You'll know what he did. He opened the Dark Portal, and my people came through it, and I won't pretend we came to help. That was the First War, and the end of the old Stormwind.",
        } },
        { kind = "say", text = "Grandad carted people out of the city that summer. He used the same cart." },
        { kind = "say", text = "How Medivh died depends on who's buying. Lothar did it, the king's champion, with the apprentice, a boy called Khadgar. That's the usual one." },
        { kind = "say", text = "The other way I've heard it, there was a third person in the room, and those two kept very quiet about it afterwards." },
        { kind = "say", text = "All Grandad knew was that the tower had shut. Doors, gate, the lot, and from the inside. He'd got eleven cases of red on the cart and he had to take them home again." },
        { kind = "emote", text = "counts something on their fingers, and frowns." },
        { kind = "say", text = "There wasn't much other work about. He was glad, the next month, when the order came." },
        { kind = "note", text = "Say it lightly. Let them get there by themselves." },
        { kind = "say", text = "Same as always. Two of candles, six of red, on the usual paper. It was signed by the steward, Moroes. He's got a very neat hand." },
        { kind = "say", text = "Grandad took it up. He left it at the gate, and in the morning it was gone and the money was there in a little bag. It was cold, he said. The money was." },
        { kind = "say", text = "My father did the run after him. He told me you could hear them up there some nights, having dinner." },
        { kind = "say", text = "I gave it up. The road's bad, and the horse won't go past the last bend." },
        { kind = "say", text = "The orders still come, though. I've got one here from last week." },
        { kind = "emote", text = "takes out a folded paper, reads it through, and feeds it to the fire." },
        { kind = "say", text = "They've got guests, apparently. He wants double." },
      },
    },
  },
})
