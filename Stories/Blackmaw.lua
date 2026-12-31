local _, ns = ...

-- Bundled lore retelling: Blackmaw Hold (Azshara). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:blackmaw",
  schema = 1,
  rev = 3,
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
    { heading = "Names", text = "The Blackmaw, a tribe of furbolgs.\nThe Legashi, satyrs who live in Azshara.\nThe Timbermaw, another furbolg tribe and old friends.\nThe locksmith who tells it, the old one, his son and the cub at the door are invented for the tale." },
    { heading = "Places", text = "Blackmaw Hold, in the mountains in the north of Azshara. Its entrance is shaped like the head of a bear." },
    { heading = "Facts", text = "The Blackmaw fought the Burning Legion ten thousand years ago, beside the night elves, and lived in the same hold then.\nWhen most furbolgs were corrupted, they stayed sound, and few others did.\nThe Legashi have now broken into the hold and corrupted many of them.\nThose who got away live in camps across northern Azshara.\nThey are cut off from their friends, the Timbermaw." },
    { heading = "If asked...", text = "How did the satyrs really get in? \"They were let in. That door was never forced.\"\nCan they be cured? \"It's been done, in other woods. He knows that. He asked me about the hinges anyway.\"\nMay one visit the camps? \"Yes. Take fish. Sit where you can't hear the door.\"" },
    { heading = "Sources", text = "Blackmaw tribe - https://warcraft.wiki.gg/wiki/Blackmaw_tribe\nBlackmaw Hold - https://warcraft.wiki.gg/wiki/Blackmaw_Hold\nBlackmaw Hold (instance) - https://warcraft.wiki.gg/wiki/Blackmaw_Hold_%28instance%29\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You are a locksmith, and you admire a good door. Gently, all of it. There is a little to smile at in the beginning." },
        { kind = "emote", text = "takes an old lock out of one pocket, holds it to their ear, and turns the key very slowly." },
        { kind = "say", text = "I've opened every kind of door there is. I got a job from some bears." },
        { kind = "say", text = "They're called the Blackmaw. They live up along the mountains in Azshara, and you'll see their fires at night, a whole row of them. I thought it was a festival. It was days before I understood that they were all just sitting outside their own house." },
        { kind = "say", text = "It's a wonderful house! It's a hall inside the mountain, and the door's carved like the head of a bear, with the mouth open, and you go in over the tongue. Oak and iron. Ten thousand years old. It doesn't squeak." },
        { kind = "say", text = "They'd gone out of that door to fight the demons, the first time those ever came. They stood next to the elves. Afterwards they went home, and shut it, and had a nap.", variants = {
          NightElf = "They'd gone out of that door to fight the demons, the first time those ever came. They stood next to us. My people still bring them fish for it. Afterwards they went home, and shut it, and had a nap.",
        } },
        { kind = "say", text = "Then there was the sickness in the woods. All their cousins went mad, tribe after tribe. Not this lot. I asked the old one how they'd managed it. He patted the door." },
        { kind = "say", text = "You'll want to know why they needed me, then. I looked it over from top to bottom. There wasn't a scratch on it. I told him, \"This hasn't been forced.\" He said, \"No.\"" },
        { kind = "note", text = "Let that settle. Then go on, more quietly." },
        { kind = "say", text = "There'd been a knock, one night in the winter. He'd gone himself. There was a cub on the step, a little one, blue with cold. What would you do?" },
        { kind = "say", text = "They gave it honey. They put it right up by the hearth, between two of their own. It sat there smiling at everybody. It was some time before anyone looked at the wall behind it, at the shadow, and saw that it had horns." },
        { kind = "emote", text = "holds two crooked fingers up beside their head, so that the shadow falls on the ground." },
        { kind = "say", text = "That's a satyr. Legashi, the ones there. It went round the beds at night, all that winter, and had a word with each of them. In the spring there were some who didn't come down to the river." },
        { kind = "say", text = "Then there was a night when it all broke open. It was brothers, in the great hall, in the dark. The ones who still knew their own names grabbed the cubs, and they ran out over the tongue." },
        { kind = "say", text = "They hadn't run very far. It puzzled me, until I went and stood at each of the fires. You can't hear it from there. If you go ten steps closer, you can." },
        { kind = "note", text = "Slower. The rest is only about him." },
        { kind = "say", text = "He'd get up from the fire every evening, the old one, and walk over to the door by himself. I took it that he was cursing them. I went along, one time. I thought I might learn some words." },
        { kind = "say", text = "He leaned his head on the wood. He said good night. He waited, and there was something on the other side that said it back." },
        { kind = "say", text = "\"My son,\" he told me. \"It's not his voice. He's got the words right.\"" },
        { kind = "emote", text = "lays one palm flat on the log, leaves it there for a while, and takes it away again." },
        { kind = "say", text = "I asked him what he wanted me to do. I can put a bar across so that nothing gets out. I can take it off its hinges in an hour, so that you can all go in." },
        { kind = "say", text = "He thought about that for a very long time. Then he asked if I could do it without any noise. He said it'd be better if he was asleep." },
      },
    },
  },
})
