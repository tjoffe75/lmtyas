local _, ns = ...

-- Bundled lore retelling: Razorfen Downs (The Barrens). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:coldbringer",
  schema = 1,
  rev = 1,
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
    { heading = "Names", text = "Amnennar the Coldbringer, a lich of the Scourge.\nThe quilboar of Razorfen Downs.\nBelnistrasz, a stranger who wants to stop it.\nThe three promises, in these words, are invented for the tale." },
    { heading = "Places", text = "Razorfen Downs, the old burial ground of the quilboar, by the edge of Thousand Needles." },
    { heading = "Facts", text = "Amnennar stayed in Kalimdor after the Third War to spread the power of the Scourge.\nHe found the quilboar driven from their lands, and offered them power over death.\nOther quilboar fought hard to win their city back.\nA great stitched monster of his killed more than twelve hundred of them, and he raised the dead.\nBelnistrasz looks like a man. He is a red dragon." },
    { heading = "If asked...", text = "Did they know what he was? \"He told them. He is honest, I keep saying so.\"\nWho is this Belnistrasz? \"A friend of the living. If he asks you to guard him for a while, do it.\"\nCan the lich be killed? \"It has been done. It did not seem to upset him.\"" },
    { heading = "Sources", text = "Amnennar the Coldbringer - https://warcraft.wiki.gg/wiki/Amnennar_the_Coldbringer\nRazorfen Downs - https://warcraft.wiki.gg/wiki/Razorfen_Downs\nBelnistrasz - https://warcraft.wiki.gg/wiki/Belnistrasz\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Be polite and reasonable all the way through. Count the promises on your fingers, and keep them up." },
        { kind = "say", text = "People say that the dead are liars. That is unfair. I shall tell you about one who made three promises, and kept every one of them." },
        { kind = "say", text = "It was after the great war. The quilboar had lost their land on every side, to the orcs and to the tauren. They sat among the thorns, by their old graves, and they were hungry.", variants = {
          Horde = "It was after the great war. The quilboar had lost their land on every side. To us, let us be honest about it. They sat among the thorns, by their old graves, and they were hungry.",
        } },
        { kind = "say", text = "And a stranger came to them. He was tall, and he was mostly bones, and the ground turned white where he walked. His name was Amnennar." },
        { kind = "say", text = "He did not threaten anyone. He was very polite. He said: your enemies are many, and you are few. But I can promise you three things." },
        { kind = "say", text = "The first promise. You will never be hungry again." },
        { kind = "say", text = "The second promise. No one who falls in battle will be lost to you." },
        { kind = "say", text = "And the third promise. This place will be yours for ever. Nobody will drive you out of it." },
        { kind = "emote", text = "holds up three fingers, and lets everyone look at them." },
        { kind = "say", text = "The old ones did not like the smell of it. But the young ones had brothers in those graves. So some of them said yes. The others fought him, and they fought well." },
        { kind = "note", text = "Now the same three again. Fold down one finger at a time." },
        { kind = "say", text = "They are not hungry now. He kept that one. The dead do not eat." },
        { kind = "say", text = "And no one was lost. He had a great stitched thing that killed more than a thousand of them, and he raised them all. They got up the same night, and stood in line." },
        { kind = "say", text = "And they have never had to leave. There they are, in their own city, among their own graves. He has kept his word to the letter." },
        { kind = "say", text = "There is a stranger in there who would like to put a stop to it. Belnistrasz, he calls himself. His breath smokes, even on a warm day. I would help him, and I would not ask." },
        { kind = "say", text = "So go in. Be quick about it. That is the kindest thing you can do for them. But if it goes badly, and you are lying there, and it gets cold, and somebody tall bends down over you..." },
        { kind = "say", text = "He will be very polite. He will have an offer. Say no." },
      },
    },
  },
})
