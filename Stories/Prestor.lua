local _, ns = ...

-- Bundled lore retelling: Katrana Prestor and the missing king (Stormwind City). Original
-- wording; facts from the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:prestor",
  schema = 1,
  rev = 1,
  title = "The Lady at the King's Ear",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "The king has been lost for years, the council is polite, and the bad news never gets through. Who is that lovely lady by the throne?",
    zones = { "Stormwind City", "Burning Steppes" },
    faction = "Alliance",
    tone = "eerie",
    tags = { "stormwind", "onyxia", "court", "secret", "dragon" },
    suits = { "Human", "Alliance" },
  },
  background = {
    { heading = "Names", text = "Katrana Prestor, a noblewoman at court.\nVarian Wrynn, the king who vanished.\nAnduin, his son, a boy of ten on the throne.\nBolvar Fordragon, who rules in the boy's name.\nMarshal Windsor, a soldier who asked questions.\nThe maid, an invented figure of the tale." },
    { heading = "Places", text = "Stormwind Keep, with its throne room.\nThe Burning Steppes, where Windsor's trail ends." },
    { heading = "Facts", text = "The king was on his way to Theramore when he was taken.\nLady Prestor advises both the boy and Bolvar. Help for the villages is always refused.\nShe is Onyxia, daughter of Deathwing. The court does not know it.\nShe turned the nobles against the stonemasons, and a queen died of it.\nWindsor found out, and was captured by the Dark Irons." },
    { heading = "If asked...", text = "Is it true? \"It is only a story. I would never say such a thing about a lady.\"\nWhy does nobody notice? \"Would you? She has excellent manners.\"\nWhat became of Windsor? \"The last I heard, he was in a cell under a mountain, and still knew.\"" },
    { heading = "Sources", text = "Onyxia - https://warcraft.wiki.gg/wiki/Onyxia\nVarian Wrynn - https://warcraft.wiki.gg/wiki/Varian_Wrynn\nReginald Windsor - https://warcraft.wiki.gg/wiki/Reginald_Windsor\nBolvar Fordragon - https://warcraft.wiki.gg/wiki/Bolvar_Fordragon\nThe Missing Diplomat - https://warcraft.wiki.gg/wiki/The_Missing_Diplomat\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Tell this one like gossip, with your head down. Stop talking whenever somebody walks past." },
        { kind = "emote", text = "looks over both shoulders, then beckons everyone closer." },
        { kind = "say", text = "You did not hear this from me. In fact, you did not hear it. We are talking about the weather." },
        { kind = "say", text = "You know that the king of Stormwind went on a journey, and did not arrive. That is years ago. They still set a plate for him.", variants = {
          Human = "You know that our king went on a journey, and did not arrive. That is years ago. They still set a plate for him.",
        } },
        { kind = "say", text = "There is a boy on the throne. His feet do not reach the floor. Beside him stands Bolvar, a good man, and he rules until the boy is grown." },
        { kind = "say", text = "And on the other side stands a lady. Tall, black hair, very fine hands. Lady Prestor. She does not rule. She only leans down now and then, and whispers." },
        { kind = "emote", text = "leans over to a neighbour, whispers nothing at all, and smiles." },
        { kind = "say", text = "Now I knew a girl who used to carry the coal up to those rooms. Nobody looks at the girl with the coal. So she saw a thing or two." },
        { kind = "say", text = "She saw a rider come in from Redridge, grey with dust. Orcs in the hills, he said. The town will not last. And Bolvar reached for his gloves." },
        { kind = "say", text = "And the lady said: are we quite sure? It would be a pity to frighten people. And Bolvar stopped, and he rubbed his forehead. He put his gloves down again." },
        { kind = "note", text = "Rub your own forehead as you say it, as if you had forgotten something." },
        { kind = "say", text = "It was the same with Duskwood. The same with Westfall. A letter would come, begging for soldiers. She would read it, and sigh, and say that it was sad." },
        { kind = "say", text = "And then she handed it to the girl with the coal." },
        { kind = "emote", text = "drops something small into the fire, and watches it burn." },
        { kind = "say", text = "So the girl read a few of those on the stairs. She was no fool. She thought: this lady is lazy, or she is cruel. It took her a whole winter to think of the third thing." },
        { kind = "say", text = "It began with the fire. The lady always had a fire, even in July. She sat closer to it than you can bear. Once a coal fell out on the rug." },
        { kind = "say", text = "And the lady bent down and picked it up. With her fingers. She put it back, and went on with her letter." },
        { kind = "note", text = "Leave a pause. Do not explain it." },
        { kind = "say", text = "And there were the mirrors. She had none. And there was the cat. That cat was afraid of nothing, but it would not cross her floor." },
        { kind = "say", text = "And one evening the lamp stood behind her. The girl looked up from the grate, and she saw the shadow on the wall. It did not have fine hands." },
        { kind = "emote", text = "raises both arms a little, and lets them hang there, bent, like something folded." },
        { kind = "say", text = "She dropped the bucket. And the lady turned her head and looked at her, for the first time in all those months. Clumsy, she said, quite kindly." },
        { kind = "say", text = "My friend left the city that same night. She did not go back for her wages." },
        { kind = "say", text = "Now there was a soldier once who worked it out as well. Marshal Windsor. An honest man, and no coal girl. He went east to find the proof, and he found it." },
        { kind = "say", text = "He is somewhere under Blackrock now, in the dark, in irons. And the lady was so sorry to hear it. She wore black. It suits her.", variants = {
          Dwarf = "He is somewhere under Blackrock now, in irons. The Dark Irons have him. And the lady was so sorry to hear it. She wore black. It suits her.",
        } },
        { kind = "say", text = "I do not say what she is. I only say that there are old tales of beasts who learned to walk like us. They did it to come in by the front door." },
        { kind = "note", text = "Look at somebody you do not know well. Hold it a moment too long." },
        { kind = "say", text = "So next time you wonder why nobody comes, when you have written and written, think of a warm room, high up, and a lovely voice." },
        { kind = "emote", text = "sits up suddenly, and speaks loudly to no one in particular." },
        { kind = "say", text = "And so I said to him, it looks like rain!" },
      },
    },
  },
})
