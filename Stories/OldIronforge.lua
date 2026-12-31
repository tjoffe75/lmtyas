local _, ns = ...

-- Bundled lore retelling: the Hall of Thanes (Ironforge). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:old_ironforge",
  schema = 1,
  rev = 2,
  title = "Steps in Old Ironforge",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "There is a city under the city of Ironforge, and it is locked. This winter the guards heard someone walking in it.",
    zones = { "Ironforge", "Dun Morogh", "Hall of Thanes" },
    faction = "Alliance",
    tone = "eerie",
    tags = { "dwarf", "ironforge", "tomb", "king", "dungeon", "short" },
    suits = { "Dwarf", "Gnome", "Alliance" },
  },
  background = {
    { heading = "Names", text = "The Anvilmar, the line of the last High King.\nModimus Anvilmar, whose statue stands at the gates of Ironforge.\nThe owner of the ladder who tells it, the guards and the two sorts of steps are invented for the tale." },
    { heading = "Places", text = "Old Ironforge, deep under the High Seat.\nThe Hall of Thanes, where the old lords of the dwarves lie." },
    { heading = "Facts", text = "The gate to Old Ironforge has long been sealed. Its lock is too high to reach without a ladder, and its key takes two dwarves to lift.\nThe Hall of Thanes holds the graves of old lords, and some of the Anvilmar line are among them.\nNow Dark Irons have broken in from below, and the dead there have no rest.\nThe way in goes down below the High Seat, in the middle of the city.\nPeople in the tale only suspect who the thieves are. The teller may know better." },
    { heading = "If asked...", text = "What do the thieves want? \"Something that was buried with a king. It's never his socks.\"\nWho was the last High King? \"Modimus Anvilmar. His statue's at the gate. That one I can reach without the ladder.\"\nAre the dead dangerous? \"They're dwarves and they've been woken up. You've met dwarves.\"" },
    { heading = "Sources", text = "Hall of Thanes (instance) - https://warcraft.wiki.gg/wiki/Hall_of_Thanes_%28instance%29\nOld Ironforge Incursion - https://warcraft.wiki.gg/wiki/Old_Ironforge_Incursion\nOld Ironforge - https://warcraft.wiki.gg/wiki/Old_Ironforge\nModimus Anvilmar - https://warcraft.wiki.gg/wiki/Modimus_Anvilmar\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You own the ladder. It is the only one tall enough, and you take it very seriously. Let your knuckles do the knocking." },
        { kind = "emote", text = "sets up an invisible ladder, shakes it, and nods." },
        { kind = "say", text = "Nobody goes up it without me at the bottom. That's the rule, and it was my father's rule." },
        { kind = "say", text = "There's a door under the High Seat in Ironforge. It's got a lock on it that's twenty-two feet up. It takes two of them to lift the key. When they want it looked at, they send for me, because I've got the ladder.", variants = {
          Dwarf = "There's a door under the High Seat in Ironforge. You'll have stamped on the floor there as a child, to hear it. The lock's twenty-two feet up, and it takes two of us to lift the key, and then they send for me, because I've got the ladder.",
        } },
        { kind = "say", text = "It's the old city that's behind it. Old Ironforge. They don't care to discuss it. I asked what's the use of a lock you can't reach, and an old guard told me, \"It's so you'll have time to change your mind.\"" },
        { kind = "say", text = "They've got the thanes down there. All the great ones, right back to the kin of the High King. They're each in their own stone box, with a hammer." },
        { kind = "say", text = "My gran was a great one for dead kings. She said they're the best kind. They don't put the tax up and they stop where you put them." },
        { kind = "emote", text = "knocks twice on the ground, and listens." },
        { kind = "say", text = "I got sent for this winter, in the middle of the night. I thought, somebody's lost the key. I had it on my shoulder all the way through the Commons, and people were coming out to swear at me." },
        { kind = "say", text = "There were four guards standing round looking at the floor. One of them put his finger on his lips." },
        { kind = "say", text = "There was somebody walking about down there." },
        { kind = "note", text = "Do the steps with your knuckles: quick, stop, quick, stop." },
        { kind = "say", text = "They'd done the right thing. They'd gone and had an ale, and come back, and it was still at it. It was quick. It'd go along a bit, and stop, and go along a bit." },
        { kind = "say", text = "\"That's not one of them,\" the old guard said. \"They're heavy. They don't rush.\" That was somebody looking for something, and he hadn't come in by my door." },
        { kind = "say", text = "There's just the one sort of dwarf who'd come at it from underneath. I'm not going to say the name. I've seen it put a man off his beer." },
        { kind = "say", text = "I said, well, shall I put it up, then? They were all looking at each other. That's when we heard the other one." },
        { kind = "note", text = "Now the slow ones. Leave a long gap between the knocks." },
        { kind = "emote", text = "knocks once. Waits. Knocks once more, a little nearer." },
        { kind = "say", text = "It was a good way behind the first. It wasn't in any hurry. You'd have the quick ones go pattering along, and stop, and you'd hear him trying a lid. Then there'd be one of those." },
        { kind = "say", text = "The young guard said, \"Should we warn him?\" Nobody answered. I've thought about that since. He'd got a mother, I suppose, whoever he was." },
        { kind = "say", text = "They've opened it. They need people to go down there and get the thieves out before the whole place is up. I put the ladder up for them myself. I stood at the bottom. It took two of them to turn that key, and it didn't make a sound." },
        { kind = "say", text = "You'll be all right with the thieves. If you meet one with gold in his beard, though, and he's walking slow, I'd put the sword away. Tell him you'll shut the door after you." },
        { kind = "emote", text = "folds the ladder, and gets it up on one shoulder." },
        { kind = "say", text = "I'll be there. I've got to be, it's my ladder. If you come up quick, I'd like you to shout which sort you are." },
      },
    },
  },
})
