local _, ns = ...

-- Bundled starter story: an original campfire warm-up. Not a lore retelling.
ns.Story.Register({
  id = "b:starter",
  schema = 1,
  rev = 3,
  title = "Embers and Roads",
  start = "main",
  meta = {
    starter = true,
    author = "Hukos",
    lang = "en",
    summary = "Start here. Somebody once left a light and a warm pie for a lost traveller, who has been asking who it was ever since. It fits any fire.",
  },
  -- Background sheet: original text.
  background = {
    { heading = "Names", text = "The one who tells it has no name, and speaks as \"I\".\nNobody knows who left the lantern. It may be one of your listeners.\nThere are no names to remember." },
    { heading = "Places", text = "A road in the rain, miles from any house.\nNo real place in Azeroth is named, so it can be told anywhere." },
    { heading = "Facts", text = "Made up for lmtyas. It is not a retelling of anything.\nIt takes about two minutes.\nOne listener is asked a question. Any answer will do, and so will silence." },
    { heading = "If asked...", text = "Who left it? \"I've asked at forty fires. I've had eleven yeses.\"\nWhat sort of pie? \"Apple. I think about it most days.\"\nWas it really for you? \"The note said that I looked lost. I did.\"" },
    { heading = "Sources", text = "Original text written for lmtyas by Hukos. No outside sources." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Wait until the listeners have settled around the fire." },
        { kind = "emote", text = "holds up a small dented lantern, and looks at every face in turn." },
        { kind = "say", text = "Somebody left me a light once. I'd like to know if it was one of you." },
        { kind = "anim", token = "TALK" },
        { kind = "say", text = "I was lost. It was black as a boot, it was raining sideways, and I'd been following some footprints for an hour. I thought, well, there's somebody who knows the way. They were mine." },
        { kind = "emote", text = "walks two fingers round and round in a circle." },
        { kind = "say", text = "And then there was a light! It was this lantern, hanging on a post, miles from any house. There was a note tied to it. \"You look lost. Sit down. Eat the pie.\"" },
        { kind = "note", text = "Pause here. The next line ends with a question. Look at one listener, and wait for the answer. Believe whatever they say." },
        { kind = "say", text = "There was a pie! It was still warm! I sat there in the rain and I ate the whole thing. I never found out who did it, so now I ask, at every fire I come to. Was it you?" },
        { kind = "emote", text = "lowers the lantern, and smiles." },
        { kind = "say", text = "It could have been anybody, that's what I can't get over. So I'm hanging this up by the road tonight, for whoever's out there following their own feet. There's only one problem. Can anyone here bake a pie?" },
        { kind = "anim", token = "BOW" },
      },
    },
  },
})
