local _, ns = ...

-- Bundled lore retelling: Abercrombie the Embalmer and Stitches (Duskwood). Original wording;
-- facts from the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:abercrombie",
  schema = 1,
  rev = 2,
  title = "A Few Small Errands for a Lonely Man",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "A helpful young traveller runs errands for a hermit in Duskwood. Thread, liquor, ribs. It is all quite innocent.",
    zones = { "Duskwood" },
    faction = "Alliance",
    tone = "humorous",
    tags = { "duskwood", "abomination", "darkshire", "black humour" },
    suits = { "Human", "Alliance" },
  },
  background = {
    { heading = "Names", text = "Abercrombie, a hermit, also called the Embalmer.\nEliza, his dead wife.\nMadame Eva, the fortune teller of Darkshire.\nBlind Mary, a ghost with lovely hair.\nLord Ello Ebonlocke, mayor of Darkshire.\nStitches, the present.\nThe young man and the parent who tells it, invented for the tale." },
    { heading = "Places", text = "Raven Hill Cemetery, with Abercrombie's shack beside it.\nDarkshire, the last lit town in Duskwood." },
    { heading = "Facts", text = "Abercrombie was a kindly alchemist until his wife died.\nHe gave her his own heart by dark magic. She rose, hungry, and he had to keep her buried.\nHe asked travellers for ghost hair thread, zombie juice, ghoul ribs and a crate held by ogres.\nHe sent them to the mayor with a note.\nFrom all this he had sewn an abomination, and it walked on Darkshire.\nThe Night Watch and some travellers brought it down." },
    { heading = "If asked...", text = "What did the note say? \"He never told me! I expect it was a thank you.\"\nWas he always like that? \"Such a gentleman? I'd think it was how he was brought up.\"\nWhat became of the young man? \"He's at the stables. He's ever so careful now about who he helps, and I do think it's a pity.\"" },
    { heading = "Sources", text = "Abercrombie - https://warcraft.wiki.gg/wiki/Abercrombie\nStitches - https://warcraft.wiki.gg/wiki/Stitches\nEliza - https://warcraft.wiki.gg/wiki/Eliza\nBlind Mary - https://warcraft.wiki.gg/wiki/Blind_Mary\nMadame Eva - https://warcraft.wiki.gg/wiki/Madame_Eva\nGhoulish Effigy - https://warcraft.wiki.gg/wiki/Ghoulish_Effigy\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You are the proud mother, or father, of the young man in this story. You do not see what is wrong. You really do not." },
        { kind = "emote", text = "gets out some mending, and smiles round at everybody." },
        { kind = "say", text = "I'm not one to boast, but my boy's got a heart of gold. I always say, you can teach them their letters, but you can't teach them to be helpful." },
        { kind = "say", text = "He was going through Duskwood, and he saw a light by the graveyard, and he thought, there's somebody all on their own there. Well, he knocked! He's like that." },
        { kind = "say", text = "It was an old gentleman, a Mr Abercrombie. Beautiful manners. He told my boy that he hardly ever got visitors, and the ones he did get weren't very talkative." },
        { kind = "note", text = "Say that as something sweet." },
        { kind = "say", text = "He sewed, you see, for a hobby, and he'd run out of thread. My boy went all the way into Darkshire for it. They have to make that thread up specially. It's ghost's hair. You couldn't get it round here." },
        { kind = "say", text = "And my boy did say, is that not a bit strong, for sewing? He takes an interest. And the old gentleman said that it'd have a lot to hold.", variants = {
          Dwarf = "And my boy did say, is that not a bit strong, for sewing? He's adopted, he gets that from us. And the old gentleman said that it'd have a lot to hold.",
        } },
        { kind = "emote", text = "bites off the thread, and holds the mending up to the light." },
        { kind = "say", text = "Then it turned chilly, and he fancied a drop of something. My boy got it from the inn. Zombie juice, they call it. The landlord had to blow the dust off. He said they'd never sold one before." },
        { kind = "anim", token = "NOD" },
        { kind = "say", text = "And then it was ribs. He was going to make a scarecrow, to keep the ghouls away. I thought that was sensible. My boy asked him how many a scarecrow wants, and he said seven, straight off, like that. You could tell he'd made them before." },
        { kind = "say", text = "He'd had his tools pinched, too. It was ogres. My boy got them all back for him, every saw." },
        { kind = "emote", text = "counts on their fingers: thread, a bottle, ribs, saws. Smiles, and goes back to the mending." },
        { kind = "note", text = "By now somebody will be groaning. Ask them if they are comfortable." },
        { kind = "say", text = "He used to talk about his wife. Eliza. \"I gave her my heart,\" he said. You don't hear men say that now, do you? My boy asked if he could meet her." },
        { kind = "say", text = "He said not before she'd eaten." },
        { kind = "say", text = "Then there was a letter to go to the mayor. He'd made him a present, he said, it was to be a surprise. He'd been working on it the whole time! And my boy had helped, so he was ever so pleased to be the one to take the note." },
        { kind = "say", text = "He told me he could hear somebody on the road behind him all the way to Darkshire. Somebody big. He held a gate open for them." },
        { kind = "emote", text = "thumps one fist on the ground, slowly. Once. Twice." },
        { kind = "say", text = "I don't care for that mayor. My boy gave him the letter, and he read it, and he went a nasty colour, and he said, \"Who's been helping him?\" Just like that. No thank you." },
        { kind = "note", text = "Leave the longest silence of the evening here. Go on mending." },
        { kind = "anim", token = "SHY" },
        { kind = "say", text = "Of course my boy said, \"I have, sir.\"" },
        { kind = "say", text = "It was called Stitches, the present. It did knock over some lamps. It took the whole of the Watch to get it to lie down, and my boy was right there at the front, helping. He said sorry to it every time he hit it.", variants = {
          Alliance = "It was called Stitches, the present. It did knock over some lamps. The Night Watch are brave lads, and it took every one of them to get it to lie down. My boy was at the front. He said sorry to it every time he hit it.",
        } },
        { kind = "say", text = "He's never been asked back there, and I think that's a shame." },
        { kind = "emote", text = "tugs at the finished seam, to see if it will hold." },
        { kind = "say", text = "He's working at the stables now. They say he asks a great many questions. I told him, there's a nice old lady down our lane who wants a hole dug, and do you know, he asked her what for?" },
      },
    },
  },
})
