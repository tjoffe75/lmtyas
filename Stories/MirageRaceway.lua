local _, ns = ...

-- Bundled lore retelling: the Mirage Raceway (Thousand Needles), with three endings. Original
-- wording; facts from the cited warcraft.wiki.gg pages, the race itself is invented.
-- Approved by the owner 2026-12-28.
ns.Story.Register({
  id = "b:mirage_raceway",
  schema = 1,
  rev = 2,
  title = "The Great Race on the Salt",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "One gnome, one goblin, two rockets and no brakes. Your listeners bet on the winner.",
    zones = { "Thousand Needles", "Tanaris" },
    faction = "Neutral",
    tone = "humorous",
    tags = { "gnome", "goblin", "race", "rocket", "betting" },
    suits = { "Gnome", "Alliance", "Horde" },
  },
  background = {
    { heading = "Names", text = "Fizzle Brassbolts, a gnome, who runs the gnome team.\nPozzik, a goblin, who runs the goblin team.\nThe drivers, invented for this tale.\nThe turtle, also invented, but there are plenty of turtles there.\nThe one who takes the bets, invented for this tale too." },
    { heading = "Places", text = "The Mirage Raceway, a race track on the salt.\nThe Shimmering Flats, a dried-up lake in the southeast of Thousand Needles.\nTanaris, the desert just to the south." },
    { heading = "Facts", text = "Fizzle and Pozzik built the track to settle whose people build better machines.\nEach made a rocket car and hired a team.\nThere are races every day, and both sides keep changing their cars.\nAlliance and Horde both come to cheer, and there is a lot of betting.\nThe flats are full of craters and wreckage.\nOne goblin car is stuck in a cliff to this day.\nThe race in this tale, with its three endings, is made up." },
    { heading = "If asked...", text = "Who really wins? \"I do.\"\nIs it safe? \"For you, sir? At the back, yes.\"\nWhy is there a shipwreck in the desert? \"It wasn't a desert when he parked it.\"\nHas it ever been settled? \"Every day! Come back tomorrow!\"" },
    { heading = "Sources", text = "Mirage Raceway - https://warcraft.wiki.gg/wiki/Mirage_Raceway\nShimmering Flats - https://warcraft.wiki.gg/wiki/Shimmering_Flats\nFizzle Brassbolts - https://warcraft.wiki.gg/wiki/Fizzle_Brassbolts\nPozzik - https://warcraft.wiki.gg/wiki/Pozzik\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You are taking the bets. You are very fast and very friendly, and you have already decided who pays. Use small coins if you like." },
        { kind = "emote", text = "bangs two cups together until people look up." },
        { kind = "say", text = "Step in, step in, mind the lady's foot! The book is open! Coppers, silver, I took a man's boots once! It's race day on the salt, and you're all going home rich or barefoot!" },
        { kind = "say", text = "If you've not been, it's a lake with the lake gone. Far end of Thousand Needles, flat as a tabletop, and there's a ship stood out in the middle of it. I expect the captain's still waiting." },
        { kind = "anim", token = "LAUGH" },
        { kind = "say", text = "On my left, the gnomes! Fizzle Brassbolts and his team, every nut weighed, every bolt named! On my right, the goblins! That's Pozzik's lot, and they've paid me to say it's safe!", variants = {
          Gnome = "On my left, the gnomes! Fizzle Brassbolts and his team! I'm not biased, I've only got the badge, the hat and the flag! On my right, the goblins! That's Pozzik's lot, and they've paid me to say it's safe!",
        } },
        { kind = "say", text = "They built this track between them, to find out who makes the better car, once and for all. They've been finding out every day for years." },
        { kind = "emote", text = "sets two pebbles down side by side, and bends to inspect them." },
        { kind = "say", text = "The gnome car has eleven dials. I asked the driver what the last one's for, and she said it tells you if the other ten are working." },
        { kind = "say", text = "The goblin car has a lever. It says GO. There used to be another word under that, but they've sawn it off for the weight." },
        { kind = "say", text = "Up in the stand I've got an orc and a dwarf. They'd have killed each other on the road here. They've both got silver on the same car, and they're sharing a blanket." },
        { kind = "say", text = "Flag's going up! There's a turtle on the track. Don't you worry about the turtle!" },
        { kind = "emote", text = "holds a stick up in the air, and looks round at everyone." },
        { kind = "say", text = "Last bets! You there, you've got an honest face, I am sorry about that. Who's your money on?" },
      },
      choice = {
        prompt = "Who wins the great race?",
        options = {
          { label = "The gnomes!", target = "gnomes" },
          { label = "The goblins!", target = "goblins" },
          { label = "The turtle!", target = "turtle" },
        },
      },
    },
    gnomes = {
      lines = {
        { kind = "say", text = "And they're off! The goblin's off! The goblin was off before I said it! The gnome is still doing her checklist!" },
        { kind = "say", text = "She's rolling. Nice and gentle. Here comes the turtle, and she's looking it up! She's looking it up in the manual! Left! It says go left!" },
        { kind = "say", text = "The goblin isn't going left. He hasn't got a left. He's pulled the lever again! He's gone faster!" },
        { kind = "emote", text = "follows something up into the sky with one finger, and winces." },
        { kind = "say", text = "That's the cliff. That is definitely the cliff. The driver's fine, ladies and gentlemen. The car's still up there, he's charging people to look at it." },
        { kind = "say", text = "And here's the gnome, over the line at the speed of a nice walk. She'd like a receipt." },
      },
      next = "finish",
    },
    goblins = {
      lines = {
        { kind = "say", text = "And they're off! The gnome's in front, lovely start, smooth as cream, every needle where it ought to be!" },
        { kind = "say", text = "One needle isn't where it ought to be. She's stopping. Madam! Madam, it's a race! She's got the lid up!" },
        { kind = "say", text = "Here comes the goblin, and he's on fire! There's supposed to be fire, at the back! This is more of a general fire!" },
        { kind = "emote", text = "ducks, and stays down for a moment." },
        { kind = "say", text = "He's over! So's the door! There goes the seat! He's come in four pieces, and the judges say they'll take the biggest one, and that's him!" },
        { kind = "say", text = "He went straight back out for the turtle, you know. Carried it off the track himself. He said it was the only one out there who'd kept its head." },
      },
      next = "finish",
    },
    turtle = {
      lines = {
        { kind = "say", text = "Who said turtle? Forty to one, the turtle! I admire you, whoever you are, and I'll have that money now, please." },
        { kind = "say", text = "And they're off! They've seen it! They've both seen it! She's gone left! He's gone right! Oh, that's good manners, that is!" },
        { kind = "say", text = "You'll have spotted the trouble there. It's a round track." },
        { kind = "emote", text = "knocks the two pebbles together, hard, and looks about for the bits." },
        { kind = "say", text = "We waited for the smoke to clear. There was something moving in it. It had one of the dials on its back, and it wasn't hurrying." },
        { kind = "say", text = "It came over the line just before supper. One old troll had put a silver on it for a joke, and he's got a house now. It's bigger than mine." },
      },
      next = "finish",
    },
    finish = {
      lines = {
        { kind = "anim", token = "APPLAUD" },
        { kind = "say", text = "Fizzle says this proves it. Pozzik says it proves the opposite. They've shaken hands, and they're both counting their fingers." },
        { kind = "say", text = "My orc and my dwarf went off together, shouting about axles. They'd left the blanket. I've still got it.", variants = {
          Dwarf = "The orc and the dwarf went off together, shouting about axles. That was me, by the way. He still owes me a drink, and I want my blanket back.",
          Orc = "The orc and the dwarf went off together, shouting about axles. That was me, by the way. He still owes me a drink, and I want my blanket back.",
        } },
        { kind = "say", text = "They're racing again tomorrow. Same time, same turtle." },
        { kind = "emote", text = "rattles the cups, hopefully." },
        { kind = "say", text = "Now, winnings! There's my fee to come off that, and the turtle's fee. I make it you owe me four coppers." },
        { kind = "anim", token = "BOW" },
      },
    },
  },
})
