local _, ns = ...

-- Bundled lore retelling: Hemet Nesingwary's lost book (Stranglethorn Vale). Original wording;
-- facts from the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:nesingwary",
  schema = 1,
  rev = 2,
  title = "The Book That Blew Away",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "The greatest hunter alive wrote it all down, and the wind took it. One page has turned up. Your listeners say which.",
    zones = { "Stranglethorn Vale" },
    faction = "Neutral",
    tone = "humorous",
    tags = { "hunter", "dwarf", "stranglethorn", "book", "jungle" },
    suits = { "Dwarf", "Alliance", "Horde" },
  },
  background = {
    { heading = "Names", text = "Hemet Nesingwary, a dwarf and a famous hunter.\nBarnil Stonepot, his servant, who was checking the book.\nAjeck Rouack, who sends people after tigers.\nSir S. J. Erlgadin, who sends people after panthers.\nThe dealer in rare books who tells it, invented for the tale. So is what it says on the page." },
    { heading = "Places", text = "Nesingwary's Expedition, a camp in the north of Stranglethorn Vale." },
    { heading = "Facts", text = "Hemet has written down his hunts. The title is The Green Hills of Stranglethorn.\nBarnil was proofreading it when a wind scattered the pages through the jungle.\nHe asks travellers to bring back the pages they find.\nThe camp's three hunts are for tigers, panthers and raptors.\nWhat the pages say in this tale is invented." },
    { heading = "If asked...", text = "Is that really in the book? \"It's on my page. I can't speak for the ones in the river.\"\nDid Barnil get them all back? \"He gets a few in every week. It's usually the same few.\"\nDoes Hemet know? \"He asked me if it was one of his, and he lent me a handkerchief after. You tell me.\"" },
    { heading = "Sources", text = "Nesingwary's Expedition - https://warcraft.wiki.gg/wiki/Nesingwary's_Expedition\nHemet Nesingwary - https://warcraft.wiki.gg/wiki/Hemet_Nesingwary\nBarnil Stonepot - https://warcraft.wiki.gg/wiki/Barnil_Stonepot\nThe Green Hills of Stranglethorn - https://warcraft.wiki.gg/wiki/The_Green_Hills_of_Stranglethorn\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You deal in rare books, and you have only this one. Bring a crumpled piece of paper if you can. Your listeners choose what is on it." },
        { kind = "emote", text = "pulls a crumpled, muddy page out of one boot, and smooths it on one knee with great care." },
        { kind = "say", text = "Don't breathe on it, please. This is a first edition. It's also the only edition, and it's also the only page." },
        { kind = "say", text = "The author is Hemet Nesingwary. He shoots things. He's got a camp in the north of Stranglethorn, with a head on every post and a barrel at every table, and he'll tell you about the heads.", variants = {
          Dwarf = "The author is Hemet Nesingwary, a countryman of mine. He shoots things. He's got a camp in the north of Stranglethorn, with a head on every post. The beer's excellent. He'll tell you about the heads.",
        } },
        { kind = "say", text = "It took him years. Every beast he ever met, and what it said to him last. Its name is \"The Green Hills of Stranglethorn\". It was finished on a Sunday, and he handed it to his man Barnil to check the spelling." },
        { kind = "say", text = "\"There's only the one copy,\" he said." },
        { kind = "note", text = "Say it again, if you like. It is a dreadful sentence." },
        { kind = "say", text = "Barnil took it outdoors, because it was nice out. He squared the pages up on a barrel. Then he thought he'd just go in and get his spectacles." },
        { kind = "emote", text = "blows gently across the palm of one hand." },
        { kind = "say", text = "You could hear him in Booty Bay." },
        { kind = "anim", token = "GASP" },
        { kind = "say", text = "It's all over the jungle. There's a chapter in the river. I know a man who shot a panther, and it had page ninety stuck to its foot, and he said it was the best bit." },
        { kind = "say", text = "He's still at it, poor Barnil. He gets travellers by the sleeve, out of sight of the tent, and asks them ever so quietly if they've come across any paper." },
        { kind = "say", text = "I came across this. The rain's got at the middle, so I'll need your eyes. What would you say that is?" },
        { kind = "emote", text = "turns the page upside down, then back again." },
      },
      choice = {
        prompt = "What is on the page?",
        options = {
          { label = "A tiger", target = "tiger" },
          { label = "A panther", target = "panther" },
          { label = "A raptor", target = "raptor" },
        },
      },
    },
    tiger = {
      lines = {
        { kind = "say", text = "You think so? It could be a tiger. Let's see. \"I had followed the great cat for three days,\" it says, \"and I began to feel that we understood each other.\"" },
        { kind = "say", text = "\"On the fourth morning I came round a tree, and found my own footprints. On top of my footprints were the tiger's.\"" },
        { kind = "say", text = "\"It then occurred to me that the great cat had been following me for three days, and that it also felt we understood each other.\"" },
        { kind = "emote", text = "turns the page over, hoping for more." },
        { kind = "say", text = "\"I climbed the tree,\" it says. \"I can recommend the tree.\" The rest of that is mud." },
      },
      next = "back",
    },
    panther = {
      lines = {
        { kind = "say", text = "Of course, that's the black smudge. I'd put that down to jam. \"The panther,\" it says, \"is the most silent of all beasts. One never hears it.\"" },
        { kind = "say", text = "\"I sat in the dark for six hours and heard nothing at all. I was therefore quite certain that it was very near.\"" },
        { kind = "say", text = "\"At dawn I saw that I had been right. It was asleep. It had its head on my pack, and it had eaten my cheese.\"" },
        { kind = "emote", text = "turns the page over, hoping for more." },
        { kind = "say", text = "\"I did not shoot,\" it says. \"One does not shoot a guest.\" The rest of that is mud." },
      },
      next = "back",
    },
    raptor = {
      lines = {
        { kind = "say", text = "Is that a raptor? You're good at this. \"The raptor,\" it says, \"is cunning. It hunts in a group. One is sent ahead, to be looked at.\"" },
        { kind = "say", text = "\"I looked at it. It was a very fine one. It turned to the left, and it turned to the right, so that I could see all of it.\"" },
        { kind = "say", text = "\"I remember thinking that I had never met such an obliging raptor. I then remember thinking about the word group.\"" },
        { kind = "emote", text = "turns the page over, hoping for more." },
        { kind = "say", text = "\"I am a good runner,\" it says, \"for a dwarf.\" The rest of that is mud." },
      },
      next = "back",
    },
    back = {
      lines = {
        { kind = "say", text = "You'll be asking why I haven't given it back. I went there to. I walked into that camp with it in my hand, and Barnil saw it, and I've never had anyone look at me like that, before or since." },
        { kind = "say", text = "What I hadn't seen was who was in the chair behind him. \"What's that you've got?\" says Hemet Nesingwary. \"Is that one of mine?\"" },
        { kind = "note", text = "Hold still, with the page in your hand, like someone caught." },
        { kind = "say", text = "Barnil was shaking his head at me. It was tiny. You'd have had to be looking." },
        { kind = "say", text = "So I blew my nose on it." },
        { kind = "anim", token = "CHEER" },
        { kind = "say", text = "I've not paid for a supper in that camp since. It has brought the price down, I'm afraid. I'd have to describe the condition as fair." },
        { kind = "emote", text = "folds the page with great respect, and puts it back in the boot." },
      },
    },
  },
})
