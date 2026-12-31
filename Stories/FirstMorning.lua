local _, ns = ...

-- Bundled lore retelling: waking as Forsaken in Deathknell (Tirisfal Glades). Original wording;
-- facts from the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:first_morning",
  schema = 1,
  rev = 2,
  title = "The First Morning in Deathknell",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "You open your eyes in a crypt, and a tired man with a shovel is annoyed with you. A Forsaken tale of a second life.",
    zones = { "Tirisfal Glades" },
    faction = "Horde",
    tone = "eerie",
    tags = { "forsaken", "undead", "deathknell", "freedom" },
    suits = { "Scourge", "Horde" },
  },
  background = {
    { heading = "Names", text = "Mordo, the undertaker of Deathknell.\nSarvis, the shadow priest in the chapel.\nSylvanas Windrunner, the Dark Lady.\nThe Lich King, whose will the Scourge obeys.\nThe Mindless Ones, the dead who never woke.\nWhat Mordo says here is invented for the tale. So is the one in the green coat." },
    { heading = "Places", text = "Deathknell, a small village in a valley of Tirisfal Glades.\nThe crypt and the graves on the hill, and the chapel below.\nThe Undercity, under the ruins of Lordaeron." },
    { heading = "Facts", text = "The Lich King's power weakened after the Third War, and many undead got their minds back.\nSylvanas gathered them. They call themselves the Forsaken.\nIn Deathknell, Mordo tends those who wake, and sends them to Sarvis in the chapel.\nThe dead who do not wake are burned.\nThe Mindless Ones hold part of the village. The Scarlet Crusade hunts every undead." },
    { heading = "If asked...", text = "Do they all wake? \"No. I've got a fire for the others.\"\nDo they remember who they were? \"Bits. Never the bit you'd want.\"\nWho chose the name Deathknell? \"It was here before me. It had another once. I don't dig that up.\"" },
    { heading = "Sources", text = "Deathknell - https://warcraft.wiki.gg/wiki/Deathknell\nUndertaker Mordo - https://warcraft.wiki.gg/wiki/Undertaker_Mordo\nShadow Priest Sarvis - https://warcraft.wiki.gg/wiki/Shadow_Priest_Sarvis\nRude Awakening - https://warcraft.wiki.gg/wiki/Rude_Awakening\nForsaken - https://warcraft.wiki.gg/wiki/Forsaken\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You are Mordo, the undertaker. Pick one listener and talk to them as if they had just sat up in their grave. Grumpy, but not unkind." },
        { kind = "emote", text = "looks around the circle, picks somebody, and holds a lantern up to their face." },
        { kind = "say", text = "Oh, you're awake. Well, you took your time." },
        { kind = "say", text = "Don't get up yet. They all get up straight away and they all fall over. Count your fingers for me. How many? That's not bad at all." },
        { kind = "anim", token = "TALK" },
        { kind = "say", text = "I'm Mordo. I do the digging here. This is Deathknell, and that's your box, and I'd just got a fire going for you." },
        { kind = "emote", text = "jerks a thumb at the campfire." },
        { kind = "say", text = "What do you think it's for? Not everyone sits up. I give it till noon, and then I can't have you lying about." },
        { kind = "note", text = "Let them laugh. Then be a little gentler." },
        { kind = "say", text = "You're cold. That's right. You'll notice you don't mind it. Give it a week and you'll wish you did." },
        { kind = "say", text = "I wouldn't look at your hands just now. Have it your way, look at your hands. They're yours. You'll get used to where the skin stops." },
        { kind = "say", text = "There'll be bits coming back. A kitchen, that's usual. Somebody singing. Then bells, people running, and after that there's a voice telling you what to do." },
        { kind = "say", text = "Where did you walk to? I couldn't say. You did what it told you, like the rest of us. I don't ask people who they met on the way, and don't you go asking me.", variants = {
          Scourge = "Where did you walk to? I couldn't say. You did what it told you, like every one of us round this fire. I don't ask people who they met on the way, and don't you go asking me.",
        } },
        { kind = "emote", text = "lowers the lantern." },
        { kind = "say", text = "Can you hear it now?" },
        { kind = "note", text = "Leave a real silence. Five seconds, if you dare." },
        { kind = "say", text = "No. It's gone. It let go of a lot of us at once, after the war. That's you, thinking. It's only you in there." },
        { kind = "say", text = "Go on, if you're going to. I'll look over here. Most of them try, and it doesn't come to anything, there's no water in you." },
        { kind = "emote", text = "studies the shovel with great interest." },
        { kind = "say", text = "Right. Up those steps, out into the daylight, such as it is. Go down the hill to the chapel and ask for Sarvis. He's a priest. He'll give you the long version." },
        { kind = "say", text = "There's a queen. The Dark Lady. She got loose the same as you, and she's got a place for us. The living will try to kill you, and the old voice would like you back. Sarvis puts it better.", variants = {
          Alliance = "There's a queen. The Dark Lady. She got loose the same as you, and she's got a place for your sort. The living will try to kill you. I'm sorry about that. The old voice would like you back as well.",
        } },
        { kind = "say", text = "You'll see some others on the way down. They'll be standing about in the road. Don't shout to them. They can still hear it, and it's all they can hear." },
        { kind = "say", text = "One of them's got a green coat on. You might know the coat. People do. Keep walking." },
        { kind = "emote", text = "holds out a hand, to help somebody up." },
        { kind = "say", text = "Sarvis'll want a name for his book. I don't need it, I only do the holes. I like to know, though, if there's one there." },
        { kind = "note", text = "Look at your listener, and wait for as long as it takes. If they give a name, repeat it once." },
        { kind = "say", text = "Who were you?" },
        { kind = "emote", text = "nods, and picks up the shovel." },
        { kind = "say", text = "That'll do. Mind the top step. It's loose, I keep meaning to see to it." },
      },
    },
  },
})
