local _, ns = ...

-- Bundled lore retelling: Nat Pagle (Dustwallow Marsh). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:nat_pagle",
  schema = 1,
  rev = 1,
  title = "The Man Who Does Not Like Fishing",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "The best angler in the world sits on an island and claims he does not care for it. Tell it slowly. Slower than that.",
    zones = { "Dustwallow Marsh" },
    faction = "Neutral",
    tone = "humorous",
    tags = { "fishing", "nat pagle", "island", "short" },
    suits = { "Human", "Alliance", "Horde" },
  },
  background = {
    { heading = "Names", text = "Nat Pagle, a very famous fisherman." },
    { heading = "Places", text = "Nat's island, in the sea south of Theramore.\nDustwallow Marsh, the wet coast behind it." },
    { heading = "Facts", text = "Nat has fished for twenty or thirty years, and says that he does not much enjoy it.\nHe calls it a fine excuse for drinking.\nHe teaches people from the Alliance and the Horde alike.\nHe sends his pupils out for four rare fish, each on a different coast.\nHis lesson is that a master angler only has to be able to sit still." },
    { heading = "If asked...", text = "What are the four fish? \"One from Feralas, one from Desolace, one from Stranglethorn, one from the Swamp of Sorrows.\"\nWas that the whole lesson? \"I have thought of it every day since.\"\nDid you become a master? \"I became very good at sitting.\"" },
    { heading = "Sources", text = "Nat Pagle - https://warcraft.wiki.gg/wiki/Nat_Pagle\nNat Pagle, Angler Extreme - https://warcraft.wiki.gg/wiki/Nat_Pagle,_Angler_Extreme\nI Got Nothin' Left! - https://warcraft.wiki.gg/wiki/I_Got_Nothin'_Left!\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "The silences are the joke. Wherever it says to wait, wait longer than you want to." },
        { kind = "emote", text = "sits down, holds out an invisible fishing rod, and looks at the invisible water." },
        { kind = "note", text = "Wait. Do not explain. Someone will ask. Wait a little more." },
        { kind = "say", text = "I once went to see the greatest fisherman in the world." },
        { kind = "say", text = "He has an island south of Theramore. A small one. I rowed out to it. I said: master, teach me how you came to love fishing." },
        { kind = "say", text = "He thought about that for a while. Then he said: can't say I do." },
        { kind = "note", text = "Wait again. Nod slowly, as if it were very wise." },
        { kind = "say", text = "Thirty years, he had been at it. I asked him why, in that case. He held up a bottle, and looked at me, and put it down again." },
        { kind = "say", text = "So I sat down next to him. An orc was sitting on the other side. Nobody had told the orc and me that there was a war on, not on that island.", variants = {
          Orc = "So I sat down next to him. There was a human on the other side. Nobody had told us two that there was a war on, not on that island.",
        } },
        { kind = "emote", text = "moves over a little, to make room for someone who is not there." },
        { kind = "say", text = "After an hour I asked him what the secret was. He said that there were four fish I should catch first. On four coasts. In four corners of the world." },
        { kind = "say", text = "That took me half a year. I was bitten, and robbed, and very nearly married. I came back and laid all four of them at his feet." },
        { kind = "say", text = "And he looked them over, and he said that they were nice fish. Then he told me the secret. You want to hear it? Come closer." },
        { kind = "note", text = "Get them to lean in. Then go back to watching the water. This is the longest wait of all." },
        { kind = "emote", text = "watches the water." },
        { kind = "say", text = "That was it." },
        { kind = "say", text = "You sit down. You do nothing for a very long time. And most people can't. That was the whole of it, he said. The fish are only there to give you a reason." },
        { kind = "emote", text = "jerks the invisible rod suddenly, peers at the end of the line, and sighs." },
        { kind = "say", text = "Oh, well. Pass me that bottle, would you?" },
      },
    },
  },
})
