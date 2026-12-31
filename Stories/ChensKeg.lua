local _, ns = ...

-- Bundled lore retelling: Chen Stormstout's lost keg (The Barrens). Original wording; facts from
-- the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:chens_keg",
  schema = 1,
  rev = 2,
  title = "An Empty Keg in the Barrens",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "A traveller finds a barrel in the dust, with a name on it. It is quite empty. He takes it up as a holy quest.",
    zones = { "The Barrens" },
    faction = "Horde",
    tone = "humorous",
    tags = { "beer", "pandaren", "barrens", "ratchet", "short" },
    suits = { "Orc", "Tauren", "Horde" },
  },
  background = {
    { heading = "Names", text = "Chen Stormstout, a wandering brewer of the pandaren.\nRexxar, whom he once travelled with.\nBrewmaster Drohn, an orc in Ratchet.\nThe cooper who tells it, invented for the tale." },
    { heading = "Places", text = "The Barrens, dry from end to end.\nRatchet, the goblin harbour." },
    { heading = "Facts", text = "Chen travelled with Rexxar and fought beside the Horde.\nHis empty kegs lie about in the Barrens.\nA plate on the keg wishes that his spirit may be raised.\nDrohn knows the recipe, which Chen taught to his old master.\nNobody in the Barrens knows where Chen is now." },
    { heading = "If asked...", text = "What is a pandaren? \"A round fellow with fur all over. Drohn told me. He'd had a mug of it, mind.\"\nIs he dead? \"The keg was empty and the plug was in. That's a tidy man, gone for hops.\"\nWhat does it taste of? \"I remember all of it, up to the Friday.\"" },
    { heading = "Sources", text = "Chen's Empty Keg - https://warcraft.wiki.gg/wiki/Chen's_Empty_Keg\nChen Stormstout - https://warcraft.wiki.gg/wiki/Chen_Stormstout\nBrewmaster Drohn - https://warcraft.wiki.gg/wiki/Brewmaster_Drohn\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You are a cooper. You make barrels. You think very little of people who only care what is in them, and you are about to be shaken." },
        { kind = "emote", text = "raps on a log with one knuckle, listens, and shakes their head at it." },
        { kind = "say", text = "Forty years I've made barrels, and I've never once been thanked for one. People thank the brewer. Try carrying it home in your hat, I say." },
        { kind = "say", text = "I was walking across the Barrens in August. It's all dust. I'd run out of water on the second day, and I'd started having words with my left boot." },
        { kind = "say", text = "There was a barrel, lying there. I'll tell you what I saw first. It was oak, quarter-sawn. Six hoops, hand-beaten. It had been out in that sun for years, and I couldn't have got a hair in between those staves." },
        { kind = "emote", text = "runs one hand along the side of a barrel that is not there." },
        { kind = "say", text = "I had a cry. I don't mind saying it. Then I remembered I was dying, and I pulled the plug." },
        { kind = "emote", text = "tips an invisible barrel over their open mouth, and waits." },
        { kind = "say", text = "It was bone dry.", variants = {
          Tauren = "It was bone dry. My grandmother used to say that the plains are testing you. I told the plains what I thought of the question.",
        } },
        { kind = "say", text = "There was a small brass plate. \"Chen Stormstout.\" There was a bit underneath about keeping your spirits up. I thought, well, he's a comedian, and I went to put the plug back." },
        { kind = "say", text = "That's how I came to get my nose near the hole." },
        { kind = "note", text = "Close your eyes and breathe in. Take as long as you like." },
        { kind = "say", text = "I've always said it's the barrel that matters. I want you to know that I've always said that." },
        { kind = "say", text = "There was honey. There was smoke. There was that smell when it rains on a tent, and you're in the tent. I was on my knees with my face in a barrel for I couldn't say how long, and a zebra came to have a look." },
        { kind = "say", text = "I put it on my back and went to find him. I walked past two wells. I'd forgotten I wanted one." },
        { kind = "say", text = "I asked a centaur. I asked a harpy, and she'd have told me, I think, if I hadn't been in her nest. I ended up in Ratchet, on the coast, and there's an orc brews there, name of Drohn. He saw what I was carrying and he took his hat off." },
        { kind = "say", text = "\"Chen!\" he said. \"He came through with Rexxar. Round fellow, fur all over. Fights like a landslide, and he doesn't spill.\" I asked where he'd gone. Drohn looked out over the plains." },
        { kind = "say", text = "He said, \"He'd run out of hops.\"" },
        { kind = "anim", token = "LAUGH" },
        { kind = "say", text = "He'd left the recipe behind. They let me have one mug. I remember all of it. I remember putting the mug down. It was a Tuesday then, and the next thing I know about is Friday." },
        { kind = "say", text = "I'd bought the brewery a new sign. I'd hugged a goblin, there were witnesses." },
        { kind = "emote", text = "raps on the log again, a bit more kindly." },
        { kind = "say", text = "I make them for Drohn now. I do him a good price. If you come across one of the old ones out there, don't kick it, it's a lovely bit of work. You might just put your nose in." },
      },
    },
  },
})
