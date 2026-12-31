local _, ns = ...

-- Bundled lore retelling: Myzrael (Arathi Highlands). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:myzrael",
  schema = 1,
  rev = 2,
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
    { heading = "Names", text = "Myzrael, who calls herself a princess of the earth.\nFozruk, a stone giant who walks round and round.\nThe prospector who tells it, invented for the tale. So is most of what the princess says." },
    { heading = "Places", text = "The Arathi Highlands, with their circles of standing stones.\nDrywhisker Gorge, where the kobolds live." },
    { heading = "Facts", text = "She speaks to people through crystals, and says that giants have locked her up.\nShe asks for motes, then for three keys, then for the giant's rod.\nThe giants were made to protect the world. She was locked away because she had gone mad.\nThose who freed her had to fight her." },
    { heading = "If asked...", text = "Is she a princess? \"She said she supposed so. I never asked what of.\"\nDo the giants speak? \"They do if they have to. It isn't often, and I'd listen.\"\nIs she still down there? \"Put your ear to the ground. No? Good. Don't answer her.\"" },
    { heading = "Sources", text = "Myzrael - https://warcraft.wiki.gg/wiki/Myzrael\nThe Princess Trapped - https://warcraft.wiki.gg/wiki/The_Princess_Trapped\nStones of Binding - https://warcraft.wiki.gg/wiki/Stones_of_Binding\nBreaking the Keystone - https://warcraft.wiki.gg/wiki/Breaking_the_Keystone\nFozruk - https://warcraft.wiki.gg/wiki/Fozruk\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You are the prospector, grown old. You still talk to her a little. Do her voice warm, close, and never in a hurry. Do not warn them." },
        { kind = "emote", text = "holds a small stone up to one ear, and listens." },
        { kind = "say", text = "I get asked if I'm lonely. I tell people I once had a very long conversation with a rock." },
        { kind = "say", text = "It was in the Arathi Highlands. I was prospecting on my own, and I'd not spoken to a soul since the spring. There are crystals there, in the grass, about knee high. I sat down next to one to see to my foot.", variants = {
          Dwarf = "It was in the Arathi Highlands. I was out on my own, the way we do, and I'd not spoken to another dwarf since the spring. There are crystals there, in the grass, about knee high. I sat down next to one to see to my foot.",
        } },
        { kind = "say", text = "It said, \"Oh, thank goodness.\"" },
        { kind = "say", text = "I looked behind it. I'm not a fool. There was just the voice, and it was the nicest voice. You know how somebody sounds when they've been crying and they don't want to be a bother?" },
        { kind = "say", text = "\"I'm Myzrael,\" it said. \"I'm a princess, I suppose, if that means anything down here. The giants shut me in. I can't remember what grass smells like. Would you tell me?\"" },
        { kind = "say", text = "I told her about grass. I must have talked for an hour. The stars came out. She'd say, \"Go on.\"" },
        { kind = "say", text = "Then she said there was just one little thing, if it wasn't any trouble." },
        { kind = "note", text = "Small things first. Then a little larger." },
        { kind = "say", text = "It was some shiny dust. The kobolds had it. I'd have fetched it for anyone. Then there were three keys, on three old stones, and those had things sitting on them that didn't want me to. That was some trouble." },
        { kind = "say", text = "\"You're so good to me,\" she'd say. She was louder now. I woke up one night because I thought I'd felt the ground laugh." },
        { kind = "emote", text = "takes the stone away from their ear, looks at it, and puts it back." },
        { kind = "say", text = "There was one thing left, and a giant had it. You see him on the skyline up there. He goes round and round those hills all on his own, and he doesn't stop for the night." },
        { kind = "say", text = "\"He's my jailer,\" she said. \"He's cruel. He's got a rod that opens the last lock. You'll take it from him, and I'll be free, and you'll see me, my dear, just as I am.\"" },
        { kind = "anim", token = "PONDER" },
        { kind = "say", text = "I sat up on that hill till morning, and he went by, and he went by. I've told this many times. I'd like somebody else to do it for once." },
      },
      choice = {
        prompt = "What would you have done?",
        options = {
          { label = "Open the last lock", target = "open" },
          { label = "Ask the giant first", target = "ask" },
          { label = "Pack up and go", target = "leave" },
        },
      },
    },
    open = {
      lines = {
        { kind = "say", text = "Bless you, I did as well. I waited till he'd bent down to drink. It wasn't pretty and it wasn't quick. He looked at me at the end of it, and he wasn't angry. I'd never seen anything so frightened." },
        { kind = "say", text = "I put the rod in the stone. It turned like butter. There was another of them coming, running, over the tops, and he was shouting. I only got the one word. \"Stop.\"" },
        { kind = "say", text = "The ground came open and up she got. She was crystal, and fire, and she was as tall as a church. She hadn't got a face. She'd never said that she had. That lovely voice came out of all of her at the same time." },
        { kind = "emote", text = "drops the stone, and stares at the empty hand." },
        { kind = "say", text = "\"Thank you, my dear,\" she said. \"What do you smell like?\"" },
        { kind = "say", text = "There were some people camped nearby, and it took every one of them to put her back. I lost my hat. You'll have to talk to this side, I don't hear on the other." },
      },
      next = "hills",
    },
    ask = {
      lines = {
        { kind = "say", text = "That's sensible. I went and stood in his road, with my hat off. You could feel each step come up through your boots. He stopped. I don't suppose he'd ever had anybody just stand there." },
        { kind = "say", text = "I said, \"What did she do?\" He thought about it. It was like listening to a mill. Then he got down on one knee, and he wrote something in the mud with his finger." },
        { kind = "say", text = "I couldn't read it. He could see I couldn't. He did me a drawing. It was a little house, and there was another little house, and there was a line underneath. Then he wiped away everything that was over the line." },
        { kind = "emote", text = "draws a small house on the ground, and wipes it away with one hand." },
        { kind = "say", text = "He got up and off he went again. There wasn't any treasure. He'd got his back to a door, that's all it was, and he'd never once had a day off." },
        { kind = "say", text = "I went to get my things. \"Did you get it?\" she said. I said I hadn't. I noticed that she didn't call me her dear." },
      },
      next = "hills",
    },
    leave = {
      lines = {
        { kind = "say", text = "You're harder than you look. I did pack. It took me all morning, and I've not got much. I didn't know she was lying, you see. I'd just begun to feel that I was being thanked an awful lot." },
        { kind = "say", text = "\"Where are you going?\" she said. I said I was going home. \"You promised,\" she said. I hadn't. I was nearly sure that I hadn't." },
        { kind = "say", text = "She cried. I could hear it a mile off. Then it stopped, right in the middle, like when you put a cup down. \"There'll be another one,\" she said. She sounded perfectly all right." },
        { kind = "emote", text = "puts the stone down on the ground, and moves it away with one foot." },
        { kind = "say", text = "I couldn't leave it alone, I went back in the spring. There she was, in the grass. Somebody had put his coat down next to her, folded, and his lunch. He'd gone off to look for some keys." },
      },
      next = "hills",
    },
    hills = {
      lines = {
        { kind = "note", text = "Everyone is together again. Speak as an old man, or an old woman, by a fire." },
        { kind = "say", text = "I'm not sure I did right. I've turned it over for thirty years. She never asked me for a bad thing. It was always just a bit more than the last one." },
        { kind = "say", text = "There's a giant still going round up there. If you see him, you might take your hat off to him. He won't know what to do." },
        { kind = "emote", text = "picks up the stone, listens for a moment, and shakes their head." },
        { kind = "say", text = "No, dear. I'm with people." },
      },
    },
  },
})
