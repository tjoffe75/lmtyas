local _, ns = ...

-- Bundled lore retelling: Blackmaw Hold (Azshara). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:blackmaw",
  schema = 1,
  rev = 1,
  title = "The Bears Who Sleep Outside",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "Along the mountains in Azshara there are small fires at night. The Blackmaw sit there, in sight of their own front door.",
    zones = { "Azshara", "Blackmaw Hold" },
    faction = "Neutral",
    tone = "tragic",
    tags = { "furbolg", "satyr", "corruption", "home", "dungeon", "short" },
    suits = { "NightElf", "Tauren" },
  },
  background = {
    { heading = "Names", text = "The Blackmaw, a tribe of furbolgs.\nThe Legashi, satyrs who live in Azshara.\nThe Timbermaw, another furbolg tribe and old friends.\nThe old one, his son and the cub at the door are invented for the tale." },
    { heading = "Places", text = "Blackmaw Hold, in the mountains in the north of Azshara. Its entrance is shaped like the head of a bear." },
    { heading = "Facts", text = "The Blackmaw fought the Burning Legion ten thousand years ago, beside the night elves, and lived in the same hold then.\nWhen most furbolgs were corrupted, they stayed sound, and few others did.\nThe Legashi have now broken into the hold and corrupted many of them.\nThose who got away live in camps across northern Azshara.\nThey are cut off from their friends, the Timbermaw." },
    { heading = "If asked...", text = "How did the satyrs really get in? \"Ask at three fires, and you will hear three tales. I took the one he told.\"\nCan they be cured? \"Some furbolgs have been, in other places. Nobody here will promise it.\"\nMay one visit the camps? \"Yes. Bring fish. Do not talk about doors.\"" },
    { heading = "Sources", text = "Blackmaw tribe - https://warcraft.wiki.gg/wiki/Blackmaw_tribe\nBlackmaw Hold - https://warcraft.wiki.gg/wiki/Blackmaw_Hold\nBlackmaw Hold (instance) - https://warcraft.wiki.gg/wiki/Blackmaw_Hold_%28instance%29\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Gently, all of it. There is a little to smile at in the beginning. Let them have it." },
        { kind = "say", text = "If you walk along the mountains in Azshara at night, you will see small fires. Do not be afraid. That is the Blackmaw. They are bears, more or less, and they are camping." },
        { kind = "say", text = "You may wonder why. They have a hall up there, with a door like the head of a bear, and it is warm inside. They have lived in it for ten thousand years." },
        { kind = "say", text = "When the demons first came, the Blackmaw went out and fought them, side by side with the elves. And then they went home, and shut the door, and slept well.", variants = {
          NightElf = "When the demons first came, the Blackmaw went out and fought them, side by side with us. We have not forgotten it. And then they went home, and shut the door, and slept well.",
        } },
        { kind = "say", text = "Later a sickness went through the forests. One tribe after another of their cousins went mad. The Blackmaw did not. They were careful about whom they let in." },
        { kind = "say", text = "And yet the satyrs are in there now. The Legashi. Nobody agrees on how it happened. I shall tell you what the old one says, at the second fire." },
        { kind = "say", text = "He says that there was a knock at the door, on a winter night. And outside stood a cub, a small one, half frozen. So they opened. What would you have done?" },
        { kind = "say", text = "They gave it honey. They put it closest to the hearth. And it sat there and smiled at them. And on the wall behind it, its shadow had horns." },
        { kind = "emote", text = "holds two crooked fingers up beside their head, so that the shadow falls on the ground." },
        { kind = "say", text = "You do not need an army when they have let you in. It went from bed to bed that winter, and whispered. In the spring there were some who did not come out to fish." },
        { kind = "say", text = "And one night brother began to kill brother in the great hall. Those who still knew who they were picked up the cubs, and ran." },
        { kind = "say", text = "They did not run far. You can tell by the fires. They stopped as soon as they could not hear it any more." },
        { kind = "note", text = "Slower. The rest is only about him." },
        { kind = "say", text = "And every evening the old one gets up, and walks to the door, and stands there for a while. I thought that he went there to curse the satyrs. So I asked him." },
        { kind = "say", text = "No, he said. My son is in there. I say good night to him. And sometimes he answers. It is not his voice. But he knows the words." },
        { kind = "emote", text = "lifts a hand toward the mountains, and lets it sink." },
        { kind = "say", text = "He knows what you are here to do. He asked me to show you the way." },
        { kind = "say", text = "And he asked if you could wait until he is asleep." },
      },
    },
  },
})
