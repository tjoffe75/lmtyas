local _, ns = ...

-- Bundled lore retelling: Hakkar the Soulflayer (Stranglethorn Vale, Swamp of Sorrows). Original
-- wording; facts from the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:hakkar",
  schema = 1,
  rev = 3,
  title = "The Blood God's Bargain",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "A jungle empire wanted to win its wars, and a god made it a very good offer. Your listeners only have to say yes.",
    zones = { "Stranglethorn Vale", "Swamp of Sorrows", "Sunken Temple" },
    faction = "Neutral",
    tone = "eerie",
    tags = { "troll", "loa", "blood", "temple" },
    suits = { "Troll", "Horde", "Alliance" },
  },
  background = {
    { heading = "Names", text = "Hakkar the Soulflayer, a blood loa.\nThe Gurubashi, a jungle troll empire.\nThe Zandalari, trolls who came to help them.\nThe Atal'ai, exiled priests of the old bargain.\nInvented for the tale: the one who speaks for Hakkar, the chicken, the goats and the price that goes up each spring." },
    { heading = "Places", text = "Zul'Gurub, the old stronghold in the jungle.\nStranglethorn Vale, the green land around it.\nThe Temple of Atal'Hakkar, in the Swamp of Sorrows." },
    { heading = "Facts", text = "The Gurubashi once bargained with Hakkar.\nHis hunger for sacrifice grew until they rose against him.\nThe Gurubashi and the Zandalari beat him back long ago.\nExiled Atal'ai priests built a temple to call him back.\nThe temple is now sunken in the swamp.\nGreen dragons, touched by the Nightmare, are said to haunt it.\nThe Corrupted Blood sickness is told here only as a folk legend." },
    { heading = "If asked...", text = "Is Hakkar a god? \"A loa. Ask a troll about the difference, and bring a chair.\"\nIs he gone? \"Oh, quite gone! Why, did you want something?\"\nWho are you, then? \"I just carry the messages.\"\nWho drowned the temple? \"Green dragons. No manners at all.\"" },
    { heading = "Sources", text = "Hakkar the Soulflayer - https://warcraft.wiki.gg/wiki/Hakkar_the_Soulflayer\nZul'Gurub - https://warcraft.wiki.gg/wiki/Zul'Gurub\nTemple of Atal'Hakkar - https://warcraft.wiki.gg/wiki/Temple_of_Atal'Hakkar\nAtal'ai - https://warcraft.wiki.gg/wiki/Atal'ai_tribe\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You bring the listeners an offer. They are a tribe of trolls, and all they have to do is say yes. Be charming. Ask, and wait until you get it." },
        { kind = "emote", text = "rubs both hands together, and beams at everybody." },
        { kind = "say", text = "Good evening, trolls! You're all trolls tonight. You're the Gurubashi. You own half a jungle, and you'd like the other half. Wouldn't you? Say yes!", variants = {
          Troll = "Good evening, cousins! Yes, you too, you're all trolls tonight, stand up straight. You're the Gurubashi. You own half a jungle, and you'd like the other half. Wouldn't you? Say yes!",
        } },
        { kind = "note", text = "If they are shy, nod until somebody says it." },
        { kind = "say", text = "Marvellous! I'm here for Hakkar. He's a loa, that's a sort of god, and he likes you. He'll win your wars for you. All he wants for it is a drop of blood. A chicken would do. Is that a yes?" },
        { kind = "emote", text = "shakes the nearest listener warmly by the hand." },
        { kind = "say", text = "Done! And look at that, you've won! They're running into the sea! You've got roads, you've got gold, you've got hats as tall as houses! Aren't you glad you said yes?" },
        { kind = "say", text = "It's spring again. He's ever so proud of you. He was wondering about a goat this year. Yes?" },
        { kind = "say", text = "It's spring again. He's growing, bless him. He'd like fifty goats, and a prisoner. You weren't using the prisoner. Yes?" },
        { kind = "note", text = "Never stop smiling. Leave it a little longer after every question." },
        { kind = "say", text = "It's spring again. A hundred prisoners. Oh, you haven't got a hundred? You've got neighbours, though. Yes?" },
        { kind = "say", text = "It's spring again. He's finished the neighbours." },
        { kind = "emote", text = "looks slowly round the circle, still smiling, and stops at one listener." },
        { kind = "note", text = "Choose the one who has been saying yes the loudest." },
        { kind = "say", text = "He'd like that one." },
        { kind = "say", text = "Is that a yes?" },
        { kind = "note", text = "Wait for the answer, whatever it is. Then let the smile go out." },
        { kind = "say", text = "It took them that long, too." },
        { kind = "say", text = "Then somebody said no. It was probably somebody's mother. And the next one said it, and the one after that, until a whole empire was saying it, and they picked up their axes and went up the temple steps to tell him." },
        { kind = "say", text = "The Zandalari came to help them. They threw a god out of the world! It cost them every single thing he'd ever given them. Go and look at Zul'Gurub. There's a tree in the throne room." },
        { kind = "say", text = "But his priests missed him. The Atal'ai. They crept off to a swamp and built him a temple, to let him in again by the back door. The green dragons came down and drowned it, with every one of them inside." },
        { kind = "say", text = "They're still in there. You can hear them, if you put your ear to the roof." },
        { kind = "emote", text = "puts one ear to the ground, and whispers: \"Yes. Yes. Yes.\"" },
        { kind = "note", text = "Get up. Brush your knees. All the charm comes back at once." },
        { kind = "say", text = "So that's all over and done with! He's gone!" },
        { kind = "say", text = "He did ask me to find out, though, while I was here, if there's anything at all that any of you would like to win. It'd only be a chicken." },
        { kind = "note", text = "Hold out your hand to shake on it. Smile until somebody tells you no." },
      },
    },
  },
})
