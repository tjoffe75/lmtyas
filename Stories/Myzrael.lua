local _, ns = ...

-- Bundled lore retelling: Myzrael (Arathi Highlands). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:myzrael",
  schema = 1,
  rev = 1,
  title = "The Princess Under the Stones",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "A sweet voice in a crystal begs to be let out. The listeners decide how far to help her. Every lock is there for a reason.",
    zones = { "Arathi Highlands" },
    faction = "Neutral",
    tone = "eerie",
    tags = { "crystal", "voice", "giants", "choice", "prison" },
    suits = { "Dwarf", "Alliance", "Horde" },
  },
  background = {
    { heading = "Names", text = "Myzrael, who calls herself a princess of the earth.\nFozruk, a stone giant who walks round and round.\nThe prospector, an invented figure of the tale." },
    { heading = "Places", text = "The Arathi Highlands, with their circles of standing stones.\nDrywhisker Gorge, where the kobolds live." },
    { heading = "Facts", text = "She speaks to people through crystals, and says that giants have locked her up.\nShe asks for motes, then for three keys, then for the giant's rod.\nThe giants were made to protect the world. She was locked away because she had gone mad.\nThose who freed her had to fight her." },
    { heading = "If asked...", text = "Is she a princess? \"She may be. It says nothing about what she is a princess of.\"\nDo the giants speak? \"One of them did. He said: stop. Nobody listened.\"\nIs she still down there? \"Put your ear to the ground. No? Good.\"" },
    { heading = "Sources", text = "Myzrael - https://warcraft.wiki.gg/wiki/Myzrael\nThe Princess Trapped - https://warcraft.wiki.gg/wiki/The_Princess_Trapped\nStones of Binding - https://warcraft.wiki.gg/wiki/Stones_of_Binding\nBreaking the Keystone - https://warcraft.wiki.gg/wiki/Breaking_the_Keystone\nFozruk - https://warcraft.wiki.gg/wiki/Fozruk\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Her voice is warm and near, and never in a hurry. Do not warn them. It is their choice." },
        { kind = "emote", text = "holds a small stone up to one ear, and listens." },
        { kind = "say", text = "In the Arathi Highlands there are crystals that stick up out of the grass. They are about so high. You would walk past them. Most people do. But one evening a prospector sat down to rest.", variants = {
          Dwarf = "In the Arathi Highlands there are crystals in the grass. You would walk past them. Most people do. But one evening one of our own prospectors sat down there to rest.",
        } },
        { kind = "say", text = "And one of the crystals said: oh, thank goodness." },
        { kind = "say", text = "He was not a stupid man. He looked behind it. But there was only the voice, and it was a lovely voice, like somebody who has been crying and does not want to be a bother." },
        { kind = "say", text = "My name is Myzrael, it said. The earth is my kingdom, and I am its princess. The giants have shut me up down here, in the dark. I cannot remember what grass smells like. Would you tell me?" },
        { kind = "say", text = "So he told her about the grass. They talked until the stars came out. It was so long since anyone had listened to him, too." },
        { kind = "say", text = "There is just one small thing that you could do for me, said the voice." },
        { kind = "note", text = "Small things first. Then a little larger." },
        { kind = "say", text = "It was some shiny dust that the kobolds had. That was no trouble. And then there were three keys. They lay on three old stones, and there were things that guarded them. That was some trouble." },
        { kind = "say", text = "And each time the voice was stronger. You are so good to me, it said. And once, in the night, he woke up because he thought that the ground had laughed." },
        { kind = "emote", text = "takes the stone away from their ear, looks at it, and puts it back." },
        { kind = "say", text = "Now there was only one thing left. A giant had it. You can see him from far off. He walks round and round those hills, day and night, all by himself. He never sleeps, and he never goes away." },
        { kind = "say", text = "He is my jailer, said the voice. He is cruel. He has a rod that opens the last lock. Take it from him. And then I shall be free, and you will see me, my dear, as I am." },
        { kind = "anim", token = "PONDER" },
        { kind = "say", text = "He sat on the hill that night, and he saw the giant come past, and go, and come past. And he had to make up his mind. I will let you do it for him." },
      },
      choice = {
        prompt = "Does he open the last lock?",
        options = {
          { label = "Open it, she has suffered enough", target = "open" },
          { label = "Ask the giant first", target = "ask" },
          { label = "Walk away", target = "leave" },
        },
      },
    },
    open = {
      lines = {
        { kind = "say", text = "He did it. I should have done it as well. He waited until the giant was bent over a stream. It took a long time, and it was not a pretty sight. And at the end it looked at him, and it was not angry. It was afraid." },
        { kind = "say", text = "He put the rod into the stone. It turned as if it had been oiled. And another giant came running over the hills, and it was shouting. It was only one word. Stop." },
        { kind = "say", text = "Then the ground opened, and she came up. She was tall. She was crystal and she was fire. She had no face. She had never said that she had one. And the lovely voice came out of all of it at once." },
        { kind = "emote", text = "drops the stone, and stares at the empty hand." },
        { kind = "say", text = "Thank you, my dear, it said. And now you. What do you smell like?" },
        { kind = "say", text = "He lived. I would not be telling you this if he had not. There were some travellers near, and it took all of them to put her down again. He lost his hat, and he lost the use of one ear." },
      },
      next = "hills",
    },
    ask = {
      lines = {
        { kind = "say", text = "He went down the hill, and he stood in the path of a giant, with his hat in his hand. The ground shook. And it stopped. I do not think that anyone had ever stood there before without a weapon." },
        { kind = "say", text = "He asked: what did she do? And the giant thought. You could hear it think. It sounded like a millstone. And it knelt down, and it wrote with one finger in the mud." },
        { kind = "say", text = "It was no writing that he knew. So it drew him a picture. There was a little house. There was another. And there was a line under them. And it took its hand, and wiped out everything that was above the line." },
        { kind = "emote", text = "draws a small house on the ground, and wipes it away with one hand." },
        { kind = "say", text = "Then it stood up, and it walked on. Round and round. He understood that it was not guarding a treasure. It was holding a door shut. It had never once had a day off." },
        { kind = "say", text = "He went back for his things. Well, said the voice, did you get it? No, he said. And for the first time it did not say my dear." },
      },
      next = "hills",
    },
    leave = {
      lines = {
        { kind = "say", text = "He packed his things. It was the hardest thing that he had ever done. He did not know that she was lying, you see. He only knew that he had not asked for anything, and that he was being thanked a great deal." },
        { kind = "say", text = "Where are you going, said the voice. Home, he said. You promised, said the voice. He had not. He was almost sure that he had not." },
        { kind = "say", text = "And it cried. He could hear it for a mile. And then it stopped, in the middle of a sob, as you would put down a cup. And it said, quite calmly: there will be another one." },
        { kind = "emote", text = "puts the stone down on the ground, and moves it away with one foot." },
        { kind = "say", text = "He went back in the spring. He had to know. The crystal stood there in the grass. And beside it somebody had laid down a coat, and a lunch, and gone off to look for some keys." },
      },
      next = "hills",
    },
    hills = {
      lines = {
        { kind = "note", text = "Everyone is together again. Speak as yourself." },
        { kind = "say", text = "He is an old man now, and he has never been able to say if he did right. I will tell you what he told me. She never asked him to do anything wrong, he said. She only asked for a little more." },
        { kind = "say", text = "So the giant is still walking there, or another one is. If you go to Arathi, you will see it against the sky. Do not be afraid of it. Lift your hat." },
        { kind = "emote", text = "picks up the stone, listens for a moment, and shakes their head." },
        { kind = "say", text = "No, dear. Not tonight." },
      },
    },
  },
})
