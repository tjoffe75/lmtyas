local _, ns = ...

-- Bundled lore retelling: Foreman Oslow and the bridge at Lakeshire (Redridge Mountains).
-- Original wording; facts from the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:oslow",
  schema = 1,
  rev = 2,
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
    { heading = "Names", text = "Foreman Oslow, who builds the bridge.\nMagistrate Solomon, who is waiting for it.\nThe one who burns the reports, and the reports themselves, invented for the tale." },
    { heading = "Places", text = "Lakeshire, on the shore of Lake Everstill.\nThe bridge. It is the only way in on foot." },
    { heading = "Facts", text = "Orcs from Blackrock besiege the region, and the bridge was damaged.\nOslow's tools were coming by boat. The orcs sank it with a catapult.\nGnolls stole a shipment of his material.\nHe pays travellers to fetch both. The bridge is still not done." },
    { heading = "If asked...", text = "Is it finished yet? \"Next week.\"\nCan you cross it? \"Everybody does. That's his eighth report.\"\nHow old are these reports? \"There was a mouse living in the first one. It had been there for some time.\"" },
    { heading = "Sources", text = "Foreman Oslow - https://warcraft.wiki.gg/wiki/Foreman_Oslow\nThe Lost Tools - https://warcraft.wiki.gg/wiki/The_Lost_Tools\nLakeshire - https://warcraft.wiki.gg/wiki/Lakeshire\nMagistrate Solomon - https://warcraft.wiki.gg/wiki/Magistrate_Solomon\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You found these in a sack, and you have been lighting fires with them. Read each one before it goes in. The foreman believes every word he writes." },
        { kind = "emote", text = "takes a very thick pile of paper out of a sack, and gets ready to put the top one on the fire." },
        { kind = "say", text = "Lakeshire's town hall was throwing these out. They're good and dry. I've been doing my fires with them since Tuesday. I made the mistake of reading one." },
        { kind = "say", text = "\"First report. My lord Magistrate, work on the bridge has begun. We'll be done next week. Your servant, Oslow, Foreman.\"", variants = {
          Human = "\"First report. My lord Magistrate, work on the bridge has begun. We'll be done next week. Your servant, Oslow, Foreman.\" I see that some of you have been to Lakeshire. Don't spoil it for the others.",
        } },
        { kind = "emote", text = "drops an invisible sheet into the fire, and takes the next one." },
        { kind = "say", text = "\"Second report. There's been a small delay. The tools were to come over the bridge. It's been pointed out to me that there isn't a bridge. We're sending them by boat.\"" },
        { kind = "say", text = "\"Third report. The orcs have got a catapult.\"" },
        { kind = "note", text = "Look up from the page after that one. Then turn it over, as if there might be more on the back." },
        { kind = "say", text = "\"Fourth report. The toolbox is at the bottom of the lake. You can see it on a clear day. I've got the men standing on the shore looking at it, and they're in good heart. We'll be done next week.\"" },
        { kind = "say", text = "\"Fifth report. A kind stranger has dived for the toolbox. There was a monster. We've got a hammer, my lord! We haven't got any wood. Gnolls came for it in the night.\"" },
        { kind = "say", text = "\"Sixth report. I went over to have a word with the gnolls. They've built a very nice bridge.\"" },
        { kind = "anim", token = "CRY" },
        { kind = "anim", token = "SHRUG" },
        { kind = "say", text = "\"Seventh report. You ask why there are eleven men on the bridge and one of them's working. He's got the hammer, my lord. I can't have ten men standing about on the shore, it looks bad.\"" },
        { kind = "say", text = "\"Eighth report. I'm sorry to have to raise the matter of the public. They will walk on it. I've put up a sign to say that it isn't finished. They stop on the bridge to read the sign.\"" },
        { kind = "emote", text = "holds that one over the fire, thinks better of it, and puts it in a pocket." },
        { kind = "say", text = "There's a gap here. That's Tuesday and Wednesday, those were good fires." },
        { kind = "say", text = "\"Sixty-third report. My boy started today, my lord. He's a good lad. I've shown him the hammer.\"" },
        { kind = "say", text = "\"Sixty-fourth report. He dropped it.\"" },
        { kind = "note", text = "Turn the last page over. Read it slowly, as something quite wonderful." },
        { kind = "say", text = "\"Sixty-fifth report. It's a clear day. We can see it from here. The men are in good heart.\"" },
        { kind = "emote", text = "squares up what is left of the pile, and puts it back in the sack." },
        { kind = "say", text = "I've started buying wood." },
      },
    },
  },
})
