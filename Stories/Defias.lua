local _, ns = ...

-- Bundled lore retelling: the Stonemasons and the Defias Brotherhood (Westfall). Original
-- wording; facts from the cited warcraft.wiki.gg pages. Draft for owner review (04-07).
ns.Story.Register({
  id = "b:defias",
  schema = 1,
  rev = 1,
  title = "The Stonemasons' Unpaid Debt",
  start = "main",
  meta = {
    author = "tjoffe75",
    lang = "en",
    summary = "The builders who raised Stormwind from the ashes, the nobles who never paid them, and the red bandanas that came of it.",
    zones = { "Westfall", "Stormwind City", "Elwynn Forest" },
    faction = "Alliance",
    tone = "tragic",
    tags = { "defias", "betrayal", "bandits", "stormwind" },
    suits = { "Human", "Dwarf", "Alliance" },
  },
  background = {
    { heading = "Names", text = "Edwin VanCleef, the elected Guildmaster of the Stonemasons.\nThe Stonemasons Guild, builders of the new Stormwind.\nThe Defias Brotherhood, the bandits who wear red bandanas.\nGryan Stoutmantle, the commander at Sentinel Hill." },
    { heading = "Places", text = "Stormwind City, rebuilt after the Second War.\nWestfall, poor farmland that is hard to guard.\nMoonbrook, a village above the old mines.\nThe Deadmines, the Brotherhood's hideout.\nSentinel Hill, where Westfall's defenders gather." },
    { heading = "Facts", text = "The Stonemasons rebuilt Stormwind after the Second War.\nThey fell into a dispute with the House of Nobles over their pay.\nThe guild broke apart and its members became the Defias Brotherhood.\nThe Brotherhood took to Westfall and made the Deadmines their base.\nThey wore red bandanas and built a great warship in secret.\nAdventurers sent from Sentinel Hill put an end to their plans in the Classic era." },
    { heading = "If asked...", text = "Were they in the right? \"At the start, perhaps. By the end, I do not think so.\"\nWho started the riot? \"The tale does not agree, and I was not there.\"\nIs the Brotherhood gone? \"Red cloth still turns up in Westfall.\"\nWhy red? \"They said it stood for the blood of the common folk.\"" },
    { heading = "Sources", text = "Defias Brotherhood - https://warcraft.wiki.gg/wiki/Defias_Brotherhood\nStonemasons Guild - https://warcraft.wiki.gg/wiki/Stonemasons_Guild\nEdwin VanCleef - https://warcraft.wiki.gg/wiki/Edwin_VanCleef\nDeadmines - https://warcraft.wiki.gg/wiki/Deadmines\nRetold in original words for lmtyas by tjoffe75." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Steady and sad. This one is about a wrong that grew." },
        { kind = "emote", text = "sits down by the fire and turns a scrap of red cloth in their fingers." },
        { kind = "say", text = "Friends, you know the red bandana. Tonight I will tell you where it came from." },
        { kind = "say", text = "I had this from a mason at a roadside inn, a man who had it from his father." },
        { kind = "say", text = "When the Horde burned Stormwind, the city lay in rubble, and somebody had to build it again." },
        { kind = "say", text = "That somebody was the Stonemasons Guild, hard-handed folk who chose a man named Edwin VanCleef to lead them.", variants = {
          Dwarf = "My own kin say the masons were stonecutters at heart, and a dwarf knows that kind of pride.",
          Human = "My uncle swung a hammer in Stormwind, and he still says those walls were built with honest sweat.",
        } },
        { kind = "say", text = "Stone by stone they raised the keep, the streets and the great canals. They worked for years." },
        { kind = "anim", token = "POINT" },
        { kind = "say", text = "Then came the day to be paid, and the lords of the House of Nobles found reasons to pay nothing." },
        { kind = "say", text = "There were debts to count, they said, and costs, and the treasury was thin. The masons were told to wait." },
        { kind = "emote", text = "closes their hand around the cloth." },
        { kind = "say", text = "They waited, and nothing came, and the guild went to demand what was theirs." },
        { kind = "say", text = "What happened in the streets then is told a dozen ways. A riot, they say, and a death that never should have been." },
        { kind = "say", text = "I will not tell you who is to blame, for I was not there, and neither was anyone who tells it loudest." },
        { kind = "say", text = "But the crown chose to punish the workers, and sent them out of the city with their tools and their grievances." },
        { kind = "say", text = "They walked west to Westfall, where the land is poor and the soldiers are few." },
        { kind = "say", text = "Hungry men with a grudge will take what they cannot earn. That is how the Brotherhood began.", variants = {
          Horde = "In Orgrimmar they say Stormwind makes its own enemies. I will not argue it tonight.",
          Alliance = "A Stormwind guardsman told me this and would not look at me while he did.",
        } },
        { kind = "say", text = "They tied red cloth over their faces, to mean the blood of the common folk, and called themselves Defias." },
        { kind = "anim", token = "POINT" },
        { kind = "say", text = "Beneath the village of Moonbrook there are old mines, and in the Deadmines they made their den." },
        { kind = "say", text = "They say, down there, they built a great warship in secret, meant for the harbour of Stormwind." },
        { kind = "emote", text = "looks into the dark beyond the firelight." },
        { kind = "say", text = "Farmers in Westfall paid for it with their harvests, and travellers with their purses." },
        { kind = "say", text = "At last Gryan Stoutmantle at Sentinel Hill began sending brave strangers down into the mines." },
        { kind = "say", text = "The tale goes that the Brotherhood's plans ended there, in the dark, in the days we call the old ones." },
        { kind = "say", text = "I do not cheer when I tell it. They were builders once, and the walls of Stormwind still stand because of them.", variants = {
          Dwarf = "I do not cheer when I tell it. A dwarf respects any mason, and those walls still stand because of them.",
          Alliance = "I do not cheer when I tell it. Stormwind owes them for those walls, whatever came after.",
        } },
        { kind = "say", text = "Nothing is simple about a debt that is never paid. It can sour a whole kingdom." },
        { kind = "emote", text = "tucks the red cloth back into a pocket." },
        { kind = "say", text = "So when you see a red bandana in Westfall, remember that it was once a worker's cloth. Good night, friends." },
        { kind = "anim", token = "BOW" },
      },
    },
  },
})
