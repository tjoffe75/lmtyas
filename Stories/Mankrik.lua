local _, ns = ...

-- Bundled lore retelling: Mankrik and Olgra (The Barrens). Original wording; facts from the
-- cited warcraft.wiki.gg pages, with the quest that WoW: Forever added.
ns.Story.Register({
  id = "b:mankrik",
  schema = 1,
  rev = 3,
  title = "The Question at the Crossroads",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "An orc asks every traveller the same question. Almost nobody thinks to ask him one back.",
    zones = { "The Barrens" },
    faction = "Horde",
    tone = "tragic",
    tags = { "love", "orc", "quilboar", "crossroads", "grief" },
    suits = { "Orc", "Tauren", "Horde" },
  },
  background = {
    { heading = "Names", text = "Mankrik, an orc warrior who waits at the Crossroads.\nOlgra, his wife, a warrior too.\nThe Bristlebacks, a quilboar tribe.\nThe Razormanes, another quilboar tribe.\nA tauren druid, unnamed, who saved Mankrik.\nThe cook who tells it, invented for the tale. So is the board with the specials." },
    { heading = "Places", text = "The Crossroads, the Horde's busy post in the Barrens.\nThe Gold Road, which runs through the Barrens.\nA small tauren camp, two huts west of the road and south of the Crossroads." },
    { heading = "Facts", text = "Mankrik and Olgra fought quilboar side by side at a small tauren camp.\nShe held three of them alone while he drew others away.\nBoth were overwhelmed. A tauren druid found Mankrik on the Gold Road.\nHe asks travellers at the Crossroads to look for her.\nShe had died at the camp.\nIn Forever, travellers bring back her bone jewellery for a memorial he is building." },
    { heading = "If asked...", text = "Why did he not go himself? \"He told me it was his leg.\"\nDid he find peace? \"He's started sitting down to eat.\"\nWhat did her jewels look like? \"Bone. Big pieces. You'd have heard her in the next valley.\"\nIs he still there? \"Go and see. Use her name.\"" },
    { heading = "Sources", text = "Mankrik - https://warcraft.wiki.gg/wiki/Mankrik\nOlgra - https://warcraft.wiki.gg/wiki/Olgra\nLost in Battle - https://warcraft.wiki.gg/wiki/Lost_in_Battle\nHer Name Is Olgra - https://warcraft.wiki.gg/wiki/Her_Name_Is_Olgra\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Talk about soup. People may smile when they hear his name. Let them." },
        { kind = "emote", text = "hangs a pot over the fire, stirs it, and tastes it." },
        { kind = "say", text = "I cooked at the Crossroads for two years. You learn who eats and who doesn't.", variants = {
          Alliance = "I cooked at the Crossroads for two years. Yes, me. I kept my hood up, and they liked the dumplings. You learn who eats and who doesn't.",
        } },
        { kind = "say", text = "Wolf riders eat standing. Peons eat anything. And there was a big fellow in bandages who came to the counter every day, held out his bowl, and asked me if I'd seen his wife." },
        { kind = "say", text = "Go on, you can laugh. Everyone does. Mankrik's wife! They shouted it across the yard if somebody lost a hat." },
        { kind = "say", text = "I used to say no, sorry, do you want bread with that?" },
        { kind = "say", text = "One night it poured, and there was only him in, and he stayed on the bench. I asked him what she was like." },
        { kind = "anim", token = "SIT" },
        { kind = "say", text = "Better with an axe than he was. That came first. She couldn't stand my sort of soup." },
        { kind = "say", text = "They'd been at a little tauren camp south of there, two huts, when the quilboar came. She took three of them on by herself. He held three fingers up to show me, and then he forgot to put them down." },
        { kind = "say", text = "There were more coming, and he thought if he ran and made a noise they'd go after him. They did, too. He'd got it right." },
        { kind = "say", text = "Then he looked round. Others had come up out of the thorns behind him, and he couldn't see her for them." },
        { kind = "emote", text = "stops stirring." },
        { kind = "say", text = "A druid picked him up off the Gold Road, more dead than not. There was only him to pick up.", variants = {
          Tauren = "One of our druids picked him up off the Gold Road, more dead than not. There was only him to pick up.",
        } },
        { kind = "say", text = "I asked why he didn't go back down there and look. He said his leg wasn't right yet. I'd seen him carry an anvil that morning." },
        { kind = "note", text = "Let that one go by without a look." },
        { kind = "say", text = "Somebody did go, in the end. It was some traveller, just passing, who'd been asked like everybody else. It isn't even far. You go south and over the bridge." },
        { kind = "say", text = "She was by the huts." },
        { kind = "say", text = "They told him at my counter. He said thank you. He said it was good of them to go out of their way. Then he held out his bowl, and I filled it." },
        { kind = "emote", text = "wipes both hands on a cloth, and folds the cloth twice." },
        { kind = "say", text = "She'd worn bone, carved bone, great heaps of it. He said you could hear her coming. The quilboar took it all, and he's been getting it back since, a piece at a time. People bring it in. He's building something to put it in." },
        { kind = "say", text = "I've told this a fair few times now, and I always wait at this bit to see. Did anybody want to ask me her name?" },
        { kind = "note", text = "Really wait. If someone knows it, let them say it." },
        { kind = "say", text = "It's Olgra." },
        { kind = "say", text = "We had a board up for the day's specials. I wrote it on there, just that, and I left it up all summer. Every so often someone would come to the counter and order it, and then I'd tell them." },
      },
    },
  },
})
