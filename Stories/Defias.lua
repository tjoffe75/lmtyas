local _, ns = ...

-- Bundled lore retelling: the Stonemasons and the Defias Brotherhood (Westfall). Original
-- wording; facts from the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:defias",
  schema = 1,
  rev = 2,
  title = "The Stonemasons' Unpaid Debt",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "The builders who raised Stormwind from the ashes, the nobles who never paid them, and the red bandanas that came of it.",
    zones = { "Westfall", "Stormwind City", "Elwynn Forest", "The Deadmines" },
    faction = "Alliance",
    tone = "tragic",
    tags = { "defias", "betrayal", "bandits", "stormwind" },
    suits = { "Human", "Dwarf", "Alliance" },
  },
  background = {
    { heading = "Names", text = "Edwin VanCleef, chosen head of the Stonemasons.\nThe Stonemasons Guild, builders of the new Stormwind.\nThe Defias Brotherhood, the bandits who wear red bandanas.\nGryan Stoutmantle, the commander at Sentinel Hill.\nThe mason who tells it and his old master, invented for the tale." },
    { heading = "Places", text = "Stormwind City, rebuilt after the Second War.\nWestfall, poor farmland that is hard to guard.\nMoonbrook, a village above the old mines.\nThe Deadmines, the Brotherhood's hideout.\nSentinel Hill, where Westfall's defenders gather." },
    { heading = "Facts", text = "The Stonemasons rebuilt Stormwind after the Second War.\nThey fell into a dispute with the House of Nobles over their pay.\nThe guild broke apart and its members became the Defias Brotherhood.\nThe Brotherhood took to Westfall and made the Deadmines their base.\nThey wore red bandanas and built a great warship in secret.\nAdventurers sent from Sentinel Hill put an end to their plans in the Classic era." },
    { heading = "If asked...", text = "Were they in the right? \"About the bill? Yes. About the rest of it, no.\"\nWho started the riot? \"Forty people have told me. It was the fellow next to them.\"\nIs the Brotherhood gone? \"You still see the red about in Westfall.\"\nWhy red? \"Blood of the working man, VanCleef said. Dust, my master said.\"" },
    { heading = "Sources", text = "Defias Brotherhood - https://warcraft.wiki.gg/wiki/Defias_Brotherhood\nStonemasons Guild - https://warcraft.wiki.gg/wiki/Stonemasons_Guild\nEdwin VanCleef - https://warcraft.wiki.gg/wiki/Edwin_VanCleef\nDeadmines - https://warcraft.wiki.gg/wiki/Deadmines\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You are a mason, and you are still angry. Begin with the stone. You trust stone." },
        { kind = "emote", text = "picks up a rock, turns it over, and puts it back the right way up." },
        { kind = "say", text = "Next time you're in Stormwind, go down to the canal and try to get a fingernail in the joints of that wall. Go on. You won't." },
        { kind = "say", text = "That's guild work. The man who trained me laid some of it, and he'd walk you half across the city in the rain to show you which bit.", variants = {
          Dwarf = "That's guild work, and I'm a dwarf, and it hurts me to say it. The man who told me this had laid some of it, and he'd walk you half across the city in the rain to show you which bit.",
        } },
        { kind = "say", text = "The orcs had burned the place flat. People talk as if Stormwind had needed repairs. There wasn't a Stormwind. There was a field of black rubble with some people standing in it.", variants = {
          Horde = "We'd burned the place flat. I'm not going to dress it up. There wasn't a Stormwind any more. There was a field of black rubble with some people standing in it.",
        } },
        { kind = "say", text = "The Stonemasons put it back. The keep, the streets, those canals, years of it. Their man was Edwin VanCleef, and he'd be up on the scaffold in the wet with everyone else, so you couldn't even moan about him." },
        { kind = "say", text = "Then they were done. They cleaned their tools, and they sent in the bill." },
        { kind = "emote", text = "holds out an open hand, and waits a bit too long." },
        { kind = "say", text = "The House of Nobles said there'd been expenses. They were ever so pleased with the work. Could the guild perhaps come back about it in the spring?" },
        { kind = "say", text = "I've had that said to me over a garden wall, and I remember what it did to my stomach. That was for a garden wall." },
        { kind = "say", text = "They went down there to get it, the whole guild, and it went bad. There were windows broken. There was somebody dead at the end of it who'd had nothing to do with the money at all." },
        { kind = "say", text = "I don't know who threw what. I've met about forty people who were standing right next to him." },
        { kind = "say", text = "It suited the lords very well. They'd been attacked, hadn't they? The masons got marched out of the city they'd just built, and nobody ever did pay the bill." },
        { kind = "say", text = "They went to Westfall. Have you seen Westfall? There's nothing there to build. There's fields, and people with even less than you've got." },
        { kind = "say", text = "You can be right and hungry for about a year. Then you start stopping carts." },
        { kind = "emote", text = "pulls a red rag out of a pocket, and wipes their hands on it." },
        { kind = "say", text = "VanCleef gave out that the red was for the blood of working people. My old master said it was for keeping the dust out of your mouth." },
        { kind = "say", text = "They called themselves the Defias, and they went to ground in the old mines under Moonbrook. This is the part that gets me. They built a ship down there. In a cave! A great big warship, to sail on Stormwind with." },
        { kind = "say", text = "It'll have been the best thing any of them ever made, and they couldn't show it to a soul." },
        { kind = "say", text = "It was farmers paying for it by then, people with one cow. Gryan Stoutmantle up at Sentinel Hill had seen enough of that, and he sent some hard people down the mine to put a stop to it." },
        { kind = "say", text = "I'm not sorry they did. There were throats cut on that road. I'd only like to have seen what they'd have built next, if somebody had paid them." },
        { kind = "say", text = "My master never wore the red, and he never took another job from a lord. He did my mother's chimney, the winter I started with him, and he wouldn't hear about money." },
        { kind = "emote", text = "puts the rag away." },
        { kind = "say", text = "It draws beautifully." },
      },
    },
  },
})
