local _, ns = ...

-- Bundled lore retelling: Shaper's Terrace (Un'Goro Crater). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:shapers_terrace",
  schema = 1,
  rev = 2,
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
    { heading = "Names", text = "Khaz'goroth, the shaper among the titans.\nThe Marshals, who lead an expedition into the crater.\nPim, her theory, her bananas and the one who shared her tent, invented for the tale." },
    { heading = "Places", text = "Un'Goro Crater, a jungle between deserts.\nMarshal's Refuge, the camp in the north of it.\nShaper's Terrace, a place of the titans in the cliffs." },
    { heading = "Facts", text = "The titans used Un'Goro as a place for trying things out.\nKhaz'goroth left it in the care of an apprentice, Nablya, who watches the creatures and puts them to small tests.\nHer terrace was hidden from everyone.\nThere are crystals in four colours all over the crater, and tall pylons that nobody living has built.\nThe Marshals came to study the wild life. It overran their first camps." },
    { heading = "If asked...", text = "Is Pim right? \"I'm sleeping very well.\"\nWho is the apprentice? \"There's a name in the old stories. Nablya. Not so loud.\"\nWhat happened to the bananas? \"Pim's got the second one in a jar. I'd rather not talk about the first one.\"" },
    { heading = "Sources", text = "Shaper's Terrace - https://warcraft.wiki.gg/wiki/Shaper's_Terrace\nNablya - https://warcraft.wiki.gg/wiki/Nablya\nUn'Goro Crater - https://warcraft.wiki.gg/wiki/Un'Goro_Crater\nShaper's Terrace (instance) - https://warcraft.wiki.gg/wiki/Shaper's_Terrace_%28instance%29\nKhaz'goroth - https://warcraft.wiki.gg/wiki/Khaz'goroth\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You shared a tent with Pim, and you have done something you have not told her. Glance up at the sky now and then, and say nothing about it." },
        { kind = "emote", text = "looks up, looks down again quickly, and smiles at everybody." },
        { kind = "say", text = "I'm sleeping very well, thank you. I don't know who's been saying I'm not." },
        { kind = "say", text = "I was in Un'Goro with the Marshals. It's a crater, it's full of enormous lizards. I carried the boxes. I shared a tent with a gnome called Pim, and she had a theory, and she'd tell me about it when the lamp was out." },
        { kind = "say", text = "She'd come to count the animals. She said they were too good. \"Look at the devilsaur,\" she'd say. \"Teeth like swords, and little arms like a baby. That's not nature. That's somebody trying things.\"" },
        { kind = "say", text = "There were the crystals as well. They lie about in the grass there, red and blue and green and yellow. Everyone picks them up. \"Very pretty,\" Pim said. \"Who left the tools out?\"" },
        { kind = "say", text = "The titans made the world, you'll have heard that. One of them was called the shaper, Khaz'goroth. \"If he's a shaper,\" Pim said, \"where's his bench?\" She patted the ground.", variants = {
          Dwarf = "The titans made the world, and one of them was Khaz'goroth, the shaper. I'd known that since I was in the cradle. \"If he's a shaper,\" Pim said, \"where's his bench?\" I'd never once thought of it. She patted the ground.",
        } },
        { kind = "emote", text = "looks down at the grass, and lifts both feet a little." },
        { kind = "say", text = "I said he must have gone off somewhere, then, it had been ages. \"He has,\" she said. \"What do you do when you go out and you've something on the stove?\" You leave the apprentice." },
        { kind = "say", text = "After that I couldn't stop seeing it. There'd be a rock put down in front of a gorilla. He'd go round it. The day after, there'd be two rocks. There was a hot spring that I'm sure had been more to the right." },
        { kind = "say", text = "One morning there was a banana on the stump outside our tent." },
        { kind = "say", text = "Pim was thrilled. She drew it. She measured it. We weren't to touch it, she said, it was a test. We sat and looked at that banana until lunch." },
        { kind = "note", text = "Lower your voice. You have not told anyone this." },
        { kind = "say", text = "I got up in the night. I'd only had biscuit for a month." },
        { kind = "emote", text = "mimes peeling something, very quietly, and eating it with their eyes shut." },
        { kind = "say", text = "In the morning there were two." },
        { kind = "note", text = "Hold up two fingers. Take your time." },
        { kind = "say", text = "Pim went white. She got her book, and she wrote, \"It has noticed us. It is pleased.\" She thought the first one had been taken back. She was so happy. She hugged me. I could still taste it." },
        { kind = "say", text = "I haven't told her. I've been meaning to." },
        { kind = "say", text = "They found the door that week. It's up in the cliff by the northern pylon, as big as a house, standing wide open, and we'd walked past there every day. The Marshals said that we must have missed it. Pim said it'd been put there." },
        { kind = "say", text = "People come from all over the world to go in. They walk straight through. Pim sits outside on a box and writes down how many. I asked her what she'd learned. She says that not one of them has ever looked up." },
        { kind = "say", text = "I had. I'd looked up. I only did it the once, and I'm fairly sure that it was a cloud." },
        { kind = "emote", text = "takes a banana out of a pocket, and puts it down on the ground, some way away." },
        { kind = "say", text = "That was on my pillow this morning. I'm two hundred miles from there." },
      },
    },
  },
})
