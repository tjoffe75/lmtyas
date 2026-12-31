local _, ns = ...

-- Bundled lore retelling: Nat Pagle (Dustwallow Marsh). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:nat_pagle",
  schema = 1,
  rev = 2,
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
    { heading = "Names", text = "Nat Pagle, a very famous fisherman.\nThe visitor and the other fellow on the island, invented for the tale. So is most of what little Nat says." },
    { heading = "Places", text = "Nat's island, in the sea south of Theramore.\nDustwallow Marsh, the wet coast behind it." },
    { heading = "Facts", text = "Nat has fished for twenty or thirty years, and says that he does not much enjoy it.\nHe calls it a fine excuse for drinking.\nHe teaches people from the Alliance and the Horde alike.\nHe sends his pupils out for four rare fish, each on a different coast.\nHis lesson is that a master angler only has to be able to sit still." },
    { heading = "If asked...", text = "What are the four fish? \"One's in Feralas. One's in Desolace. One's in Stranglethorn. One's in the Swamp of Sorrows.\"\nWas that the whole lesson? \"Yes.\"\nDid you become a master? \"I've got a good chair.\"" },
    { heading = "Sources", text = "Nat Pagle - https://warcraft.wiki.gg/wiki/Nat_Pagle\nNat Pagle, Angler Extreme - https://warcraft.wiki.gg/wiki/Nat_Pagle,_Angler_Extreme\nI Got Nothin' Left! - https://warcraft.wiki.gg/wiki/I_Got_Nothin'_Left!\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Say as little as you can. Wherever it says to wait, wait longer than you want to." },
        { kind = "emote", text = "sits down, holds out an invisible fishing rod, and looks at the invisible water." },
        { kind = "note", text = "Wait. Do not explain. Someone will ask. Wait a little more." },
        { kind = "say", text = "I went to see Nat Pagle once." },
        { kind = "say", text = "Best fisherman there is. He's got an island, south of Theramore. I rowed." },
        { kind = "say", text = "I said, master, how did you come to love fishing?" },
        { kind = "note", text = "Wait. Nod slowly, as if it were very wise." },
        { kind = "say", text = "He said, \"Can't say I do.\"" },
        { kind = "say", text = "Thirty years he'd been at it. I asked him why, then. He held up a bottle." },
        { kind = "say", text = "I sat down. There was an orc on the other side of him. There's a war on, I believe. It didn't come up.", variants = {
          Orc = "I sat down. There was a human on the other side of him. There's a war on, I believe. It didn't come up.",
        } },
        { kind = "emote", text = "moves over a little, to make room for someone who is not there." },
        { kind = "say", text = "After an hour or so I asked him what the secret was. He told me to go and catch four fish. They were on four different coasts." },
        { kind = "say", text = "It took me half a year. I got bitten. I got robbed. I very nearly got married. I came back and I put all four of them down in front of him." },
        { kind = "say", text = "\"Nice fish,\" he said." },
        { kind = "say", text = "Then he told me the secret. Do you want it? You'll have to come closer." },
        { kind = "note", text = "Get them to lean in. Then go back to watching the water. This is the longest wait of all." },
        { kind = "emote", text = "watches the water." },
        { kind = "say", text = "That was it." },
        { kind = "say", text = "The other fellow had been there since the spring. He said you stop minding." },
        { kind = "emote", text = "jerks the rod suddenly, peers at the end of the line, and sighs." },
        { kind = "say", text = "Boot." },
      },
    },
  },
})
