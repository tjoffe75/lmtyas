local _, ns = ...

-- Bundled lore retelling: the fall of Gnomeregan (Dun Morogh). Original wording; facts from the
-- cited warcraft.wiki.gg pages. Draft for owner review.
ns.Story.Register({
  id = "b:gnomeregan",
  schema = 1,
  rev = 1,
  title = "The Arithmetic of Gnomeregan",
  start = "main",
  meta = {
    author = "tjoffe75",
    lang = "en",
    summary = "A city of clever people, an enemy that digs, and a best friend who has done the sums.",
    zones = { "Dun Morogh", "Ironforge" },
    faction = "Alliance",
    tone = "tragic",
    tags = { "gnome", "betrayal", "machines", "trogg", "exile" },
    suits = { "Gnome", "Dwarf", "Alliance" },
  },
  background = {
    { heading = "Names", text = "Gelbin Mekkatorque, High Tinker of the gnomes.\nSicco Thermaplugg, his oldest friend and chief advisor.\nThe troggs, brutes who came up out of the ground.\nThe leper gnomes, those whom the gas changed." },
    { heading = "Places", text = "Gnomeregan, the gnomes' underground city in the west of Dun Morogh.\nIronforge, where the survivors found shelter in Tinker Town.\nUldaman, the old ruin whose digging woke the troggs." },
    { heading = "Facts", text = "Gnomes elect their High Tinker. Mekkatorque won, and Thermaplugg was jealous.\nTroggs broke into the lower city during the Third War.\nThe gnomes told their allies little, since Lordaeron needed help more.\nAfter years of fighting, Thermaplugg proposed gas for the lower levels, and gave false figures.\nHe expected about three in ten gnomes to die, and to be elected after that.\nNearly eight in ten died. Many others were changed.\nThermaplugg was changed too, and rules what is left." },
    { heading = "If asked...", text = "Why did they not ask for help? \"They thought others needed it more. That is the saddest line in the tale.\"\nDoes Mekkatorque know? \"He knows now. He was the one who trusted him.\"\nCan the city be saved? \"The gnomes are working on it. They are always working on it.\"\nWhat is a leper gnome? \"Someone's neighbour. Be gentle when you say it.\"" },
    { heading = "Sources", text = "Gnomeregan - https://warcraft.wiki.gg/wiki/Gnomeregan\nSicco Thermaplugg - https://warcraft.wiki.gg/wiki/Sicco_Thermaplugg\nGelbin Mekkatorque - https://warcraft.wiki.gg/wiki/Gelbin_Mekkatorque\nTrogg - https://warcraft.wiki.gg/wiki/Trogg\nRetold in original words for lmtyas by tjoffe75." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Begin cheerfully. It is a story about clever people. The numbers should hurt when they come back." },
        { kind = "emote", text = "takes out a small brass cog and spins it on one palm." },
        { kind = "say", text = "Here is a tale with numbers in it. Do not worry, there are only two that you must remember." },
        { kind = "say", text = "I got this cog from a gnome in Ironforge, along with the story. She said the two belong together.", variants = {
          Gnome = "This cog comes from my family's workshop. It is the only part of the workshop we have left.",
          Dwarf = "A gnome gave me this in Tinker Town, when I asked why so many of them live under our roof.",
          Horde = "I found this cog in the snow in Dun Morogh, and it took me a year to find someone who would tell me what it was from.",
        } },
        { kind = "say", text = "Under the snow in Dun Morogh there was a city that hummed. Lifts, lamps, trams, and fans as big as houses." },
        { kind = "say", text = "They say it took fifteen gnomes, working in shifts, only to keep the air smelling nice. They were very proud of that." },
        { kind = "say", text = "Gnomes do not have kings. They vote for the cleverest, and they had voted for Gelbin Mekkatorque." },
        { kind = "say", text = "He had a best friend from his school days, Sicco Thermaplugg. When they graduated, Sicco gave him a pair of spectacles." },
        { kind = "say", text = "Gelbin wore them every day. He never noticed how his friend looked at him through the other side of the glass." },
        { kind = "emote", text = "stops the cog with one finger." },
        { kind = "say", text = "Then the troggs came. Up from below, through the floors, more of them than there were bolts to shut them out." },
        { kind = "say", text = "The gnomes held them for years. They had a gate that no army could break, but troggs do not use gates. They dig." },
        { kind = "say", text = "They could have called for help. But Lordaeron was burning, and Gelbin thought: others need it more than we do.", variants = {
          Dwarf = "They could have called on us. We were next door! But Lordaeron was burning, and Gelbin thought: others need it more than we do.",
          Human = "They could have called on us. But Lordaeron was burning, and Gelbin thought: the humans need it more than we do.",
        } },
        { kind = "say", text = "So he asked his friend instead. And Sicco had a plan, with drawings and tables, and it all added up." },
        { kind = "say", text = "Gas, he said. It is heavy, so it will stay down there with the troggs. We wait upstairs, and then we sweep up." },
        { kind = "note", text = "Slow down. One number at a time." },
        { kind = "say", text = "Sicco had done another sum, and he did not show that one to anybody. The gas would rise. Three gnomes in ten would die." },
        { kind = "say", text = "Three in ten. Enough for people to blame Gelbin, and to vote for someone else. That is the first number." },
        { kind = "emote", text = "closes their hand around the cog." },
        { kind = "say", text = "They opened the valves. And it turned out that Sicco was not as good at sums as he thought he was." },
        { kind = "say", text = "It was nearly eight in ten. In a few days. That is the second number." },
        { kind = "emote", text = "says nothing for a moment." },
        { kind = "say", text = "And the troggs? It mostly made them angry." },
        { kind = "say", text = "The ones who could walk went over the snow to Ironforge, and the dwarves opened the door and asked no questions.", variants = {
          Dwarf = "The ones who could walk came over the snow to Ironforge. We opened the door, and we asked no questions.",
          Gnome = "Those of us who could walk went over the snow to Ironforge, and the dwarves opened the door and asked no questions.",
        } },
        { kind = "say", text = "Sicco did not get out. The gas changed him, as it changed many. He sits down there now and calls himself a king." },
        { kind = "say", text = "So he won, in a way. He has the whole city. And there is nobody left in it who can vote." },
        { kind = "say", text = "If you meet a gnome who is cheerful, who is always mending something, do not think they have forgotten." },
        { kind = "emote", text = "sets the cog spinning again." },
        { kind = "say", text = "They are only keeping things running until they can go home. Good night, friends." },
        { kind = "anim", token = "BOW" },
      },
    },
  },
})
