local _, ns = ...

-- Bundled lore retelling: the fall of Gnomeregan (Dun Morogh). Original wording; facts from the
-- cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:gnomeregan",
  schema = 1,
  rev = 3,
  title = "The Arithmetic of Gnomeregan",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "A city of clever people, an enemy that digs, and a best friend who has done the sums.",
    zones = { "Dun Morogh", "Ironforge", "Gnomeregan" },
    faction = "Alliance",
    tone = "tragic",
    tags = { "gnome", "betrayal", "machines", "trogg", "exile" },
    suits = { "Gnome", "Dwarf", "Alliance" },
  },
  background = {
    { heading = "Names", text = "Gelbin Mekkatorque, High Tinker of the gnomes.\nSicco Thermaplugg, his oldest friend and chief advisor.\nThe troggs, brutes who came up out of the ground.\nThe leper gnomes, those whom the gas changed.\nThe bookkeeper who tells it, invented for the tale. So are the other sheet and the mistake in the sum." },
    { heading = "Places", text = "Gnomeregan, the gnomes' underground city in the west of Dun Morogh.\nIronforge, where the survivors found shelter in Tinker Town.\nUldaman, the old ruin whose digging woke the troggs." },
    { heading = "Facts", text = "Gnomes elect their High Tinker. Mekkatorque won, and Thermaplugg was jealous.\nTroggs broke into the lower city during the Third War.\nThe gnomes told their allies little, since Lordaeron needed help more.\nAfter years of fighting, Thermaplugg proposed gas for the lower levels, and gave false figures.\nHe expected about three in ten gnomes to die, and to be elected after that.\nNearly eight in ten died. Many others were changed.\nThermaplugg was changed too, and rules what is left." },
    { heading = "If asked...", text = "Why did they not ask for help? \"It's in the margin. They thought the rest of you were busy.\"\nDoes Mekkatorque know? \"Yes. He's read the same papers.\"\nCan the city be saved? \"There's a budget.\"\nWhat is a leper gnome? \"Somebody's neighbour. It's a rude word, so mind where you say it.\"" },
    { heading = "Sources", text = "Gnomeregan - https://warcraft.wiki.gg/wiki/Gnomeregan\nSicco Thermaplugg - https://warcraft.wiki.gg/wiki/Sicco_Thermaplugg\nGelbin Mekkatorque - https://warcraft.wiki.gg/wiki/Gelbin_Mekkatorque\nTrogg - https://warcraft.wiki.gg/wiki/Trogg\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You check other people's figures for a living. Keep your voice level the whole way through. Do not act sad." },
        { kind = "emote", text = "puts on a pair of spectacles, and taps them straight." },
        { kind = "say", text = "How many gnomes does it take to make a city smell nice? I can tell you. It's in the books. I was asked to check the books for Gnomeregan, by a woman who couldn't get to the bottom of the page.", variants = {
          Gnome = "How many gnomes does it take to make a city smell nice? I can tell you. It's in the books. The family asked me to check the books for Gnomeregan, because I'm the only one of us who can get to the bottom of the page.",
        } },
        { kind = "say", text = "Fifteen, in shifts. They'd a whole city under the snow in Dun Morogh, and that's the kind of thing they spent money on." },
        { kind = "say", text = "One. They had one High Tinker, and they voted for him. No kings. It works out cheaper." },
        { kind = "say", text = "That was Gelbin Mekkatorque. He'd been at school with the other fellow, Sicco Thermaplugg. They were best friends. He was wearing the spectacles Thermaplugg gave him when they graduated." },
        { kind = "say", text = "Then troggs. I haven't got a figure for the troggs. They came up through the floors, and people were too busy to count." },
        { kind = "say", text = "It went on for years. It's all in the reports. They've lost a level, they've got half of it back, could somebody please send bolts." },
        { kind = "say", text = "There's a note in one margin, asking if they ought to send to the dwarves for help. The answer's no. Lordaeron was burning, and Mekkatorque thought their friends had enough to do.", variants = {
          Dwarf = "There's a note in one margin, asking if they ought to send to us for help. We were up the road! The answer's no. Lordaeron was burning, and Mekkatorque thought we had enough to do.",
        } },
        { kind = "emote", text = "takes the spectacles off, cleans them, and puts them on again." },
        { kind = "say", text = "Thermaplugg had an idea. It was gas. It's heavier than air, he said, it'll go down and stay down, and we can all wait upstairs until the troggs are dead. He attached his workings." },
        { kind = "say", text = "They're beautiful workings. They're wrong, and he knew they were. I found the other sheet." },
        { kind = "note", text = "Do not slow down for the next line. Read it like a price." },
        { kind = "say", text = "Thirty in a hundred. That's what he'd really got. The gas would come up again, three gnomes in every ten would die, people would blame Mekkatorque, and there'd be a new election." },
        { kind = "say", text = "He'd underlined it." },
        { kind = "say", text = "They opened the valves." },
        { kind = "say", text = "How many do you think it was?" },
        { kind = "note", text = "Let them say a number. Do not react to any of them." },
        { kind = "emote", text = "turns over a page." },
        { kind = "say", text = "It was nearly eighty." },
        { kind = "say", text = "I went through it four times to see where. He'd carried a figure wrong, quite near the top. Anyone might have done it. He'd only had to ask somebody to look it over." },
        { kind = "say", text = "It annoyed the troggs." },
        { kind = "say", text = "The ones who could walk went over the snow to Ironforge, and the dwarves took them in. They've got them down in the books as guests. They write it in again every year.", variants = {
          Dwarf = "The ones who could walk came over the snow to Ironforge, and we took them in. We've got them down in the books as guests. We write it in again every year.",
        } },
        { kind = "say", text = "A lot of them couldn't walk, or the gas had made them into something that didn't care to leave. Thermaplugg's one of those. He's still down there and he's in charge, and I suppose on paper he won." },
        { kind = "say", text = "They're planning to go back. I've seen the budget. It's ambitious." },
        { kind = "emote", text = "folds the spectacles, and keeps hold of them." },
        { kind = "say", text = "I told her the sums were right. She thanked me, and she got up and opened the window." },
        { kind = "say", text = "They all do that, the ones who got out. It can be snowing. You won't get one of them to sit in a room with the window shut.", variants = {
          Gnome = "We all do that, the ones who got out. It can be snowing. You won't get anyone in my family to sit in a room with the window shut.",
        } },
      },
    },
  },
})
