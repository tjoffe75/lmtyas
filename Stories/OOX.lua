local _, ns = ...

-- Bundled lore retelling: Oglethorpe Obnoticus and his homing robots (Tanaris, Feralas, The
-- Hinterlands). Original wording; facts from the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:oox",
  schema = 1,
  rev = 2,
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
    { heading = "Names", text = "Oglethorpe Obnoticus, master inventor in Booty Bay.\nOOX, a homing robot. It is a chicken made of metal. There are three.\nThe hen breeder who tells it, invented for the tale. So are the show and the small one with no guns." },
    { heading = "Places", text = "Booty Bay, the pirate harbour where he lives.\nTanaris, Feralas and the Hinterlands, where the robots crashed." },
    { heading = "Facts", text = "Distress beacons shaped like eggs turn up all over the world.\nEach beacon leads to a chicken that must be walked to a safe place to fly.\nOglethorpe left Gnomeregan because its leaders saw him as a threat.\nWhoever saves all three is given a small one of their own." },
    { heading = "If asked...", text = "Why chickens? \"Why anything else?\"\nWhat do they carry? \"He said it was secret. I looked. It's corn.\"\nIs the small one dangerous? \"She'd like you to think so.\"" },
    { heading = "Sources", text = "Oglethorpe Obnoticus - https://warcraft.wiki.gg/wiki/Oglethorpe_Obnoticus\nHoming Robot OOX-17/TN - https://warcraft.wiki.gg/wiki/Homing_Robot_OOX-17/TN\nHoming Robot OOX-22/FE - https://warcraft.wiki.gg/wiki/Homing_Robot_OOX-22/FE\nHoming Robot OOX-09/HL - https://warcraft.wiki.gg/wiki/Homing_Robot_OOX-09/HL\nAn OOX of Your Own - https://warcraft.wiki.gg/wiki/An_OOX_of_Your_Own\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You breed hens, and you judge this bird as a professional. Pinch your nose for the voice in the egg, and cluck for the robot. Hold nothing back." },
        { kind = "emote", text = "weighs something the size of an egg in one hand, and holds it up to the fire to look through it." },
        { kind = "say", text = "I breed poultry. I've had ribbons. I'd like that understood, because I've been told I'm not to be trusted on this one, that I got too close." },
        { kind = "say", text = "I was in a bit of bother with an ogre, and when he went down, an egg came out of his trousers. I picked it up. You would, in my line. It was warm. It was metal. It had a button." },
        { kind = "emote", text = "pinches their nose shut with two fingers." },
        { kind = "say", text = "\"Crackle! Hello! My name's Oglethorpe! I'm a genius! I've lost my chicken!\"" },
        { kind = "say", text = "Now, I've had that said to me over a hedge plenty of times. Never by an egg. I asked him what you always ask. What breed?" },
        { kind = "say", text = "\"Crackle! It's a homing robot! It's got a cloak and two guns! It finds its own way home! It hasn't come home!\"", variants = {
          Gnome = "\"Crackle! It's a homing robot! It finds its own way home! It hasn't come home! Don't tell them in Gnomeregan! They laughed at me there!\"",
        } },
        { kind = "say", text = "I said, where did you last have it? It went quiet. I could hear him looking through some papers. \"Crackle,\" he said. \"It's three. I've lost three.\"" },
        { kind = "anim", token = "SHRUG" },
      },
      choice = {
        prompt = "Where do you look first?",
        options = {
          { label = "The desert of Tanaris", target = "desert" },
          { label = "The jungle of Feralas", target = "jungle" },
          { label = "The Hinterlands", target = "hills" },
        },
      },
    },
    desert = {
      lines = {
        { kind = "say", text = "Tanaris. That's no place for a hen. I was two days in the sun, and there it was, on its back by a hole full of giant insects. It was as big as a pony. The legs were still going." },
        { kind = "say", text = "I turned it over. You do it from the side, you don't grab. \"Cluck,\" it says. \"Danger.\" It was right about that, the hole had noticed us. I've been outrun by poultry before, but never while it was shooting." },
        { kind = "say", text = "I'd to walk it to a cave where some dragons look after time. The dragons had a look at the hen. The hen had a look at the dragons. I said good evening." },
      },
      next = "takeoff",
    },
    jungle = {
      lines = {
        { kind = "say", text = "Feralas. It rained. You'll get foot rot in a bird, in that. I found it in a valley full of yetis, and one of them was sat on it. I couldn't fault him. He was keeping it nice and warm." },
        { kind = "say", text = "I got it out from under him, and I won't be discussing how. \"Cluck,\" it says. \"Threat detected.\" It was a butterfly. The two of them were at it for half a minute, and I'd call it a draw." },
        { kind = "say", text = "I'd to walk it through a wood full of apes to a pier. It stopped for each ape. \"Cluck. Threat detected.\" They were very good about it." },
      },
      next = "takeoff",
    },
    hills = {
      lines = {
        { kind = "say", text = "The Hinterlands. It was on an island in the middle of a lake. They can't swim, hens, people don't know that. It'd been stood there for a month, telling the fish to surrender." },
        { kind = "say", text = "I took it under one arm. \"Cluck,\" it says. \"Unhand this unit.\" It was only talk. It put its head down on my shoulder, and I've had champions that never did that." },
        { kind = "say", text = "I'd to get it down to the shore, past wolves and owls and some hungry trolls. One of the trolls stood up. \"Cluck,\" it says. I've never seen anyone sit down so carefully." },
      },
      next = "takeoff",
    },
    takeoff = {
      lines = {
        { kind = "note", text = "This is the grand moment. Everything that follows should be done standing up." },
        { kind = "say", text = "We'd got there. It was safe. It stood quite still, and it turned its little metal head and looked at me with one eye, the way they do. \"Beginning launch,\" it says. \"Cluck.\"" },
        { kind = "emote", text = "stands up, tucks both hands into their armpits, and begins to shake all over." },
        { kind = "say", text = "There was smoke! There was a noise like a kettle falling down a well! Up it went, feet together, over the trees, straight as you like! I've been in poultry all my life and I'd never seen one do it properly!" },
        { kind = "emote", text = "watches something cross the whole sky, shading their eyes, then slowly waves." },
        { kind = "say", text = "I'd smoke in my eyes." },
        { kind = "say", text = "I went and got the other two. Of course I did, you can't have two of them sat out in the wet." },
        { kind = "say", text = "He lives in Booty Bay, up a lot of stairs. He's a small gnome in a big apron. He had all three of them lined up on a towel, and he was drying one behind the ears. They haven't got ears." },
        { kind = "say", text = "He told me that it was purely scientific, it was on account of the instruments. The littlest one had a blanket on. I said, you want to watch it doesn't overheat. He took that very seriously.", variants = {
          Dwarf = "He told me that it was purely scientific, it was on account of the instruments. I said where I come from we'd call that spoiling them. The littlest one had a blanket on. He tucked it in while he was arguing.",
        } },
        { kind = "say", text = "It was the ones who ran his own city that sent him off, I heard. They'd found him too clever to have about the place. I looked at him there with his towel, and three hens that'd come home across half the world, and I asked if he'd got any going spare." },
        { kind = "note", text = "Say the last lines in your ordinary voice, and proudly." },
        { kind = "say", text = "She's about so high. There's no guns on her. I put her in the show at Goldshire, in with the bantams, and the judge bent down to look at her feet." },
        { kind = "emote", text = "cups both hands around the metal egg, and gives it one last hopeful shake." },
        { kind = "say", text = "\"Cluck,\" she says. \"Threat detected.\" We got a second." },
        { kind = "anim", token = "CHICKEN" },
      },
    },
  },
})
