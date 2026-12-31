local _, ns = ...

-- Bundled lore retelling: the Rite of Vision (Mulgore). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:rite_of_vision",
  schema = 1,
  rev = 2,
  title = "Follow the Wolf, and Do Not Run",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "A quiet tale to tell with closed eyes. You drink from the bowl, and something steps out of the fire and waits for you.",
    zones = { "Mulgore" },
    faction = "Horde",
    tone = "mythic",
    tags = { "tauren", "vision", "wolf", "rite", "short" },
    suits = { "Tauren", "Horde" },
  },
  background = {
    { heading = "Names", text = "Zarlman Two-Moons, who gives the water.\nThe wolf, a vision that not everyone sees.\nSeer Wiserunner, who waits at the end.\nThe one who ran, the aunt and the blue shirt, invented for the tale." },
    { heading = "Places", text = "Bloodhoof Village, on the plains of Mulgore.\nRed Rocks, where the ancestors are." },
    { heading = "Facts", text = "Young tauren pass three rites: Strength, Vision and Wisdom.\nThose who drink the Water of the Seers by the tribal fire see a ghostly wolf.\nThe wolf leads them over the plains to a seer in a cave.\nIt walks slowly, and many people run ahead of it." },
    { heading = "If asked...", text = "What is in the water? \"Water. It's a well you wouldn't find.\"\nWhat if you lose the wolf? \"It'll be sat somewhere. It isn't the one that's lost.\"\nDid you see it? \"The first time, I saw a tail. I was ahead of it the rest of the way.\"" },
    { heading = "Sources", text = "Rites of the Earthmother - https://warcraft.wiki.gg/wiki/Rites_of_the_Earthmother\nRite of Vision - https://warcraft.wiki.gg/wiki/Rite_of_Vision\nWater of the Seers - https://warcraft.wiki.gg/wiki/Water_of_the_Seers\nRite of Wisdom - https://warcraft.wiki.gg/wiki/Rite_of_Wisdom\nZarlman Two-Moons - https://warcraft.wiki.gg/wiki/Zarlman_Two-Moons\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Ask them to close their eyes. You did this when you were young, and you did it badly, and that is why you are good at telling it. Take your time." },
        { kind = "emote", text = "holds a bowl over the fire that nobody else can see." },
        { kind = "say", text = "You can shut your eyes for this. You don't have to. The wolf's shy, that's all." },
        { kind = "say", text = "You're about fourteen. You carried water yesterday until your arms shook, and they told you that you were strong. You've been thinking about it all night. Today it's something else. They want to know if you can see.", variants = {
          Tauren = "You're about fourteen. You'll remember this. You carried water yesterday until your arms shook, and they told you that you were strong. You were unbearable about it. Today they want to know if you can see.",
        } },
        { kind = "say", text = "There's an old man with a bowl. He puts it in your hands. It's cold. You wait for him to say something wise, and he scratches his ear." },
        { kind = "say", text = "You drink it. It tastes of stones." },
        { kind = "note", text = "Count slowly to five." },
        { kind = "say", text = "Nothing." },
        { kind = "say", text = "There's the fire. Somebody's got a cough. There's a dog asleep on your foot. You think, well, that's it, then, it doesn't work on me. Everyone's going to be very nice about it." },
        { kind = "say", text = "The smoke's got ears." },
        { kind = "emote", text = "moves one hand slowly through the smoke." },
        { kind = "say", text = "It steps down out of the fire. It's a wolf. You can see the grass on the other side of it. It takes one look at you, and off it goes, at a walk." },
        { kind = "say", text = "You get up. You go past the tents. There's your aunt, she's hanging out washing, and she doesn't turn her head." },
        { kind = "say", text = "It's so slow! You could walk faster than that. You could run on, and be there before it, wherever it is. I did. I ran. I was the fastest in the village." },
        { kind = "say", text = "I got to a hill. I'd like to tell you there was something there. I sat on it and I waited, and the sun went down, and I walked home." },
        { kind = "note", text = "From here on, still slower. Let the listeners walk." },
        { kind = "say", text = "You don't run. You put your foot down where it's had its foot. The grass is wet. There are some kodo a long way off, going somewhere, taking all day over it. You had the sun on your left. It's behind you now." },
        { kind = "emote", text = "breathes in slowly, and out again." },
        { kind = "say", text = "There's a bird you've been hearing every morning since you were born. You look, and that's what it looks like." },
        { kind = "say", text = "There's a cave. The wolf goes in, and there isn't a wolf. There's an old seer in there on a blanket. You've been expected. You're asked what you saw." },
        { kind = "say", text = "You've got your mouth open to say it was a wolf. You stop." },
        { kind = "note", text = "Leave them there for a moment." },
        { kind = "say", text = "There was the washing. She'd got your blue shirt. You'd torn it, and you hadn't told her, and she'd mended it, and she hadn't told you." },
        { kind = "note", text = "Then use your everyday voice, and not too loudly." },
        { kind = "say", text = "You can open them, if you like. It's the same fire." },
        { kind = "say", text = "They let me go again the year after. I'd grown. The wolf hadn't. It had a look at me over its shoulder, and I'll swear that it slowed down." },
      },
    },
  },
})
