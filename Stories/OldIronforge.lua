local _, ns = ...

-- Bundled lore retelling: the Hall of Thanes (Ironforge). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:old_ironforge",
  schema = 1,
  rev = 1,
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
    { heading = "Names", text = "The Anvilmar, the line of the last High King.\nModimus Anvilmar, whose statue stands at the gates of Ironforge.\nThe grandmother, the guards and the two sorts of steps are invented for the tale." },
    { heading = "Places", text = "Old Ironforge, deep under the High Seat.\nThe Hall of Thanes, where the old lords of the dwarves lie." },
    { heading = "Facts", text = "The gate to Old Ironforge has long been sealed. Its lock is too high to reach without a ladder, and its key takes two dwarves to lift.\nThe Hall of Thanes holds the graves of old lords, and some of the Anvilmar line are among them.\nNow Dark Irons have broken in from below, and the dead there have no rest.\nThe way in goes down below the High Seat, in the middle of the city.\nPeople in the tale only suspect who the thieves are. The teller may know better." },
    { heading = "If asked...", text = "What do the thieves want? \"Something that was buried with a king. It is never his socks.\"\nWho was the last High King? \"Modimus Anvilmar. When he died, the three clans went to war. You have walked past his statue.\"\nAre the dead dangerous? \"They are dwarves, and they have been woken up. What do you think?\"" },
    { heading = "Sources", text = "Hall of Thanes (instance) - https://warcraft.wiki.gg/wiki/Hall_of_Thanes_%28instance%29\nOld Ironforge Incursion - https://warcraft.wiki.gg/wiki/Old_Ironforge_Incursion\nOld Ironforge - https://warcraft.wiki.gg/wiki/Old_Ironforge\nModimus Anvilmar - https://warcraft.wiki.gg/wiki/Modimus_Anvilmar\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Tell it to the ones who sit closest. Let your knuckles do the knocking." },
        { kind = "say", text = "If you stamp your foot by the High Seat in Ironforge, it sounds hollow. There is another city underneath. The dwarves call it Old Ironforge, and they do not talk about it.", variants = {
          Dwarf = "If you stamp your foot by the High Seat in Ironforge, it sounds hollow. There is another city underneath. Old Ironforge. We do not talk about it, so listen well.",
        } },
        { kind = "say", text = "It is locked. The lock sits so high that you need a ladder, and it takes two dwarves to lift the key." },
        { kind = "say", text = "You do not make a lock like that against thieves. You make it so that nobody opens the door in a hurry." },
        { kind = "say", text = "Because that is where the great ones lie. The thanes, and the kin of the High King himself. Each of them in stone, with his hammer, and with everything he ever promised." },
        { kind = "say", text = "My grandmother used to say that dead kings are the best ones. They keep their word, they never raise the tax, and they do not come up to complain." },
        { kind = "emote", text = "knocks twice on the ground, and listens." },
        { kind = "say", text = "Then one night this winter, the guards at the High Seat heard steps. Below them." },
        { kind = "say", text = "They did what anyone would do. They went and had an ale. And then they came back, and it was still walking." },
        { kind = "say", text = "Now, a dead thane walks slowly. He is heavy, and he has all night. But these steps were quick. They stopped, and they went on again. Somebody was looking for something." },
        { kind = "say", text = "Somebody had got in without the key, from below. And there is only one sort of dwarf who comes from below. People do not say the name. It spoils the ale." },
        { kind = "note", text = "Lower your voice from here to the end." },
        { kind = "say", text = "And here is the thing. A thief makes noise. He breaks a lid. He drops his lamp, and he swears. And in that hall there are people who have been asleep for a very long time." },
        { kind = "say", text = "So now there are two sorts of steps. The guards can tell them apart. There are the quick ones, early in the night. And later on, some way behind them, there are the slow ones." },
        { kind = "say", text = "They need someone to go down there and throw the thieves out. The way is open now, below the High Seat. That alone should worry you." },
        { kind = "say", text = "Go quietly. And if you meet an old dwarf in there, with gold in his beard, do not draw your sword at once." },
        { kind = "say", text = "Tell him that you will shut the door behind you. I think that is all he wants." },
      },
    },
  },
})
