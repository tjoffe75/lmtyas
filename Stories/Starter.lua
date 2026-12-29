local _, ns = ...

-- Bundled starter story: an original campfire warm-up. Not a lore retelling (D-13).
ns.Story.Register({
  id = "b:starter",
  schema = 1,
  rev = 1,
  title = "Embers and Roads",
  start = "main",
  meta = {
    starter = true,
    author = "Hukos",
    lang = "en",
    summary = "Start here. A lantern burns at the end of a road that no map remembers. A short tale to warm up with, and it fits any fire.",
  },
  -- Background sheet (D-14): original text drafted for owner review in 02-09.
  background = {
    { heading = "Names", text = "The narrator is unnamed and speaks as \"I\".\nThe lantern has no name.\nThere are no character names to remember." },
    { heading = "Places", text = "The unremembered road, found on no map.\nThe lone lantern at its end.\nNo real Azeroth places appear." },
    { heading = "Facts", text = "An original campfire warm-up, not a lore retelling.\nIt takes about two minutes to tell.\nExpect one question: who lit the lantern?" },
    { heading = "If asked...", text = "Who lit the lantern? \"No one I ever met.\"\nWhere is the road? \"Wherever you stop looking for it.\"\nIs it a true story? \"It is true by the fire.\"" },
    { heading = "Sources", text = "Original text written for lmtyas by Hukos. No outside sources." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Wait until the listeners have settled around the fire." },
        { kind = "emote", text = "leans closer to the flames and warms both hands." },
        { kind = "say", text = "Come in close, friends. The night is long and the fire is kind." },
        { kind = "anim", token = "TALK" },
        { kind = "say", text = "I once walked a road that no map had ever bothered to remember." },
        { kind = "emote", text = "draws a slow line through the air with one finger." },
        { kind = "say", text = "At its end stood a single lantern, burning with no one to tend it." },
        { kind = "note", text = "Pause here and let the fire crackle." },
        { kind = "say", text = "I sat beside it until dawn, and it never once asked who I was." },
        { kind = "emote", text = "tosses a small branch onto the embers." },
        { kind = "say", text = "Some roads are walked only so that a fire may be found at the end." },
        { kind = "anim", token = "BOW" },
      },
    },
  },
})
