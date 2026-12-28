local _, ns = ...

-- Bundled lore retelling: Mankrik and Olgra (The Barrens). Original wording; facts from the
-- cited warcraft.wiki.gg pages, with the quest that WoW: Forever added. Draft for owner review.
ns.Story.Register({
  id = "b:mankrik",
  schema = 1,
  rev = 1,
  title = "The Question at the Crossroads",
  start = "main",
  meta = {
    author = "tjoffe75",
    lang = "en",
    summary = "An orc asks every traveller the same question. Almost nobody thinks to ask him one back.",
    zones = { "The Barrens" },
    faction = "Horde",
    tone = "tragic",
    tags = { "love", "orc", "quilboar", "crossroads", "grief" },
    suits = { "Orc", "Tauren", "Horde" },
  },
  background = {
    { heading = "Names", text = "Mankrik, an orc warrior who waits at the Crossroads.\nOlgra, his wife, a warrior too.\nThe Bristlebacks, a quilboar tribe.\nThe Razormanes, another quilboar tribe.\nA tauren druid, unnamed, who saved Mankrik." },
    { heading = "Places", text = "The Crossroads, the Horde's busy post in the Barrens.\nThe Gold Road, which runs through the Barrens.\nA small tauren camp, two huts west of the road and south of the Crossroads." },
    { heading = "Facts", text = "Mankrik and Olgra fought quilboar side by side at a small tauren camp.\nShe held three of them alone while he drew others away.\nBoth were overwhelmed. A tauren druid found Mankrik on the Gold Road.\nHe asks travellers at the Crossroads to look for her.\nShe had died at the camp.\nIn Forever, travellers bring back her bone jewellery for a memorial he is building." },
    { heading = "If asked...", text = "Why did he not go himself? \"He was carried in half dead. And I think he was afraid of the answer.\"\nDid he find peace? \"No. He found something to build.\"\nWhat did her jewels look like? \"Polished bone. She wore a lot of it.\"\nIs he still there? \"Go and see. And use her name.\"" },
    { heading = "Sources", text = "Mankrik - https://warcraft.wiki.gg/wiki/Mankrik\nOlgra - https://warcraft.wiki.gg/wiki/Olgra\nLost in Battle - https://warcraft.wiki.gg/wiki/Lost_in_Battle\nHer Name Is Olgra - https://warcraft.wiki.gg/wiki/Her_Name_Is_Olgra\nRetold in original words for lmtyas by tjoffe75." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "People may smile when they hear Mankrik's name. Let them. The smile makes the ending land." },
        { kind = "emote", text = "turns a small piece of pale bone between two fingers." },
        { kind = "say", text = "If you have ever walked through the Crossroads, you have met Mankrik. You may not have stopped." },
        { kind = "say", text = "Big orc. Bandages. He asks everyone who passes the same thing: have you seen my wife?", variants = {
          Orc = "One of ours. Big, bandaged, proud. He asks everyone who passes the same thing: have you seen my wife?",
          Alliance = "I had this from a trader who deals with both sides. A big orc, bandaged, asks everyone there the same thing: have you seen my wife?",
        } },
        { kind = "say", text = "Folk joke about it. They shout the question across the road at each other, and they laugh." },
        { kind = "say", text = "I laughed too, once. Then I sat down beside him, and he told me the rest.", variants = {
          Alliance = "I laughed too, at first. Then the trader told me the rest of it, and I stopped.",
        } },
        { kind = "anim", token = "SIT" },
        { kind = "say", text = "They were both warriors. You should know that first. He did not lose a wife who was waiting at home." },
        { kind = "say", text = "They were at a little tauren camp, only a couple of huts, when the quilboar came out of the thorns." },
        { kind = "say", text = "She took on three Bristlebacks by herself. When he tells it, he says that twice, and he holds up three fingers." },
        { kind = "emote", text = "holds up three fingers, and looks at them." },
        { kind = "say", text = "But more came, and more behind those. So he did the clever thing. He ran, and shouted, and drew some of them after him." },
        { kind = "say", text = "It worked. That is the cruel part. It worked, and when he looked back, others had taken their place around her." },
        { kind = "note", text = "Wait here. Count to three." },
        { kind = "say", text = "He turned to fight his way back to her. One orc, against all of that. You can guess how far he got." },
        { kind = "say", text = "A tauren druid found him on the Gold Road and put him back together. The druid did not find anyone else.", variants = {
          Tauren = "A druid of my own people found him on the Gold Road and put him back together. The druid did not find anyone else.",
        } },
        { kind = "say", text = "So now he stands at the Crossroads and asks. He cannot walk that far yet, he says. Perhaps that is even true." },
        { kind = "say", text = "Somebody did go, in the end. South, over the bridge, to the two huts. She was there. She had never left." },
        { kind = "emote", text = "is silent for a while, and lets the fire speak." },
        { kind = "say", text = "They came back to tell him. He thanked them, very politely, and I am told that was the worst of it." },
        { kind = "say", text = "And then he asked for one thing more. She loved ornaments made of bone, and she wore a great many. The raiders had taken them." },
        { kind = "say", text = "He wanted those back. Not for himself. He is building her a memorial, and she should have her own things there." },
        { kind = "say", text = "Now here is what I have been waiting to ask you. In all this time, did any of you wonder what she was called?" },
        { kind = "note", text = "Give them a real chance to answer. If someone knows the name, nod and let them say it." },
        { kind = "say", text = "Hardly anybody does. We all say Mankrik's wife, as if that were a name." },
        { kind = "emote", text = "sets the piece of bone down gently, close to the fire." },
        { kind = "say", text = "Olgra. She was called Olgra, and she held off three." },
        { kind = "say", text = "So when you pass the Crossroads, stop for a moment. Do not wait for his question. Say her name first." },
        { kind = "anim", token = "SALUTE" },
      },
    },
  },
})
