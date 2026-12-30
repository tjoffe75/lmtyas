local _, ns = ...

-- Bundled lore retelling: Foreman Oslow and the bridge at Lakeshire (Redridge Mountains).
-- Original wording; facts from the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:oslow",
  schema = 1,
  rev = 1,
  title = "Progress on the Lakeshire Bridge",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "The bridge will be finished next week. It says so in every one of the foreman's reports, and there are a lot of them.",
    zones = { "Redridge Mountains" },
    faction = "Alliance",
    tone = "humorous",
    tags = { "bridge", "lakeshire", "foreman", "reports", "short" },
    suits = { "Human", "Alliance" },
  },
  background = {
    { heading = "Names", text = "Foreman Oslow, who builds the bridge.\nMagistrate Solomon, who is waiting for it." },
    { heading = "Places", text = "Lakeshire, on the shore of Lake Everstill.\nThe bridge. It is the only way in on foot." },
    { heading = "Facts", text = "Orcs from Blackrock besiege the region, and the bridge was damaged.\nOslow's tools were coming by boat. The orcs sank it with a catapult.\nGnolls stole a shipment of his material.\nHe pays travellers to fetch both. The bridge is still not done." },
    { heading = "If asked...", text = "Is it finished yet? \"Next week.\"\nCan you cross it? \"Everybody does. That is what annoys him.\"\nHow old are these reports? \"The first one has moss on it.\"" },
    { heading = "Sources", text = "Foreman Oslow - https://warcraft.wiki.gg/wiki/Foreman_Oslow\nThe Lost Tools - https://warcraft.wiki.gg/wiki/The_Lost_Tools\nLakeshire - https://warcraft.wiki.gg/wiki/Lakeshire\nMagistrate Solomon - https://warcraft.wiki.gg/wiki/Magistrate_Solomon\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Read the reports like a man who believes in every one of them. Lick your thumb for each new page." },
        { kind = "emote", text = "takes out a very thick pile of paper, and licks one thumb." },
        { kind = "say", text = "These come from the town hall of Lakeshire. I have only borrowed them. They are from the man who builds the bridge, and they are addressed to the magistrate." },
        { kind = "say", text = "First report. Work on the bridge has begun, my lord. We shall be done next week.", variants = {
          Human = "First report. Work on the bridge has begun, my lord. We shall be done next week. I see that some of you have been to Lakeshire. Please do not spoil it.",
        } },
        { kind = "say", text = "Second report. A small delay, my lord. The tools were to come over the bridge. It has been pointed out to me that there is no bridge. We are sending them by boat." },
        { kind = "say", text = "Third report. The orcs have a catapult." },
        { kind = "note", text = "Look up from the page after that one. Then turn it over, as if there might be more on the back." },
        { kind = "say", text = "Fourth report. My toolbox is at the bottom of the lake. I can see it on a clear day. My men stand on the shore and look at it. They are in good spirits. We shall be done next week." },
        { kind = "say", text = "Fifth report. A kind traveller has dived for the toolbox. There was a monster. We now have a hammer, my lord! What we do not have is wood. The gnolls came for it in the night." },
        { kind = "say", text = "Sixth report. I went to speak to the gnolls. They have built a very nice bridge." },
        { kind = "anim", token = "CRY" },
        { kind = "anim", token = "SHRUG" },
        { kind = "say", text = "Seventh report. You ask why there are eleven men on the bridge, and one of them is working. My lord, somebody must hold the hammer. The others are holding the bridge." },
        { kind = "say", text = "Eighth report. I must complain about the public. They walk on it. I have put up a sign that says that it is not finished. They stand on the bridge to read it." },
        { kind = "emote", text = "licks one thumb, and turns over about forty pages at once." },
        { kind = "say", text = "Sixty-third report. My lord, my son has started today. He is a good boy. I have shown him the hammer." },
        { kind = "say", text = "Sixty-fourth report. We shall be done next week." },
      },
    },
  },
})
