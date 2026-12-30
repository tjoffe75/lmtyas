local _, ns = ...

-- Bundled lore retelling: Oglethorpe Obnoticus and his homing robots (Tanaris, Feralas, The
-- Hinterlands). Original wording; facts from the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:oox",
  schema = 1,
  rev = 1,
  title = "Please Return My Chicken",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "You find a metal egg, and a voice in it asks for help. Somewhere out there is a lost chicken. The listeners choose which one.",
    zones = { "Tanaris", "Feralas", "The Hinterlands" },
    faction = "Neutral",
    tone = "humorous",
    tags = { "robot", "chicken", "gnome", "booty bay", "choice" },
    suits = { "Gnome", "Alliance", "Horde" },
  },
  background = {
    { heading = "Names", text = "Oglethorpe Obnoticus, master inventor in Booty Bay.\nOOX, a homing robot. It is a chicken made of metal. There are three.\nThe finder, an invented figure of the tale." },
    { heading = "Places", text = "Booty Bay, the pirate harbour where he lives.\nTanaris, Feralas and the Hinterlands, where the robots crashed." },
    { heading = "Facts", text = "Distress beacons shaped like eggs turn up all over the world.\nEach beacon leads to a chicken that must be walked to a safe place to fly.\nOglethorpe left Gnomeregan because its leaders saw him as a threat.\nWhoever saves all three is given a small one of their own." },
    { heading = "If asked...", text = "Why chickens? \"I asked him. He said: why not chickens? I had no answer.\"\nWhat do they carry? \"He says that it is secret. I think it is corn.\"\nIs the small one dangerous? \"It tries to be.\"" },
    { heading = "Sources", text = "Oglethorpe Obnoticus - https://warcraft.wiki.gg/wiki/Oglethorpe_Obnoticus\nHoming Robot OOX-17/TN - https://warcraft.wiki.gg/wiki/Homing_Robot_OOX-17/TN\nHoming Robot OOX-22/FE - https://warcraft.wiki.gg/wiki/Homing_Robot_OOX-22/FE\nHoming Robot OOX-09/HL - https://warcraft.wiki.gg/wiki/Homing_Robot_OOX-09/HL\nAn OOX of Your Own - https://warcraft.wiki.gg/wiki/An_OOX_of_Your_Own\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Hold your nose for the voice in the egg, and cluck for the robot. If you are not a little ashamed you are holding back." },
        { kind = "emote", text = "digs around in a bag, and pulls out something the size of an egg." },
        { kind = "say", text = "My cousin fought an ogre once. It was a hard fight. And when the ogre fell over, there rolled out of its trousers an egg. Made of metal." },
        { kind = "say", text = "She shook it. She should not have done that. It opened, and a light came on, and it said:" },
        { kind = "emote", text = "pinches their nose shut with two fingers." },
        { kind = "say", text = "Crackle! Hello! My name is Oglethorpe! I am a genius! I have lost my chicken!" },
        { kind = "say", text = "Now you or I would have put it down, and walked away quickly. But my cousin was brought up well. She said: oh dear. What does it look like?" },
        { kind = "say", text = "Crackle! It is a homing robot! It has a cloak and two guns! It finds its own way home! It has not come home!", variants = {
          Gnome = "Crackle! It is a homing robot! It finds its own way home! It has not come home! Do not tell them about it in Gnomeregan! They laughed at me there!",
        } },
        { kind = "say", text = "And where did you lose it, she asked. And there was a silence in the egg. You could hear a gnome turning over papers. Crackle, it said. I have lost three." },
        { kind = "anim", token = "SHRUG" },
      },
      choice = {
        prompt = "Where does she look first?",
        options = {
          { label = "The desert of Tanaris", target = "desert" },
          { label = "The jungle of Feralas", target = "jungle" },
          { label = "The Hinterlands", target = "hills" },
        },
      },
    },
    desert = {
      lines = {
        { kind = "say", text = "The desert it was! She walked for two days in the sun. And there, beside a hole full of giant insects, lay a chicken as big as a pony, on its back. Its legs were still going." },
        { kind = "say", text = "She turned it over. Cluck, it said. Danger. And it was right. The hole had noticed them. She has never run like that, she says, and she has never been overtaken by poultry before." },
        { kind = "say", text = "It had to be walked all the way to a cave where dragons guard time itself. The dragons looked at the chicken. The chicken looked at the dragons. Nobody said a word." },
      },
      next = "takeoff",
    },
    jungle = {
      lines = {
        { kind = "say", text = "Feralas it was! It rained. She found the thing in a valley full of yetis. One of them was sitting on it. He seemed to think that it would hatch." },
        { kind = "say", text = "She got it out from under him. I do not want to talk about how. Cluck, said the robot. Threat detected. It was a butterfly. It took the robot half a minute to deal with the butterfly." },
        { kind = "say", text = "It had to be walked to an old pier by the sea, right through a wood that was full of apes. She said that it stopped to look at every single one. Cluck. Threat detected." },
      },
      next = "takeoff",
    },
    hills = {
      lines = {
        { kind = "say", text = "The Hinterlands it was! She found the poor thing on an island in a lake. It cannot swim. It had been standing there for a month, telling the fish to surrender." },
        { kind = "say", text = "She took it under one arm. Cluck, it said. Unhand this unit. But it leaned its head on her shoulder. She swears that it did." },
        { kind = "say", text = "And it had to be walked down to the shore, past wolves, and owls, and some trolls who had not eaten. One of the trolls stood up. Cluck, said the robot. The troll sat down again." },
      },
      next = "takeoff",
    },
    takeoff = {
      lines = {
        { kind = "note", text = "This is the grand moment. Everything that follows should be done standing up." },
        { kind = "say", text = "And then they were there, and it was safe, and it stood quite still. And it turned its little metal head and looked at her. Beginning launch, it said. Cluck." },
        { kind = "emote", text = "stands up, tucks both hands into their armpits, and begins to shake all over." },
        { kind = "say", text = "There was smoke. There was a noise like a kettle falling down a well. And up it went! Up over the trees, with its feet together, straight as an arrow, for home!" },
        { kind = "emote", text = "watches something cross the whole sky, shading their eyes, then slowly waves." },
        { kind = "say", text = "She had something in her eye, she says. It was the smoke." },
        { kind = "say", text = "And she went and got the other two. Of course she did. Can you leave a chicken out in the rain, once you know that it is there?" },
        { kind = "say", text = "So at last she came to Booty Bay, and up the stairs, and there he sat. A small gnome in a big apron, with three metal chickens. He was drying one of them behind the ears." },
        { kind = "say", text = "He was a bit shy about it. It is purely scientific, he told her. They hold very sensitive equipment. He had a blanket over the smallest.", variants = {
          Dwarf = "He was a bit shy about it. It is purely scientific, he told her. She said that a dwarf would have called it love. He told her to mind her tongue.",
        } },
        { kind = "say", text = "Here, he said. For your trouble. And he gave her one of her own, about so high, with no guns in it. It follows her everywhere. It has threatened my dog twice." },
        { kind = "note", text = "The last line in your ordinary voice, and kindly." },
        { kind = "say", text = "They told that gnome in his own city that he was too clever to keep. So he went a long way off, and he built something that would always try to come home." },
        { kind = "emote", text = "cups both hands around the metal egg, and gives it one last hopeful shake." },
        { kind = "say", text = "Cluck." },
        { kind = "anim", token = "CHICKEN" },
      },
    },
  },
})
