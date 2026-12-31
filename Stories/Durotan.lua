local _, ns = ...

-- Bundled lore retelling: Durotan of the Frostwolf clan (Alterac Mountains). Original wording;
-- facts from the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:durotan",
  schema = 1,
  rev = 2,
  title = "The Cup He Would Not Drink",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "Three times an orc chieftain was told to be sensible, and three times he said no. A tale about what that costs.",
    zones = { "Alterac Mountains" },
    faction = "Horde",
    tone = "heroic",
    tags = { "durotan", "frostwolf", "honour", "orc" },
    suits = { "Orc", "Horde" },
  },
  background = {
    { heading = "Names", text = "Durotan, who led the Frostwolves.\nDraka, his mate and a warrior.\nOrgrim Doomhammer, his friend from the Blackrock clan.\nGul'dan, the warlock who bound the orcs to demons.\nThrall, their son.\nThe drill sergeant who tells it, and the sergeant before, invented for the tale." },
    { heading = "Places", text = "Draenor, the world the orcs came from.\nAlterac Valley, where the Frostwolves settled.\nThe Rock of Durotan, his grave marker in the valley." },
    { heading = "Facts", text = "Gul'dan called the chieftains to drink the blood of the demon Mannoroth. Durotan refused.\nHe spoke openly against the warlocks, and his clan was sent into exile.\nThe Frostwolves lived in the snows of Alterac, and white wolves befriended them.\nWhen his son was born he went south to warn Orgrim.\nGuards who served the warlocks murdered him and Draka on the way home.\nThe baby lived, became Thrall, and named the land of Durotar after his father." },
    { heading = "If asked...", text = "Was he without guilt? \"No. He burned Telmor, and he'd eaten there. He never said otherwise.\"\nWhy did he not simply fight Gul'dan? \"He'd a clan stood behind him. You try it.\"\nWho else refused to drink? \"Orgrim. That's two, on the whole mountain.\"" },
    { heading = "Sources", text = "Durotan - https://warcraft.wiki.gg/wiki/Durotan\nDraka - https://warcraft.wiki.gg/wiki/Draka\nThrall - https://warcraft.wiki.gg/wiki/Thrall\nRock of Durotan - https://warcraft.wiki.gg/wiki/Rock_of_Durotan\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You drilled recruits once, and you have a voice for it. Three refusals. Bark a little, and then stop barking." },
        { kind = "emote", text = "fills a cup, sets it on the ground in front of everyone, and steps back from it." },
        { kind = "say", text = "That's not for you! Leave it where it is. Eyes front." },
        { kind = "say", text = "I can teach anybody to charge. You put them in a line and shout, and off they go. I had a sergeant who said there's just one word he'd never managed to teach a soldier. He'd tell us about Durotan.", variants = {
          Orc = "I can teach anybody to charge. You put them in a line and shout, and off they go. There's one word I never could teach a recruit. When I get to that, I tell them about Durotan of the Frostwolves.",
        } },
        { kind = "say", text = "He was a chieftain, back on Draenor, before the portal. And don't go carving statues of him yet. He'd been given an order to burn a city that had once sat him down and given him his supper. He carried it out." },
        { kind = "say", text = "He never got over that, and I don't think he should have. He'd found out what he'd do if he was told to." },
        { kind = "note", text = "Do not hurry past this. It is why he does better the next time." },
        { kind = "say", text = "Next thing, all the clans get called up a mountain at night. Fires, drums. There's a warlock there, Gul'dan, and he's got a cup, and it's moving. \"Drink it,\" he says, \"and you'll never lose.\"" },
        { kind = "emote", text = "points at the cup on the ground, without looking at it." },
        { kind = "say", text = "Up they go, chief after chief. They drink it and their eyes turn red and they scream, and the whole mountain screams with them. You've been in a crowd. You know what your legs do." },
        { kind = "say", text = "It gets to Durotan. He's got his entire clan stood behind him, and whatever he does, they'll do." },
        { kind = "anim", token = "NO" },
        { kind = "say", text = "He said no. He was the only man on that hill with a sore throat from not shouting. Orgrim Doomhammer saw him do it, and he passed it up as well. That was two." },
        { kind = "say", text = "Well, they all came through to this world and they made war on it, and he wouldn't shut up. Who's giving the orders? What's in it for him?" },
        { kind = "say", text = "Gul'dan has him in for a chat. It's quite friendly. He can keep quiet and go away, or he can keep talking, and then it'll be every Frostwolf there is, down to the ones in blankets." },
        { kind = "say", text = "There was a way round that. He could have bent the knee. It was a tent, there was no one looking, it'd have been over in the time it takes to do up a boot." },
        { kind = "emote", text = "shakes their head." },
        { kind = "say", text = "He took his people up to Alterac. It was winter. You couldn't have grown moss there. Some wolves came down to have a look at them, great white things, and I expect they were working out which one to start with." },
        { kind = "say", text = "By spring they were asleep across people's feet. They've been together ever since. It's a good clan to be in, if you're cold." },
        { kind = "note", text = "You could stop for a drink here. Not from that cup." },
        { kind = "say", text = "His mate had a boy that year. Draka, she was called, and she could have taken any of you two at a time. He'd got a fire, a son and a mountain between him and the war, and he could've stayed put." },
        { kind = "say", text = "He'd found out by then what was behind it all, the demons and the rest, and Orgrim hadn't been told. Everyone who loved him said to leave it till the thaw." },
        { kind = "emote", text = "picks the cup up, looks into it, and does not drink." },
        { kind = "say", text = "Orgrim believed him. He gave them guards for the way home, to be on the safe side. They were Gul'dan's men, those guards. Orgrim found that out later, and he had to go on being alive." },
        { kind = "say", text = "They did it in a wood. Durotan and Draka put the baby down in the snow between them, and turned round.", variants = {
          Horde = "They did it in a wood. Durotan and Draka put the baby down in the snow between them, and turned round. You'd have done that. Any one of us would've.",
        } },
        { kind = "note", text = "Stop. Count to five. Then use your ordinary voice." },
        { kind = "say", text = "I've had recruits tell me it did him no good. I say no, it didn't." },
        { kind = "say", text = "The baby was all right. Somebody came by. He's Warchief now, and when he got to a country of his own, he had to put something down on the map." },
        { kind = "emote", text = "pours the cup out on the ground." },
        { kind = "say", text = "Durotar. It's spelled a bit wrong. I like to think he'd only ever heard it said." },
      },
    },
  },
})
