local _, ns = ...

-- Bundled lore retelling: the Mirage Raceway (Thousand Needles), with three endings. Original
-- wording; facts from the cited warcraft.wiki.gg pages, the race itself is invented.
-- Approved by the owner 2026-12-28.
ns.Story.Register({
  id = "b:mirage_raceway",
  schema = 1,
  rev = 1,
  title = "The Great Race on the Salt",
  start = "main",
  meta = {
    author = "tjoffe75",
    lang = "en",
    summary = "One gnome, one goblin, two rockets and no brakes. Your listeners bet on the winner.",
    zones = { "Thousand Needles", "Tanaris" },
    faction = "Neutral",
    tone = "humorous",
    tags = { "gnome", "goblin", "race", "rocket", "betting" },
    suits = { "Gnome", "Alliance", "Horde" },
  },
  background = {
    { heading = "Names", text = "Fizzle Brassbolts, a gnome, who runs the gnome team.\nPozzik, a goblin, who runs the goblin team.\nThe drivers, invented for this tale.\nThe turtle, also invented, but there are plenty of turtles there." },
    { heading = "Places", text = "The Mirage Raceway, a race track on the salt.\nThe Shimmering Flats, a dried-up lake in the southeast of Thousand Needles.\nTanaris, the desert just to the south." },
    { heading = "Facts", text = "Fizzle and Pozzik built the track to settle whose people build better machines.\nEach made a rocket car and hired a team.\nThere are races every day, and both sides keep changing their cars.\nAlliance and Horde both come to cheer, and there is a lot of betting.\nThe flats are full of craters and wreckage.\nOne goblin car is stuck in a cliff to this day.\nThe race in this tale, with its three endings, is made up." },
    { heading = "If asked...", text = "Who really wins? \"Whoever sells the tickets.\"\nIs it safe? \"For the drivers? No. For you? Also no.\"\nWhy is there a shipwreck in the desert? \"It used to be a lake. The ship was not told.\"\nHas it ever been settled? \"Every day. And then again the next day.\"" },
    { heading = "Sources", text = "Mirage Raceway - https://warcraft.wiki.gg/wiki/Mirage_Raceway\nShimmering Flats - https://warcraft.wiki.gg/wiki/Shimmering_Flats\nFizzle Brassbolts - https://warcraft.wiki.gg/wiki/Fizzle_Brassbolts\nPozzik - https://warcraft.wiki.gg/wiki/Pozzik\nRetold in original words for lmtyas by tjoffe75." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Fast and loud. Take bets around the fire before the choice, and use small coins if you like." },
        { kind = "emote", text = "draws a long oval in the dirt with a stick." },
        { kind = "say", text = "Who here has a coin to lose? Good. Keep it ready. There is going to be a race." },
        { kind = "say", text = "I lost eleven silver on this one, so I know every detail.", variants = {
          Gnome = "I lost eleven silver on this one, and an uncle his eyebrows, so I know every detail.",
          Tauren = "I lost eleven silver on this one. My elders say that the wind cannot be hurried. My elders have not seen a rocket.",
        } },
        { kind = "say", text = "At the far end of Thousand Needles there used to be a lake. Now it is salt, flat as a plate, and just as good for growing things." },
        { kind = "say", text = "There is even a ship lying out there. Nobody told it that the water was leaving." },
        { kind = "anim", token = "LAUGH" },
        { kind = "say", text = "A gnome named Fizzle Brassbolts looked at all that nothing, and he thought: a person could go very fast here." },
        { kind = "say", text = "A goblin named Pozzik looked at the same nothing and thought: a person could sell tickets." },
        { kind = "say", text = "They have argued ever since about whose people build the better machine. So they built a track, to settle it once and for all." },
        { kind = "say", text = "That was a good many races ago. They settle it every day." },
        { kind = "say", text = "I sat between an orc and a dwarf that afternoon. They hated each other, until they found out they had bet on the same car." },
        { kind = "emote", text = "places two pebbles side by side on the line." },
        { kind = "say", text = "Here is the gnome car. Eleven gauges, four safety valves, and a manual on how to read the manual." },
        { kind = "say", text = "And here is the goblin car. One lever. It says GO. Somebody had crossed out the word STOP, to save weight." },
        { kind = "say", text = "The flag went up. The crowd held its breath. A turtle walked slowly onto the track, and nobody noticed the turtle." },
        { kind = "emote", text = "raises the stick like a starting flag." },
        { kind = "say", text = "Now then. Coins out! Before I drop this flag, who is your money on?" },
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
        { kind = "say", text = "BANG! The goblin was gone before the flag hit the ground. The gnome was still reading page two." },
        { kind = "say", text = "But on page three it said: in case of turtle, turn left. So she turned left." },
        { kind = "say", text = "The goblin had no page three. He had no left, either. He pulled the lever again, and it said GO again." },
        { kind = "emote", text = "whistles, and follows something up into the sky with one finger." },
        { kind = "say", text = "He missed the turtle. He did not miss the cliff. The car is still up there, you can go and look." },
        { kind = "say", text = "The gnome rolled over the line at walking speed, and then she spent an hour filling in the form to say that she had won." },
      },
      next = "finish",
    },
    goblins = {
      lines = {
        { kind = "say", text = "BANG! The gnome took the lead, smooth as butter, with every needle in the green." },
        { kind = "say", text = "Then one needle was not in the green. So she stopped, right there on the track, to find out why." },
        { kind = "say", text = "The goblin did not have any needles. He had a fire. It was meant to be at the back, and now it was mostly everywhere." },
        { kind = "emote", text = "waves both arms and makes a noise like a kettle." },
        { kind = "say", text = "He crossed the line in four pieces, and the biggest piece was the goblin. The judges counted that as a win." },
        { kind = "say", text = "And the turtle? He bought it a drink. He said it was the only one out there who had stayed calm." },
      },
      next = "finish",
    },
    turtle = {
      lines = {
        { kind = "say", text = "Ah. We have an expert at the fire." },
        { kind = "say", text = "BANG! Both cars leapt off the line. Both drivers saw the turtle. And both of them were much too polite to hit it." },
        { kind = "say", text = "The gnome went left. The goblin went right. It is an oval, friends. They met again on the other side." },
        { kind = "emote", text = "knocks the two pebbles together and throws them over one shoulder." },
        { kind = "say", text = "And when the smoke had cleared, one racer was still moving. It crossed the line just before supper." },
        { kind = "say", text = "The crowd went wild. One old troll had bet on it, as a joke, and I believe he owns a house now." },
      },
      next = "finish",
    },
    finish = {
      lines = {
        { kind = "anim", token = "APPLAUD" },
        { kind = "say", text = "Fizzle said that it proved his point. Pozzik said that it proved his. They shook hands on it, and both of them counted their fingers." },
        { kind = "say", text = "And the orc and the dwarf? They walked off together, arguing about engines. I have seen peace treaties do less.", variants = {
          Orc = "And the orc and the dwarf? They walked off together, arguing about engines. I should know. The dwarf still owes me a drink.",
          Dwarf = "And the orc and the dwarf? They walked off together, arguing about engines. I should know. The orc still owes me a drink.",
        } },
        { kind = "say", text = "By sundown they were both building again, because clearly it was not settled at all." },
        { kind = "emote", text = "holds out an open hand and looks around the fire." },
        { kind = "say", text = "Now, about those coins. The storyteller always wins. That is the only safe bet on the salt." },
        { kind = "anim", token = "BOW" },
      },
    },
  },
})
