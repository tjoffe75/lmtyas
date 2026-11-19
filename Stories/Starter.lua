local _, ns = ...

-- Bundled starter story: an original campfire warm-up. Not a lore retelling (D-13).
ns.Story.Register({
  id = "b:starter",
  schema = 1,
  rev = 1,
  title = "Embers and Roads",
  start = "main",
  meta = { starter = true, author = "tjoffe75", lang = "en" },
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
