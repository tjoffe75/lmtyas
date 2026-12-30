local _, ns = ...

-- Bundled lore retelling: Hemet Nesingwary's lost book (Stranglethorn Vale). Original wording;
-- facts from the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:nesingwary",
  schema = 1,
  rev = 1,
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
    { heading = "Names", text = "Hemet Nesingwary, a dwarf and a famous hunter.\nBarnil Stonepot, his servant, who was checking the book.\nAjeck Rouack, who sends people after tigers.\nSir S. J. Erlgadin, who sends people after panthers." },
    { heading = "Places", text = "Nesingwary's Expedition, a camp in the north of Stranglethorn Vale." },
    { heading = "Facts", text = "Hemet has written down his hunts. The title is The Green Hills of Stranglethorn.\nBarnil was proofreading it when a wind scattered the pages through the jungle.\nHe asks travellers to bring back the pages they find.\nThe camp's three hunts are for tigers, panthers and raptors.\nWhat the pages say in this tale is invented." },
    { heading = "If asked...", text = "Is that really in the book? \"It was on my page. I cannot speak for the others.\"\nDid Barnil get them all back? \"He gets a few every week. Mostly the same few.\"\nDoes Hemet know? \"Barnil says he is waiting for the right moment.\"" },
    { heading = "Sources", text = "Nesingwary's Expedition - https://warcraft.wiki.gg/wiki/Nesingwary's_Expedition\nHemet Nesingwary - https://warcraft.wiki.gg/wiki/Hemet_Nesingwary\nBarnil Stonepot - https://warcraft.wiki.gg/wiki/Barnil_Stonepot\nThe Green Hills of Stranglethorn - https://warcraft.wiki.gg/wiki/The_Green_Hills_of_Stranglethorn\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Bring a crumpled piece of paper if your character carries one. Your listeners choose what is on it." },
        { kind = "emote", text = "pulls a crumpled, muddy page out of one boot, and smooths it on one knee." },
        { kind = "say", text = "This is literature. I found it in a jungle, and I will read it to you. But first I must tell you about the worst afternoon in a dwarf's life." },
        { kind = "say", text = "Up in the north of Stranglethorn there is a hunting camp. Good tents, good beer, and a head on every pole. It belongs to Hemet Nesingwary.", variants = {
          Dwarf = "Up in the north of Stranglethorn there is a hunting camp, and it belongs to one of ours. Hemet Nesingwary. Good tents, and better beer.",
        } },
        { kind = "say", text = "You will have heard of him. If you have not, he will tell you. There is nothing with teeth in this world that he has not looked at along a barrel." },
        { kind = "say", text = "And he wrote it all down. Every hunt, every beast. It took him years. He called it The Green Hills of Stranglethorn." },
        { kind = "say", text = "Then he gave it to his man Barnil. Read this through, he said. Mind the spelling. There is only the one copy." },
        { kind = "note", text = "Say \"only the one copy\" with great care." },
        { kind = "say", text = "So Barnil sat down outside, because it was a fine day. He put the pages in a neat pile. And he went to get his spectacles." },
        { kind = "emote", text = "blows gently across the palm of one hand." },
        { kind = "say", text = "They say that you could hear him in Booty Bay." },
        { kind = "anim", token = "GASP" },
        { kind = "say", text = "Pages went up the trees. Pages went down the river. There is a panther somewhere out there with chapter two on its foot." },
        { kind = "say", text = "And now poor Barnil stops everyone who passes. He asks quietly, so that Hemet will not hear. Have you seen a page? Any page?" },
        { kind = "say", text = "Well, I have one. And the rain has been at it, so I can only make out some of it. Now, what does that look like to you?" },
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
        { kind = "say", text = "A tiger! So it is. Hm. \"I had followed the great cat for three days,\" it says, \"and I began to feel that we understood each other.\"" },
        { kind = "say", text = "\"On the fourth morning I came round a tree, and there were my own footprints. And on top of my footprints were the tiger's.\"" },
        { kind = "say", text = "\"It then occurred to me that the great cat had been following me for three days, and that it also felt we understood each other.\"" },
        { kind = "emote", text = "turns the page over, hoping for more." },
        { kind = "say", text = "\"I climbed the tree,\" it says. \"I can recommend the tree.\" And the rest is mud." },
      },
      next = "back",
    },
    panther = {
      lines = {
        { kind = "say", text = "A panther, yes. That would be the black smudge. \"The panther,\" it says, \"is the most silent of all beasts. One never hears it.\"" },
        { kind = "say", text = "\"I sat in the dark for six hours and heard nothing at all. I was therefore quite certain that it was very near.\"" },
        { kind = "say", text = "\"At dawn I saw that I had been right. It was asleep. It had its head on my pack, and it had eaten my cheese.\"" },
        { kind = "emote", text = "turns the page over, hoping for more." },
        { kind = "say", text = "\"I did not shoot,\" it says. \"One does not shoot a guest.\" And the rest is mud." },
      },
      next = "back",
    },
    raptor = {
      lines = {
        { kind = "say", text = "A raptor. You have good eyes. \"The raptor,\" it says, \"is cunning. It hunts in a group. One is sent ahead, to be looked at.\"" },
        { kind = "say", text = "\"I looked at it. It was a very fine one. It turned to the left, and it turned to the right, so that I could see all of it.\"" },
        { kind = "say", text = "\"I remember thinking that I had never met such an obliging raptor. And then I remember thinking about the word group.\"" },
        { kind = "emote", text = "turns the page over, hoping for more." },
        { kind = "say", text = "\"I am a good runner,\" it says, \"for a dwarf.\" And the rest is mud." },
      },
      next = "back",
    },
    back = {
      lines = {
        { kind = "say", text = "And that is all I have. The greatest hunting book in the world, and I own half a page of it, and it smells of boot." },
        { kind = "say", text = "I did mean to give it back. I walked into that camp with it in my hand. There was Barnil, and he looked at me with such hope." },
        { kind = "say", text = "And there behind him sat the great man himself. He saw the paper. What have you got there, he said. Is that something of mine?" },
        { kind = "note", text = "Hold still, with the page in your hand, like someone caught." },
        { kind = "say", text = "Barnil was shaking his head at me, very, very slightly. So I looked Hemet Nesingwary in the eye. And I blew my nose on it." },
        { kind = "anim", token = "CHEER" },
        { kind = "say", text = "Barnil bought my supper. He has bought it ever since. So if you find a page out there, friends, be kind. Go in by the back." },
        { kind = "emote", text = "folds the page with great respect, and puts it back in the boot." },
      },
    },
  },
})
