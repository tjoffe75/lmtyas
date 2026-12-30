local _, ns = ...

-- Bundled lore retelling: Shaper's Terrace (Un'Goro Crater). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:shapers_terrace",
  schema = 1,
  rev = 1,
  title = "Somebody Left the Tools Out",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "A gnome in Un'Goro has a theory about the crater. She tells it to everyone, and afterwards they sleep badly.",
    zones = { "Un'Goro Crater", "Shaper's Terrace" },
    faction = "Neutral",
    tone = "humorous",
    tags = { "titans", "un'goro", "gnome", "devilsaur", "dungeon", "short" },
    suits = { "Gnome", "Dwarf", "Alliance" },
  },
  background = {
    { heading = "Names", text = "Khaz'goroth, the shaper among the titans.\nThe Marshals, who lead an expedition into the crater.\nPim, the gnome with the theory, is invented. So are her bananas." },
    { heading = "Places", text = "Un'Goro Crater, a jungle between deserts.\nMarshal's Refuge, the camp in the north of it.\nShaper's Terrace, a place of the titans in the cliffs." },
    { heading = "Facts", text = "The titans used Un'Goro as a place for trying things out.\nKhaz'goroth left it in the care of an apprentice, Nablya, who watches the creatures and puts them to small tests.\nHer terrace was hidden from everyone.\nThere are crystals in four colours all over the crater, and tall pylons that nobody living has built.\nThe Marshals came to study the wild life. It overran their first camps." },
    { heading = "If asked...", text = "Is Pim right? \"She is a gnome with a notebook. That is the worst kind of right.\"\nWho is the apprentice? \"There is a name in the oldest tales. Nablya. I would not call it out loud.\"\nWhat happened to the bananas? \"A gorilla took them. Pim wrote that down, too.\"" },
    { heading = "Sources", text = "Shaper's Terrace - https://warcraft.wiki.gg/wiki/Shaper's_Terrace\nNablya - https://warcraft.wiki.gg/wiki/Nablya\nUn'Goro Crater - https://warcraft.wiki.gg/wiki/Un'Goro_Crater\nShaper's Terrace (instance) - https://warcraft.wiki.gg/wiki/Shaper's_Terrace_%28instance%29\nKhaz'goroth - https://warcraft.wiki.gg/wiki/Khaz'goroth\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Cheerful and quite sensible. Glance up at the sky now and then, and say nothing about it." },
        { kind = "say", text = "There is a gnome in Un'Goro who has a theory. Pim, her name is. She tells it to everyone, and afterwards they sleep badly. So here it is." },
        { kind = "say", text = "She came with the Marshals, to count the animals. And she saw at once that something was wrong with them. They were too good." },
        { kind = "say", text = "Take the devilsaur. It has teeth like swords, and it has arms like a baby. That is not nature, said Pim. That is somebody trying things." },
        { kind = "say", text = "And then there are the crystals. Red, blue, green and yellow, lying about in the grass. Everyone picks them up and says: how pretty. Pim said: who left the tools out?" },
        { kind = "say", text = "They say that the titans made the world. The dwarves tell it best. One of them was Khaz'goroth, the shaper. And a shaper, said Pim, must have a workbench.", variants = {
          Dwarf = "The titans made the world. We dwarves know that, and we tell it best. One of them was Khaz'goroth, the shaper. And a shaper, said Pim, must have a workbench.",
        } },
        { kind = "say", text = "So that is the theory. The whole crater is a workbench. And everything that lives there is something that somebody was in the middle of." },
        { kind = "emote", text = "looks down at the grass, and lifts both feet a little." },
        { kind = "say", text = "And where is he now, asked the others? Oh, he left, said Pim, long ago. But when the master goes out, he tells the apprentice to keep an eye on the pot." },
        { kind = "say", text = "After that she saw signs everywhere. There was a stone in the path of a gorilla. The next day it was gone. There was a hot spring that had moved, a little to the left." },
        { kind = "say", text = "And one morning there was a banana on a stump outside her tent. She had not put it there. She looked at it for an hour. She did not touch it." },
        { kind = "say", text = "The next morning there were two bananas." },
        { kind = "note", text = "Hold up two fingers. Take your time." },
        { kind = "say", text = "So she wrote in her book: the apprentice is still here. It is very patient. And it is done with the gorillas." },
        { kind = "say", text = "That same week they found the door, up by the northern pylon. We must have walked right past it, said the others. No, said Pim. It has been put there." },
        { kind = "say", text = "And now brave people come from all over the world. They see an open door, and they walk straight in. And Pim sits outside, and writes down how many." },
        { kind = "say", text = "I asked her what she has found out so far. She said that not one of them has ever looked up." },
        { kind = "say", text = "So good luck in there. And if you find a banana, leave it." },
      },
    },
  },
})
