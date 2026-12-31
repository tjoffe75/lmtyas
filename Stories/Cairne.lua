local _, ns = ...

-- Bundled lore retelling: Cairne Bloodhoof and the road to Mulgore (Mulgore). Original wording;
-- facts from the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:cairne",
  schema = 1,
  rev = 2,
  title = "Counting the Wagons",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "An old chieftain counts his people every evening, and every evening there are fewer. Then strangers come up from the sea.",
    zones = { "Mulgore", "The Barrens" },
    faction = "Horde",
    tone = "heroic",
    tags = { "cairne", "tauren", "thrall", "journey", "mulgore" },
    suits = { "Tauren", "Orc", "Horde" },
  },
  background = {
    { heading = "Names", text = "Cairne Bloodhoof, chieftain of the Bloodhoof tribe.\nThrall, who had just brought the orcs over the sea.\nBaine, Cairne's son.\nThe centaur, who hunted the tauren across the plains.\nThe girl from the third wagon, her mother and her aunt, invented for the tale. So is the counting." },
    { heading = "Places", text = "The Barrens, the dry plains where the tauren wandered.\nMulgore, green plains behind a ring of mountains.\nThunder Bluff, the city on the mesas." },
    { heading = "Facts", text = "The tauren were nomads, and the centaur were close to wiping them out.\nCairne saw Thrall fight centaur, and was drawn to these strangers.\nThrall's orcs guarded the tauren caravan across the Barrens to Mulgore.\nCairne later came to Stonetalon to repay the debt, and pledged his people to the Horde.\nThe tauren built Thunder Bluff, their first city." },
    { heading = "If asked...", text = "Did he really count the wagons? \"She says so, and I wouldn't like to be the one to tell her otherwise.\"\nWhy did the orcs help? \"They were lost. And they knew what it was to be chased.\"\nWhere is Cairne now? \"Top of Thunder Bluff. Wave, if you see him. He'll have to start again.\"" },
    { heading = "Sources", text = "Cairne Bloodhoof - https://warcraft.wiki.gg/wiki/Cairne_Bloodhoof\nMulgore - https://warcraft.wiki.gg/wiki/Mulgore\nThunder Bluff - https://warcraft.wiki.gg/wiki/Thunder_Bluff\nTauren - https://warcraft.wiki.gg/wiki/Tauren\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "A child told you this, and you tell it in her way. Warm, a bit rambling. The counting comes back three times." },
        { kind = "emote", text = "sets a row of small stones on the ground, and counts them under their breath." },
        { kind = "say", text = "There's a tauren girl in Thunder Bluff who carries water for the visitors, and she was in the third wagon. That's how she starts. \"I was in the third wagon.\"", variants = {
          Tauren = "My niece was in the third wagon. That's how she starts. \"I was in the third wagon,\" she says, and we all go and get a cushion.",
        } },
        { kind = "say", text = "She was six. They didn't have a city then, they didn't have so much as a wall. They went wherever the grass was. She'd never slept in anything that hadn't got wheels." },
        { kind = "say", text = "Every evening the chief came by. Cairne Bloodhoof. He'd go along the whole line and put his hand on every wagon, one after another, and his lips would be moving. She thought he was saying goodnight to them." },
        { kind = "say", text = "She asked her mother if he said goodnight to theirs. Her mother told her yes." },
        { kind = "emote", text = "takes away two of the stones, without saying anything about it." },
        { kind = "say", text = "It was the centaur. They'd been hunting the tauren for longer than there'd been anyone to write it down. They'd come in at dusk, from two sides. She remembered the noise, and being sat on by an aunt." },
        { kind = "say", text = "He knew about a place where there was grass and water and mountains all the way round it. Mulgore. He'd told the children so often that they'd got a skipping song about it. It was the other side of the Barrens." },
        { kind = "say", text = "He'd worked out how many he'd lose, crossing it. He was a chief, he'd have had to. They stayed where they were." },
        { kind = "note", text = "Pause. Take away one more stone." },
        { kind = "say", text = "One morning there was a row going on over the hill, and Cairne went to have a look, and she went after him, because nobody was watching her." },
        { kind = "say", text = "There were green people. She'd never seen a green person. They'd got centaur all round them, and one of them was laughing.", variants = {
          Orc = "There were green people. That was us. She'd never seen one before. We'd got centaur all round us, and she'll tell you that one of us was laughing, and I'd like to know who.",
        } },
        { kind = "anim", token = "ROAR" },
        { kind = "say", text = "Cairne waited till they'd done. He had lovely manners. Then he walked down to the one with the big hammer, who was Thrall, and told him that was very nicely done, and asked could he help him at all." },
        { kind = "say", text = "Thrall said he was lost." },
        { kind = "anim", token = "LAUGH" },
        { kind = "say", text = "He'd come over the ocean because a prophet had told him to, and he'd been told to find an oracle, and he hadn't thought to ask where. Cairne knew where. Thrall said, in that case, was there anything heavy that wanted carrying?" },
        { kind = "say", text = "They walked the whole way with them. The orcs went on the outside. There was one on her side with a bad tooth, she says, and he'd bang on the wagon with his fist every night, to tell her he was still there." },
        { kind = "emote", text = "puts the stones that were taken away back again, in a ring round the others." },
        { kind = "say", text = "The first evening, Cairne came along the line with his hand out. He got as far as the last wagon. Then he went back up to the front and he did it all over again." },
        { kind = "note", text = "Let them guess it. Someone usually does." },
        { kind = "say", text = "Her mother was watching him do it. She had to go and stand behind the wagon for a while." },
        { kind = "say", text = "When they got there it was just as he'd said. There was so much grass that you couldn't see the little ones. She lost a doll in it. \"It's still there,\" she says, as if somebody ought to go and look." },
        { kind = "say", text = "The orcs said goodbye and went off up into the mountains to find their oracle. You'd think that was that. A few days later Thrall heard somebody puffing up the path behind him, and it was Cairne, with every warrior he'd got." },
        { kind = "say", text = "\"You walked with us,\" he said. He'd come all that way on those knees to say it. That's how the tauren came to be in the Horde." },
        { kind = "emote", text = "pushes all the stones together, with the side of one hand." },
        { kind = "say", text = "They've got a city now, up on the rocks, with lifts. He's got the top of it. If you're out late, she says, you'll see him on the edge, looking down at the fires, with his mouth going." },
        { kind = "say", text = "She's ten now, and she knows what he's doing. She waves to him. He loses his place, and has to start again." },
        { kind = "anim", token = "NOD" },
      },
    },
  },
})
