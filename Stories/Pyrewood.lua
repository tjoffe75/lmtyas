local _, ns = ...

-- Bundled lore retelling: Pyrewood Village (Silverpine Forest). Original wording; facts from the
-- cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:pyrewood",
  schema = 1,
  rev = 1,
  title = "Bar the Door in Pyrewood",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "By day the people of Pyrewood sell you a good coat and wish you well. They would like you gone before dark.",
    zones = { "Silverpine Forest" },
    faction = "Neutral",
    tone = "eerie",
    tags = { "pyrewood", "worgen", "curse", "arugal", "short" },
    suits = { "Human", "Scourge", "Alliance" },
  },
  background = {
    { heading = "Names", text = "Pyrewood, a village of Gilneans outside their own wall.\nArugal, the archmage in Shadowfang Keep.\nThe Moonrage, what the villagers become at night.\nThe trader, an invented figure of the tale." },
    { heading = "Places", text = "Pyrewood Village, in the south of Silverpine Forest.\nShadowfang Keep, on the bluff above it.\nThe Greymane Wall, which closed Gilneas off." },
    { heading = "Facts", text = "Pyrewood belonged to Gilneas before the wall was built, and was left outside it.\nArugal called up the worgen against the Scourge. They turned on the living too.\nHe was driven mad by guilt and took the worgen as his children.\nHe cursed Pyrewood. The people are worgen at night and human again at dawn.\nBy day they still sell cloth, leather and mail to Alliance travellers." },
    { heading = "If asked...", text = "Do they remember the nights? \"Nobody there will tell you. I would not press them.\"\nWhy not leave? \"The wall is shut, the woods are worse, and the curse would come along.\"\nIs it true about the shop? \"The mail is good. Be quick.\"" },
    { heading = "Sources", text = "Pyrewood Village - https://warcraft.wiki.gg/wiki/Pyrewood_Village\nArugal - https://warcraft.wiki.gg/wiki/Arugal\nShadowfang Keep - https://warcraft.wiki.gg/wiki/Shadowfang_Keep\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "A short one. Keep your voice low and even, as if giving directions." },
        { kind = "emote", text = "glances over one shoulder at the dark, then turns back to the fire." },
        { kind = "say", text = "There is a village in Silverpine where a smith will sell you a good mail shirt, as long as the sun is up.", variants = {
          Scourge = "You know the road past Pyrewood, those of you who walk it at night. By day a smith there sells a good mail shirt.",
        } },
        { kind = "say", text = "Pyrewood, it is called. It has a town hall, a chapel and a forge, and very polite people who keep looking at the sky." },
        { kind = "say", text = "They were Gilneans once. Then their king built a wall, and they were on the wrong side of it when the dead came." },
        { kind = "say", text = "The gates stayed shut. They knocked, and nobody opened. They lived through it anyway. Hold on to that." },
        { kind = "say", text = "On the bluff above them stands a keep, and in the keep sat Arugal, a wizard who had called up wolves that walk like men." },
        { kind = "say", text = "He meant them for the dead. They did not stop at the dead. After that something in him broke, and he began to call them his children." },
        { kind = "emote", text = "looks up slowly, as if at a lit window far above." },
        { kind = "say", text = "A man like that wants a large family. And from his window he could see every chimney in Pyrewood." },
        { kind = "note", text = "Slow down here. Let each sentence stand alone." },
        { kind = "say", text = "So now the smith puts his hammer away long before sunset. He takes your coin, he thanks you, and he asks you kindly to be gone." },
        { kind = "say", text = "If you are slow on the road, you will hear the shutters close behind you, one house after another, all the way down the street." },
        { kind = "say", text = "And a little later, from behind the shutters, you will hear them stop being people." },
        { kind = "say", text = "At dawn they wash. They sweep up what is broken, they open the shop, and nobody says a word about it." },
        { kind = "say", text = "A trader told me he once asked the smith why they stay. The smith looked at the sun and said: go where, before dark?", variants = {
          Human = "A trader told me he once asked the smith why they stay. Our own folk, mind you. The smith looked at the sun and said: go where, before dark?",
        } },
        { kind = "say", text = "So buy the shirt. Pay the full price, and be kind about it. But do not stop to try it on." },
      },
    },
  },
})
