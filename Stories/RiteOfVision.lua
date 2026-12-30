local _, ns = ...

-- Bundled lore retelling: the Rite of Vision (Mulgore). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:rite_of_vision",
  schema = 1,
  rev = 1,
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
    { heading = "Names", text = "Zarlman Two-Moons, who gives the water.\nThe wolf, a vision that not everyone sees.\nSeer Wiserunner, who waits at the end." },
    { heading = "Places", text = "Bloodhoof Village, on the plains of Mulgore.\nRed Rocks, where the ancestors are." },
    { heading = "Facts", text = "Young tauren pass three rites: Strength, Vision and Wisdom.\nThose who drink the Water of the Seers by the tribal fire see a ghostly wolf.\nThe wolf leads them over the plains to a seer in a cave.\nIt walks slowly, and many people run ahead of it." },
    { heading = "If asked...", text = "What is in the water? \"Water, mostly. And a well that you would not find.\"\nWhat if you lose the wolf? \"It sits down and waits. You are the one who is lost.\"\nDid you see it? \"I saw its tail. I was in a hurry in those days.\"" },
    { heading = "Sources", text = "Rites of the Earthmother - https://warcraft.wiki.gg/wiki/Rites_of_the_Earthmother\nRite of Vision - https://warcraft.wiki.gg/wiki/Rite_of_Vision\nWater of the Seers - https://warcraft.wiki.gg/wiki/Water_of_the_Seers\nRite of Wisdom - https://warcraft.wiki.gg/wiki/Rite_of_Wisdom\nZarlman Two-Moons - https://warcraft.wiki.gg/wiki/Zarlman_Two-Moons\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Ask them to close their eyes. Speak slowly, from one place. The pauses are the tale." },
        { kind = "emote", text = "holds a bowl over the fire that nobody else can see." },
        { kind = "say", text = "Close your eyes, if you will. You need not. But the wolf is shy." },
        { kind = "say", text = "You are young. You have carried water and you have carried wood, and yesterday you were told that you are strong. Today they want to know if you can see.", variants = {
          Tauren = "You are young again. You remember it. Yesterday they told you that you are strong. Today they want to know if you can see.",
        } },
        { kind = "say", text = "An old man gives you a bowl. It is cold in your hands. He says nothing about what will come. He only says: it will not wait for you to be ready." },
        { kind = "say", text = "You drink. It tastes of stone." },
        { kind = "note", text = "Count slowly to five." },
        { kind = "say", text = "Nothing happens. You hear the fire. Someone coughs. A dog is asleep. You think: it has not worked. I am not the kind of person that it works for." },
        { kind = "say", text = "And then the smoke has ears." },
        { kind = "emote", text = "moves one hand slowly through the smoke." },
        { kind = "say", text = "It steps down out of the fire, and it is a wolf, and you can see the grass through it. It looks at you once. Then it walks away." },
        { kind = "say", text = "So you get up and follow. You go past the tents. You go past everybody you know. They do not turn their heads. It is slow, this wolf. You could run past it. You want to." },
        { kind = "say", text = "Many do. They run on ahead, to be there first. They get to the hill, and there is a hill. That is all that they find. They looked where it was going. They never looked at it." },
        { kind = "note", text = "From here on, still slower. Let the listeners walk." },
        { kind = "say", text = "So you do not run. You put your foot where its foot was. You hear the grass. A long way off there are kodo, going somewhere. The sun is on your left, and then it is behind you." },
        { kind = "emote", text = "breathes in slowly, and out again." },
        { kind = "say", text = "There is a cave. The wolf goes in, and it is not there any more. An old seer is sitting in the dark, and has been waiting for you, and asks only one thing: what did you see?" },
        { kind = "say", text = "And you open your mouth to say: a wolf. But that is not it. You saw the grass. You saw your own home, from outside. You have lived there all your life, and today you went slowly enough." },
        { kind = "note", text = "Leave them there for a moment. Then speak in your everyday voice." },
        { kind = "say", text = "You can open your eyes now. It is the same fire. Look at it for a while, before anybody says anything." },
      },
    },
  },
})
