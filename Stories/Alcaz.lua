local _, ns = ...

-- Bundled lore retelling: Alcaz Prison (Dustwallow Marsh). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:alcaz",
  schema = 1,
  rev = 1,
  title = "What the Fisherman Heard at Alcaz",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "None of this is true. Somebody had it from a fisherman, and the fisherman denies it. But there was a voice behind the bars.",
    zones = { "Dustwallow Marsh", "Alcaz Prison" },
    faction = "Alliance",
    tone = "tragic",
    tags = { "alcaz", "king", "varian", "rumour", "dungeon", "short" },
    suits = { "Human", "Dwarf", "Alliance" },
  },
  background = {
    { heading = "Names", text = "Varian Wrynn, the king of Stormwind, who disappeared.\nThe Defias, bandits in red masks.\nAnduin, the king's son, who is still a boy.\nThe fisherman, his night at the bars and all the gossip are invented for the tale." },
    { heading = "Places", text = "Alcaz Island, off the coast of Dustwallow Marsh, north of Theramore.\nTheramore, where the king was going." },
    { heading = "Facts", text = "The king set out for Theramore, to talk with Jaina Proudmoore about the Horde and the Alliance. He was taken on the way by the Defias.\nRumour said that he was held on Alcaz Island.\nHe is believed to have died trying to escape from there.\nThere are naga around the island, and a prison under the old keep.\nThis tale never says who the prisoner was. Let it stay that way." },
    { heading = "If asked...", text = "Was it the king? \"I told you that it is not true.\"\nWhat does Stormwind say? \"Stormwind says that the boy rules, with good advisers. It says that very quickly.\"\nDid the fisherman go back? \"He says not. But he buys more bread than one man can eat.\"" },
    { heading = "Sources", text = "Alcaz Island - https://warcraft.wiki.gg/wiki/Alcaz_Island\nAlcaz Prison - https://warcraft.wiki.gg/wiki/Alcaz_Prison\nVarian Wrynn - https://warcraft.wiki.gg/wiki/Varian_Wrynn\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You do not believe a word of it yourself. Keep that up as long as you can." },
        { kind = "say", text = "This is not true. I want that said first. I have it from a man who had it from a fisherman, and the fisherman denies it." },
        { kind = "say", text = "He had put out his nets by Alcaz, the island north of Theramore. Nobody fishes there. There are naga in the water, and men in red masks on the land. But the fish are large." },
        { kind = "say", text = "And in the night he heard a voice, from behind some bars, low down by the water. It was a prisoner, counting his steps. Nine one way, and nine back." },
        { kind = "say", text = "Now, who would keep a prisoner out there? It must cost a fortune. You would not do it for a thief." },
        { kind = "say", text = "He told that in a tavern in Theramore. And somebody said: well, you know who is missing. And everyone in the room looked down into their ale." },
        { kind = "emote", text = "looks down into an empty cup." },
        { kind = "say", text = "Because the king of Stormwind sailed for Theramore once, to talk about peace. He never came. At first they said in Stormwind that he was delayed. Now they say less.", variants = {
          Human = "Because our king sailed for Theramore once, to talk about peace. He never came. At first they told us that he was delayed. Now they tell us less.",
        } },
        { kind = "say", text = "Some say that he tried to get away, and died. They are quite sure of it. They know a man who saw the shirt. And others say that it was a different man in that shirt." },
        { kind = "say", text = "Some say the red masks took him for the gold. And others ask who paid the red masks. And then somebody always says that it is late, and goes home." },
        { kind = "say", text = "So I went and found the fisherman. I bought him an ale, and he denied it. I bought him four, and he denied it a little less." },
        { kind = "say", text = "He had rowed closer, he said. He was afraid, but he had some bread with him. So he held it in between the bars. And a hand took it." },
        { kind = "say", text = "I asked him: did he wear a ring? Did he have a scar? Did he say that he was the king?" },
        { kind = "note", text = "Slowly now. This is where you stop not believing it." },
        { kind = "say", text = "No, he said. He thanked me for the bread. And then he asked if I had been in Stormwind lately. And if I had seen a boy there, a fair one, about ten years old. And if he looked well." },
        { kind = "say", text = "That was all. It can have been anyone. There are many men who have a boy in Stormwind." },
        { kind = "say", text = "You are going out there on some other business, I understand. And I have told you that it is not true. But take some bread with you." },
      },
    },
  },
})
