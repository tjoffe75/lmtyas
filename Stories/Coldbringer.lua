local _, ns = ...

-- Bundled lore retelling: Razorfen Downs (The Barrens). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:coldbringer",
  schema = 1,
  rev = 3,
  title = "Three Promises, All of Them Kept",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "A polite stranger promised the quilboar three things, and he kept his word.",
    zones = { "The Barrens", "Thousand Needles", "Razorfen Downs" },
    faction = "Neutral",
    tone = "eerie",
    tags = { "lich", "scourge", "quilboar", "bargain", "dungeon", "short" },
    suits = { "Tauren", "Orc", "Scourge" },
  },
  background = {
    { heading = "Names", text = "Amnennar the Coldbringer, a lich of the Scourge.\nThe quilboar of Razorfen Downs.\nBelnistrasz, a stranger who wants to stop it.\nThe lawyer who tells it, the class and the three promises in these words are invented for the tale." },
    { heading = "Places", text = "Razorfen Downs, the old burial ground of the quilboar, by the edge of Thousand Needles." },
    { heading = "Facts", text = "Amnennar stayed in Kalimdor after the Third War to spread the power of the Scourge.\nHe found the quilboar driven from their lands, and offered them power over death.\nOther quilboar fought hard to win their city back.\nA great stitched monster of his killed more than twelve hundred of them, and he raised the dead.\nBelnistrasz looks like a man. He is a red dragon." },
    { heading = "If asked...", text = "Did they know what he was? \"It was in the first line. I can't fault him on disclosure.\"\nWho is this Belnistrasz? \"He says he's a man. I've elected not to inquire.\"\nCan the lich be killed? \"It has been done. He didn't regard it as a breach.\"" },
    { heading = "Sources", text = "Amnennar the Coldbringer - https://warcraft.wiki.gg/wiki/Amnennar_the_Coldbringer\nRazorfen Downs - https://warcraft.wiki.gg/wiki/Razorfen_Downs\nBelnistrasz - https://warcraft.wiki.gg/wiki/Belnistrasz\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You draw up contracts for a living, and this is the finest one you ever saw. Professional admiration, all the way through. Count on your fingers." },
        { kind = "emote", text = "slides a contract out of a leather case, and unrolls it with real tenderness." },
        { kind = "say", text = "I should like to show you a lovely piece of drafting. I use it with my apprentices. Three clauses, no small print, and both parties of sound mind." },
        { kind = "say", text = "The first party is the quilboar of Razorfen Downs. They'd had land once. The tauren had some of it now, and the orcs had the rest. They were living in among their own graves, in the thorns, and there was nothing to eat.", variants = {
          Horde = "The first party is the quilboar of Razorfen Downs. They'd had land once. We've got it now. I'm only setting out the facts, it goes to motive. They were living in among their own graves, in the thorns, and there was nothing to eat.",
        } },
        { kind = "say", text = "The second party is one Amnennar. He was tall. He was chiefly bones, and the ground went white where he'd been standing. \"The Coldbringer\", it says, and he'd put that in himself. Full disclosure. You very rarely see it." },
        { kind = "say", text = "He made no threats. He asked them what they wanted. I tell my apprentices to write that down. He asked." },
        { kind = "note", text = "Read the clauses clearly, and leave a space after each." },
        { kind = "say", text = "Clause one. \"You shall never be hungry again.\"" },
        { kind = "say", text = "Clause two. \"Not one of you who falls in battle shall be lost.\"" },
        { kind = "say", text = "Clause three. \"This place shall be yours for ever, and nobody shall drive you from it.\"" },
        { kind = "emote", text = "holds up three fingers, and looks at them with satisfaction." },
        { kind = "say", text = "You could hang that on a wall." },
        { kind = "say", text = "The old ones wanted time to consider it. I'd have advised the same. The young ones had brothers in those graves, and when they got to clause two they stopped reading." },
        { kind = "note", text = "Now performance. Fold down one finger at a time." },
        { kind = "say", text = "Hunger. He's in full compliance. They don't eat." },
        { kind = "say", text = "Losses. There were a great many who hadn't signed, and they fought. He had a thing there, sewn together, that killed twelve hundred of them. He didn't lose one! They were all on their feet by the evening, in a line. I've checked the figure." },
        { kind = "say", text = "Tenure. They're there tonight. They'll be there when you and I are forgotten. I've known landlords, and I never knew one who could say that." },
        { kind = "emote", text = "rolls up the contract, ties it, and taps the end of it straight." },
        { kind = "say", text = "I read it out to a class, every year. I ask them to find the fault in it. They look for the trick in the wording. They're clever, and they'll be at it for an hour." },
        { kind = "say", text = "There was one girl who put her hand up straight away. She said, \"Sir, why did he ask them when they were hungry?\" I've got her down as a partner." },
        { kind = "say", text = "There's somebody trying to have the whole thing set aside. He's called Belnistrasz. He says he's a man. His breath smokes in the summer, and I've elected not to inquire. If he wants you to stand guard over him while he works, I'd do that." },
        { kind = "say", text = "It gets very cold in there. If things should go against you, and you're lying down, and somebody tall leans over and asks what he can do for you, he'll mean every word." },
        { kind = "note", text = "The smallest pause. Then as kindly as you can." },
        { kind = "say", text = "You won't be of sound mind. I'd leave it until the morning." },
      },
    },
  },
})
