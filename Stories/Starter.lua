local _, ns = ...

-- Bundled starter story: an original campfire warm-up. Not a lore retelling.
ns.Story.Register({
  id = "b:starter",
  schema = 1,
  rev = 2,
  title = "Embers and Roads",
  start = "main",
  meta = {
    starter = true,
    author = "Hukos",
    lang = "en",
    summary = "Start here. A lantern burns at the end of a road that no map remembers. A short tale to warm up with, and it fits any fire.",
  },
  -- Background sheet: original text.
  background = {
    { heading = "Names", text = "The narrator is unnamed and speaks as \"I\".\nThe lantern has no name.\nThere are no character names to remember." },
    { heading = "Places", text = "The unremembered road, found on no map.\nThe lone lantern at its end.\nNo real Azeroth places appear." },
    { heading = "Facts", text = "An original campfire warm-up, not a lore retelling.\nIt takes about two minutes to tell.\nExpect one question: who lit the lantern?" },
    { heading = "If asked...", text = "Who lit the lantern? \"I never found out. I'd like to.\"\nWhere is the road? \"I've looked for it twice.\"\nIs it a true story? \"I was there. I was very tired.\"" },
    { heading = "Sources", text = "Original text written for lmtyas by Hukos. No outside sources." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Wait until the listeners have settled around the fire." },
        { kind = "emote", text = "holds both hands out to the fire, and rubs some life back into them." },
        { kind = "say", text = "I'll keep this one short. It's late, and it was good of you to let me sit down." },
        { kind = "anim", token = "TALK" },
        { kind = "say", text = "I took a wrong turn once and ended up on a road that wasn't on my map, or on anyone else's that I've asked since." },
        { kind = "emote", text = "draws a line in the air with one finger, and loses track of where it was going." },
        { kind = "say", text = "Right at the end of it there was a lantern hanging on a post. It was lit. There wasn't a house for miles." },
        { kind = "note", text = "Pause here and let the fire crackle." },
        { kind = "say", text = "I sat under it till morning. I kept thinking whoever lit it would come back, and I'd got a thank you all worked out." },
        { kind = "emote", text = "puts a branch on the fire." },
        { kind = "say", text = "I've still got it, if it was one of you." },
        { kind = "anim", token = "BOW" },
      },
    },
  },
})
