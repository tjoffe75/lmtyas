local _, ns = ...

-- Bundled lore retelling: Ragefire Chasm (Orgrimmar). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:ragefire",
  schema = 1,
  rev = 1,
  title = "The Polite Man by the Cave",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "Under Orgrimmar there is a cult, and beside the cave there is a tent. The man in the tent is so very worried.",
    zones = { "Orgrimmar", "Ragefire Chasm" },
    faction = "Horde",
    tone = "eerie",
    tags = { "orc", "warlock", "cult", "burning blade", "dungeon", "short" },
    suits = { "Orc", "Troll", "Horde" },
  },
  background = {
    { heading = "Names", text = "Neeru Fireblade, a warlock with a tent in the Cleft of Shadow.\nThe Searing Blade, the cult in the caves under the city.\nThe Burning Blade, the larger cult that Neeru leads in secret.\nThrall, the Warchief.\nThe cobbler, an invented figure of the tale." },
    { heading = "Places", text = "The Cleft of Shadow, the darkest part of Orgrimmar.\nRagefire Chasm, the hot caves below it." },
    { heading = "Facts", text = "The Searing Blade hide in Ragefire Chasm and plan to bring down the Horde.\nNeeru says that he uses his art only against demons.\nIn secret he leads the Burning Blade, and the Searing Blade serve the same masters.\nHe sends Thrall's loyal fighters into the caves, to be rid of them and to test the cult.\nThrall knows whom Neeru serves. Neeru does not know that he knows." },
    { heading = "If asked...", text = "Why does Thrall not seize him? \"He wants to know who else comes to that tent.\"\nAre there only cultists down there? \"There are troggs, too. They were there first, and they are not happy either.\"\nDid the cobbler get a reward? \"Yes. He was told to say nothing.\"" },
    { heading = "Sources", text = "Ragefire Chasm - https://warcraft.wiki.gg/wiki/Ragefire_Chasm\nNeeru Fireblade - https://warcraft.wiki.gg/wiki/Neeru_Fireblade\nSearing Blade - https://warcraft.wiki.gg/wiki/Searing_Blade\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Tell it low, like gossip. The danger in this one is the polite man, not the cave." },
        { kind = "say", text = "Who sent you to Ragefire? No, do not tell me. I can guess. It was the polite one, with the tent beside the cave." },
        { kind = "say", text = "Neeru Fireblade, he is called. He is a warlock, and he is terribly sorry about it. He only uses his art against demons, he says. Ask him. He will tell you for an hour." },
        { kind = "say", text = "And right under his feet, in the hot dark, there is a cult. The Searing Blade. They pray to demons below Orgrimmar, and they mean to see it burn.", variants = {
          Horde = "And right under his feet, in the hot dark, there is a cult. The Searing Blade. They pray to demons below our own beds, and they mean to see the city burn.",
        } },
        { kind = "say", text = "Everyone is shocked, and Neeru most of all. So he stands there by his tent, and when some young fighter comes along he says: brave one, would you go down there for me?" },
        { kind = "emote", text = "puts a hand on their heart and looks deeply worried." },
        { kind = "say", text = "And they go. Some come up again with a cultist's head, and he thanks them warmly. Some do not come up, and he shakes his head. Such a waste, he says." },
        { kind = "say", text = "Now, there was a cobbler who had his bench across from that tent. He sat there a whole summer, mending boots. And he began to count." },
        { kind = "say", text = "When the young ones died, the Warchief had fewer friends. When the cultists died, well. Then somebody knew which of them had been too weak." },
        { kind = "say", text = "And he saw who came to that tent after dark, and how low they bowed. They were his. The cult in the cave was his, and so was a much larger one that nobody had found." },
        { kind = "say", text = "So the cobbler put down his boots, and ran to the Warchief's hall. He was shaking. He told the guard all of it. And the guard listened, and nodded, and said: yes. We know." },
        { kind = "emote", text = "opens their mouth, and closes it again." },
        { kind = "say", text = "Thrall knows. He has known for a long time. He lets the man keep his tent, because a snake on the doorstep is better than a snake you have to look for." },
        { kind = "say", text = "So Neeru smiles at the Warchief, and thinks him a fool. And the Warchief smiles at Neeru. And nobody mentions it to the young ones in the middle." },
        { kind = "note", text = "Look at the ones who are going in." },
        { kind = "say", text = "Go down there, if you have given your word. They are a bad lot, and somebody has to." },
        { kind = "say", text = "But when you come up again he will be standing by his tent, and he will ask you how it went. Look at his face before you answer. See if he is counting." },
      },
    },
  },
})
