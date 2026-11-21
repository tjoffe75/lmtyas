local _, ns = ...

-- Bundled lore retelling: Medivh and the tower in Deadwind Pass. Original wording; facts
-- from the cited warcraft.wiki.gg pages. Draft for owner review (04-07).
ns.Story.Register({
  id = "b:karazhan",
  schema = 1,
  rev = 1,
  title = "The Tower in Deadwind Pass",
  start = "main",
  meta = {
    author = "tjoffe75",
    lang = "en",
    summary = "A legend of the last Guardian, the door he helped open, and the tower in the dead pass that closed behind him.",
    zones = { "Deadwind Pass", "Stormwind City" },
    faction = "Neutral",
    tone = "tragic",
    tags = { "medivh", "tower", "guardian", "haunted" },
    suits = { "Human", "Scourge", "Alliance" },
  },
  background = {
    { heading = "Names", text = "Medivh, the final keeper of an old line of guardian mages.\nAegwynn, his mother, a Guardian before him.\nKhadgar, a young mage and apprentice.\nAnduin Lothar, a Stormwind champion.\nMoroes, steward of the tower." },
    { heading = "Places", text = "Deadwind Pass, a gloomy gap in the hills, south of Duskwood.\nKarazhan, Medivh's tower, also called the tower in the dead pass.\nStormwind City, where Medivh once served the king." },
    { heading = "Facts", text = "Medivh was the final keeper of the old guardian line, mages chosen to watch the world.\nHe was born with a dark presence inside him.\nHe helped open the Dark Portal for the Horde.\nHe died during the First War.\nTales disagree on who struck him down; Khadgar and Lothar are named most often.\nHis tower Karazhan closed itself after his death and is said to be haunted." },
    { heading = "If asked...", text = "Was Medivh evil? \"The tale says he was used, and that matters.\"\nWho killed him? \"Two versions, and I will tell you both.\"\nCan you visit the tower? \"The pass is open. I do not advise lingering.\"\nIs it really haunted? \"Ask anyone who has passed it at dusk.\"" },
    { heading = "Sources", text = "Medivh - https://warcraft.wiki.gg/wiki/Medivh\nKarazhan - https://warcraft.wiki.gg/wiki/Karazhan\nDeadwind Pass - https://warcraft.wiki.gg/wiki/Deadwind_Pass\nKhadgar - https://warcraft.wiki.gg/wiki/Khadgar\nAnduin Lothar - https://warcraft.wiki.gg/wiki/Anduin_Lothar\nRetold in original words for lmtyas by tjoffe75." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Slow, and quiet. Leave long pauses at the portal and at the tower." },
        { kind = "emote", text = "looks east, toward the dark gap in the hills, and drops their voice." },
        { kind = "say", text = "Friends, have you ever passed the tower in the dead pass, with the sun going down behind you?" },
        { kind = "say", text = "I have not, but I have heard enough to keep to the road. Tonight I will tell you why.", variants = {
          Human = "My grandfather rode that road once and never spoke of the tower, so I only know what the old soldiers say.",
          Scourge = "The dead of that pass go quiet when the tower is named. I have sat among them and heard why.",
        } },
        { kind = "say", text = "Long ago, the world had a Guardian, one mage chosen to watch over it against the darkness." },
        { kind = "say", text = "The last of them was named Medivh. His mother was a Guardian herself, and great things were hoped of him." },
        { kind = "anim", token = "POINT" },
        { kind = "say", text = "But the tales say a shadow lived in him from before his birth, and he never fully knew it was there." },
        { kind = "say", text = "He served the king of Stormwind for a time, and he was clever and kind and much admired." },
        { kind = "emote", text = "pauses, as if listening for something far off." },
        { kind = "say", text = "And then, they say, the shadow began to speak louder than he did." },
        { kind = "say", text = "He opened a door, the Dark Portal, and through it came the Horde, burning out of a dying world.", variants = {
          Horde = "My kin say the door was not our wish, and that we too were driven through it.",
          Alliance = "A Stormwind veteran told me this, and called the portal the worst door ever opened.",
        } },
        { kind = "say", text = "Whether he knew what he was doing, I cannot say. The tales are not kind, but they are not certain either." },
        { kind = "say", text = "And so the First War came, and the burning of Stormwind's fields, and a long road of grief." },
        { kind = "say", text = "His end is told two ways, and I will give you both, because I cannot choose between them." },
        { kind = "say", text = "Some say a young apprentice named Khadgar and the champion Lothar went to the tower to stop him." },
        { kind = "say", text = "Others say another hand was there too, and the blow came from someone no one expected." },
        { kind = "say", text = "Either way, the Guardian fell, and the door he opened outlived him by a long, hard time." },
        { kind = "emote", text = "is silent for a breath." },
        { kind = "say", text = "They buried what could be buried in the pass, and the tower stayed behind, on its hill." },
        { kind = "say", text = "It sealed itself, they say, as if grief had a lock. Not even Medivh's faithful steward would leave it." },
        { kind = "anim", token = "KNEEL" },
        { kind = "say", text = "Travellers say lights move in its windows at dusk, and that the halls hold shapes that will not rest." },
        { kind = "say", text = "I cannot swear to that. I can tell you that the road runs past it, and I have never seen a camp there.", variants = {
          Scourge = "The dead say the tower sings to them at night. They do not say what it sings.",
          Human = "My aunt says you can hear faint music from the road, and I am glad I have never checked.",
        } },
        { kind = "say", text = "So that is the tale of the tower in the dead pass, and of a man too gifted to be safe." },
        { kind = "say", text = "He was meant to guard the world. Instead the world is still paying for what slipped through him." },
        { kind = "emote", text = "feeds the fire and lets the shadows move." },
        { kind = "say", text = "If you pass that way, friends, walk quickly, and do not look up at the windows. Good night." },
        { kind = "anim", token = "BOW" },
      },
    },
  },
})
