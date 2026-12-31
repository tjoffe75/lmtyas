local _, ns = ...

-- Bundled lore retelling: Cerellean Whiteclaw and Anaya Dawnrunner (Darkshore). Original wording;
-- facts from the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:anaya",
  schema = 1,
  rev = 3,
  title = "What Cerellean Could Not Do",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "A druid slept for thousands of years to forget one face. Then he took a walk along the coast, and there she was.",
    zones = { "Darkshore" },
    faction = "Alliance",
    tone = "tragic",
    tags = { "love", "night elf", "ghost", "darkshore" },
    suits = { "NightElf", "Alliance" },
  },
  background = {
    { heading = "Names", text = "Cerellean Whiteclaw, a night elf druid.\nAnaya Dawnrunner, whom he loved.\nMalfurion Stormrage, whom the druids followed into sleep.\nThe dock worker who tells it and the old harbour master, invented for the tale." },
    { heading = "Places", text = "Auberdine, the harbour town of Darkshore.\nAmeth'Aran, a ruined town of the old elven empire.\nThe Well of Eternity, whose end broke the world." },
    { heading = "Facts", text = "Anaya died when Ameth'Aran fell, some ten thousand years ago.\nCerellean followed Malfurion into the long sleep, and dreamed of her.\nAfter he woke, he found her spirit in the ruins.\nHe could not strike her himself, so he asked a stranger to free her.\nThe stranger brought back her pendant. Her spirit came to him once, to say goodbye." },
    { heading = "If asked...", text = "Did she blame him? \"She said no. I was about as far off as you are.\"\nWhy would she not pass on by herself? \"Couldn't. There's a whole town of them down there that can't.\"\nWhat became of the pendant? \"He's got it. He keeps that hand shut.\"" },
    { heading = "Sources", text = "Cerellean Whiteclaw - https://warcraft.wiki.gg/wiki/Cerellean_Whiteclaw\nAnaya Dawnrunner - https://warcraft.wiki.gg/wiki/Anaya_Dawnrunner\nAmeth'Aran - https://warcraft.wiki.gg/wiki/Ameth'Aran\nFor Love Eternal - https://warcraft.wiki.gg/wiki/For_Love_Eternal\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You worked on the docks, and you do not think of yourself as a romantic. Keep the voice flat. The facts are sad enough." },
        { kind = "emote", text = "drags a log into place, and sits down on it." },
        { kind = "say", text = "What's the worst thing you could ask of a stranger? I heard it asked once. I was stacking fish at the time." },
        { kind = "say", text = "He used to stand right where I stacked it. You'd say excuse me, and he'd move one step, and look at the sea some more." },
        { kind = "say", text = "This was at Auberdine, on the dock. Cerellean, his name was. He was a druid, he was older than some of the hills, and he was forever in the way.", variants = {
          NightElf = "This was at Auberdine, on the dock. Cerellean. You'll have seen him, if you've ever come through there. We've all got somebody like that in the family, so you just walk round.",
        } },
        { kind = "say", text = "It was the old harbour master who told me. There'd been a girl. Anaya. She came from a place called Ameth'Aran, a bit down the coast, with white towers and a market. This is before the world broke. I mean that. Before." },
        { kind = "say", text = "There was the war, and the demons, and the whole world came apart down the middle, and her town was in the middle. He'd been away that day." },
        { kind = "say", text = "He'd been away. That's all I ever got about it. I didn't push." },
        { kind = "note", text = "Leave that where it is, and go on." },
        { kind = "say", text = "Druids can go to sleep, you know, for ages at a time. They did it by the hundred, after that. It was for the good of the world or what have you. I'd say he had his own reasons." },
        { kind = "say", text = "Ten thousand years, he was under. The same girl in every dream. You'd think that'd wear off." },
        { kind = "emote", text = "wipes something off the log with one sleeve." },
        { kind = "say", text = "They woke him up in the end, and he went for a walk along the coast. He wasn't looking for anything. He came through some trees and there was a bit of white wall, and he knew what street he was on." },
        { kind = "say", text = "She was there. She was standing in the road." },
        { kind = "say", text = "You could see through her, and she didn't know him. She didn't know anything. It was still that day, where she was. It'd been that day the whole time." },
        { kind = "say", text = "Now, I said to the harbour master, well, that's something, he's found her, he can go and see her. And he looked at me as if I'd kicked a dog." },
        { kind = "say", text = "She was stuck in it. Do you see? Somebody was going to have to go in there with a blade and cut her out of it, and he'd gone all that way and he couldn't lift his hand." },
        { kind = "note", text = "Slow, and very plain." },
        { kind = "say", text = "That's what he was doing on my dock. He was looking at everybody who got off the boat. He was after someone with a sword and a kind face, and he was going to ask them to kill her for him." },
        { kind = "note", text = "Look at whoever has a sword. Wait for an answer, and nod, whatever it is." },
        { kind = "say", text = "Would you have done it?" },
        { kind = "say", text = "He found somebody. I was there. I heard him ask. He was ever so polite about it.", variants = {
          Horde = "He found somebody. I was there with a load of rope and my hood up, and I heard him ask. He was ever so polite about it. I was glad it wasn't me.",
        } },
        { kind = "say", text = "They came back in the evening. They'd got her necklace, and they put it in his hand, and then they just stood about. I offered them a bit of fish. I didn't know what else you do." },
        { kind = "say", text = "Then I looked round and there was a woman on the dock who hadn't come off any boat." },
        { kind = "note", text = "So quietly that they have to lean in." },
        { kind = "say", text = "He said, do you hate me? She said no. She said some more that I won't repeat, because it wasn't said to me. It took about as long as it takes to tie a boot." },
        { kind = "say", text = "Then it was only the wind again." },
        { kind = "emote", text = "gets up, and pushes the log back where it was." },
        { kind = "say", text = "He's still there most mornings. I leave a gap when I stack." },
      },
    },
  },
})
