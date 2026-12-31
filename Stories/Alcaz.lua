local _, ns = ...

-- Bundled lore retelling: Alcaz Prison (Dustwallow Marsh). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:alcaz",
  schema = 1,
  rev = 2,
  title = "What the Fisherman Heard at Alcaz",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "A baker in Theramore notices who buys what. A fisherman on his own has started to buy too much white bread, and he goes red when asked.",
    zones = { "Dustwallow Marsh", "Alcaz Prison" },
    faction = "Alliance",
    tone = "tragic",
    tags = { "alcaz", "king", "varian", "rumour", "dungeon", "short" },
    suits = { "Human", "Dwarf", "Alliance" },
  },
  background = {
    { heading = "Names", text = "Varian Wrynn, the king of Stormwind, who disappeared.\nThe Defias, bandits in red masks.\nAnduin, the king's son, who is still a boy.\nThe baker, the fisherman and his night at the bars, and all the gossip are invented for the tale." },
    { heading = "Places", text = "Alcaz Island, off the coast of Dustwallow Marsh, north of Theramore.\nTheramore, where the king was going." },
    { heading = "Facts", text = "The king set out for Theramore, to talk with Jaina Proudmoore about the Horde and the Alliance. He was taken on the way by the Defias.\nRumour said that he was held on Alcaz Island.\nHe is believed to have died trying to escape from there.\nThere are naga around the island, and a prison under the old keep.\nThis tale never says who the prisoner was. Let it stay that way." },
    { heading = "If asked...", text = "Was it the king? \"I only know what he likes to eat.\"\nWhat does Stormwind say? \"They say the boy rules, and that he has good advisers. They say it very fast.\"\nDid the fisherman go back? \"He's in every other day. I've stopped asking about the gulls.\"" },
    { heading = "Sources", text = "Alcaz Island - https://warcraft.wiki.gg/wiki/Alcaz_Island\nAlcaz Prison - https://warcraft.wiki.gg/wiki/Alcaz_Prison\nVarian Wrynn - https://warcraft.wiki.gg/wiki/Varian_Wrynn\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You are a baker, and you know what everybody in town eats. Cheerful, exact about loaves, and in no hurry to say what you think." },
        { kind = "emote", text = "breaks a loaf in half, and passes the pieces round in both directions." },
        { kind = "say", text = "You can't hide anything from a baker. I had the shop on the corner in Theramore. I knew who was courting, and I knew who'd been thrown out, and I knew it by the rolls." },
        { kind = "say", text = "Now there's a fisherman who lives down by the wall. He's on his own. One small brown, every other day, for six years. Then one Monday he comes in and asks for two large white." },
        { kind = "say", text = "I said, \"Company?\" He went the colour of the dough. He said it was for the gulls." },
        { kind = "say", text = "White, mind you. For gulls. The week after, he asked me for one with raisins." },
        { kind = "note", text = "Eat a bit. Let them wonder along with you." },
        { kind = "say", text = "I know where he puts his nets out. He goes up by Alcaz, the island to the north. It's got naga all round it, and it's got fellows on it who wear red masks. Anyone sensible stays away. The fish are enormous." },
        { kind = "say", text = "There's a prison on that island, under the old keep. I sold those masked gentlemen some biscuit once, and I counted it up for them. Thirty guards. It came to thirty and one." },
        { kind = "say", text = "Thirty men, a boat, an island. What would that cost, to keep one person? I'm a tradesman. You don't spend that on a burglar." },
        { kind = "emote", text = "wipes a knife, and lays it down very straight." },
        { kind = "say", text = "Somebody said as much in the tavern. \"Well,\" he said, \"we all know who's gone missing.\" You never saw so many people take an interest in the bottom of a cup." },
        { kind = "say", text = "The King of Stormwind was coming here to Theramore, you see. He was coming to talk about peace with the orcs. I had the order for the banquet. Four hundred seed rolls. I made them, too, and we were eating them for a week.", variants = {
          Human = "Our own king was coming to Theramore, you see. He was coming to talk about peace with the orcs. I had the order for the banquet. Four hundred seed rolls. I made them, too. I cried into some of them, I'm not ashamed of it.",
        } },
        { kind = "say", text = "They told us that he'd been held up. Later they told us he'd tried to escape from somewhere and drowned, and there'd been a shirt found. I've heard about that shirt from four different people. It's been four different colours." },
        { kind = "say", text = "The fisherman came in on the Friday. I'd shut the door behind him before he knew it. I gave him a cup of tea. I said, \"Who's eating my bread?\"" },
        { kind = "say", text = "He said no one was. He drank that, and I gave him another." },
        { kind = "say", text = "There'd been a voice, he said. He was right in under the wall of the keep, after eels, and there's a grating down there by the water. Someone was walking up and down behind it and counting. It was nine, and turn, and nine." },
        { kind = "say", text = "He'd had half a small brown in his pocket. He was frightened out of his wits, and he held it in through the bars. A hand came and took it." },
        { kind = "say", text = "I said, was there a ring on it? Was there a scar? Did he tell you who he was?" },
        { kind = "note", text = "Slowly now. You had been enjoying yourself, up to here." },
        { kind = "say", text = "He said, \"He told me thank you.\" He said he hadn't expected that. \"He asked if I'd been over to Stormwind lately. He wanted to know if I'd seen a boy. A fair one, he'd be ten or so. He wanted to know if he was eating.\"" },
        { kind = "say", text = "It might be anybody. There must be a thousand men with a boy in Stormwind." },
        { kind = "say", text = "I stopped charging him for the white." },
        { kind = "emote", text = "wraps what is left of the loaf in a cloth, and ties a knot in it." },
        { kind = "say", text = "You said you were going out that way on business, didn't you? I didn't hear that. This one keeps for a week. It's got raisins in." },
      },
    },
  },
})
