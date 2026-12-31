local _, ns = ...

-- Bundled lore retelling: Hogger of the Riverpaw (Elwynn Forest). Original wording; facts from
-- the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:hogger",
  schema = 1,
  rev = 2,
  title = "Hogger of the Riverpaw",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "A gnoll, a bounty and three ways a farm lad might have met him, told by a regular who has had a few.",
    zones = { "Elwynn Forest" },
    faction = "Alliance",
    tone = "humorous",
    tags = { "gnoll", "bounty", "goldshire", "humor" },
    suits = { "Human", "Alliance" },
  },
  background = {
    { heading = "Names", text = "Hogger, the gnoll who led the Riverpaw pack.\nMarshal Dughan, who keeps order at Goldshire.\nThe farm lad and the regular who tells it, both invented for the tale.\nThe Defias Brotherhood, said to have armed the gnolls." },
    { heading = "Places", text = "Hogger Hill, in the southwest of Elwynn Forest.\nGoldshire, the village at the heart of the forest.\nThe Lion's Pride Inn, where travellers swap stories.\nStormwind, whose marshals set the bounty." },
    { heading = "Facts", text = "Hogger led the Riverpaw gnoll pack on Hogger Hill.\nThe pack raided farms and villages in Elwynn Forest.\nThe Defias Brotherhood is said to have supplied the gnolls with arms and guidance.\nStormwind marshals offered a reward for him; his claw was the proof.\nThe claw was handed to Marshal Dughan, who keeps Goldshire.\nYoung travellers met him early, and many misjudged him." },
    { heading = "If asked...", text = "Is Hogger real? \"As real as the bounty on him.\"\nIs he dead or not? \"Both. Go up there tomorrow and he'll be dead again.\"\nWho paid the bounty? \"The marshals of Stormwind, through Marshal Dughan.\"\nAnd the farm lad? \"Lovely boy. Don't ask him about the goose.\"" },
    { heading = "Sources", text = "Hogger - https://warcraft.wiki.gg/wiki/Hogger\nMarshal Dughan - https://warcraft.wiki.gg/wiki/Marshal_Dughan\nGnoll - https://warcraft.wiki.gg/wiki/Gnoll\nDefias Brotherhood - https://warcraft.wiki.gg/wiki/Defias_Brotherhood\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You have had a few, and you love this story more than you love the truth. Go fast, and argue with yourself." },
        { kind = "emote", text = "raises a mug that may or may not be there, and spills some of it." },
        { kind = "say", text = "Right, budge up. Who's got a drink? You'll want one. This is the Hogger one, and I'm telling it properly this time." },
        { kind = "say", text = "I got it off a fellow at the Lion's Pride with his hat squashed flat, and I never did find out if the hat was part of it.", variants = {
          Human = "My cousin in Goldshire told me this, and he'd swear to it on his mother's stew pot, which is saying something if you've ever had the stew.",
          Gnome = "I got it off an engineer who'd worked out on a napkin exactly how big the trap should've been. She still has the napkin.",
          Alliance = "A Stormwind guardsman told me this, and made me promise I wouldn't laugh. I lasted about a minute.",
        } },
        { kind = "say", text = "You know the hill, down in the southwest corner of Elwynn? Course you do. You've walked round it, same as I have." },
        { kind = "anim", token = "POINT" },
        { kind = "say", text = "That's Hogger's. Great big gnoll, boss of the Riverpaw, breath like a tanner's bucket, and he can't abide company." },
        { kind = "say", text = "His lot had been at the farms all spring. Chickens, mostly, and once a whole line of washing. Word was the Defias were slipping them weapons, and I'd believe it, because where does a gnoll get a decent axe?" },
        { kind = "say", text = "In the end Stormwind put a price on him. Bring Marshal Dughan one claw, down in Goldshire, and you'd drink free till winter. Plenty went up. They came down a lot quicker, the ones who did come down.", variants = {
          Horde = "There was a price on him. One claw, to the marshal in Goldshire. The orcs I know can't get through this part for laughing. One claw? They'd have brought him the hill.",
        } },
        { kind = "emote", text = "leans in, and lowers their voice by hardly anything." },
        { kind = "say", text = "Anyway. There was this farm lad. Nice boy, ears out to here, owned a pitchfork. He looks at that poster and thinks, well, how hard can it be?" },
        { kind = "say", text = "Now this is where the fights start, because I've heard it told three ways and been thrown out of the inn over two of them." },
      },
      choice = {
        prompt = "You pick. How did the farm lad face Hogger?",
        options = {
          { label = "Bravely, sword first", target = "brave" },
          { label = "Cleverly, with a trap", target = "clever" },
          { label = "He ran, and lived to tell it", target = "ran" },
        },
      },
    },
    brave = {
      lines = {
        { kind = "say", text = "Sword! Good, that's my favourite. It's his dad's, off the barn wall, and it's more rust than sword, but up he marches in broad daylight." },
        { kind = "say", text = "Gets to the top and shouts a challenge. He'd practised it on the cows. The gnolls all stop chewing and stare at him, they've never had one do a speech before." },
        { kind = "say", text = "Hogger hears him out, I'll give him that. Then he picks the boy up and throws him down the hill." },
        { kind = "emote", text = "mimes a very short flight and a very bad landing." },
        { kind = "say", text = "Next day, up he goes again. Same sword, new speech. Down he comes. The day after that it rained, and he still went." },
        { kind = "say", text = "Third go, he grabs that great hairy arm and won't let go, and when he hits the bottom he's got a claw in his fist. That's what he says. Could've been a bit of antler, if you ask me." },
      },
      next = "dughan",
    },
    clever = {
      lines = {
        { kind = "say", text = "The trap! You're a nasty lot. All right. The lad can't fight and he knows it, which puts him ahead of most of the people who went up there." },
        { kind = "say", text = "He's out on the path all night with a shovel. Branches on top, bit of moss, lovely job. Then he hides behind a tree with a lantern and shouts something about Hogger's mother." },
        { kind = "say", text = "Down comes Hogger like a runaway cart. You could hear what he thought of that pit all the way to the inn. People were covering their children's ears." },
        { kind = "anim", token = "LAUGH" },
        { kind = "say", text = "Trouble is, the boy had dug it exactly as deep as Hogger is tall. He leans over to have a look, and there's Hogger's face, looking straight back at him." },
        { kind = "say", text = "I've never seen anyone run from that hill to Goldshire, but I'm told you can do it without touching the ground." },
      },
      next = "dughan",
    },
    ran = {
      lines = {
        { kind = "say", text = "He ran! Thank you. That's what I think too, and it's what you'd have done, so don't look at me like that." },
        { kind = "say", text = "He'd got as far as \"Now see here,\" and Hogger stood up, and kept on standing up, and the lad remembered he'd left a pot on the fire at home." },
        { kind = "say", text = "Over the fence, across two fields, straight through some poor woman's cabbages with her goose after him. The goose got a lot closer than Hogger ever did." },
        { kind = "emote", text = "wheezes, and wipes their eyes." },
        { kind = "say", text = "Laugh all you like, he's still got his fingers. I know a man who went up there with a shield and a plan, and his wife has to butter his bread for him." },
      },
      next = "dughan",
    },
    dughan = {
      lines = {
        { kind = "say", text = "Whichever way it went, he ends up in Goldshire in front of Marshal Dughan, mud to the eyebrows, trying to salute and breathe at the same time." },
        { kind = "anim", token = "SALUTE" },
        { kind = "say", text = "Dughan's had a long day. He's had a long year. He lets the boy get through the whole thing, start to finish, and then he pins the poster back up." },
        { kind = "say", text = "Because he's been told Hogger's dead before, see. He gets told most weeks. My mate's killed him twice. He's up there now, if you want to go and look.", variants = {
          Dwarf = "Because he's been told Hogger's dead before, see. There's a dwarf in Goldshire who's killed him four times, and he'll take you through every one if you're buying. Hogger's up there now. Go and look.",
        } },
        { kind = "emote", text = "looks into the mug, and turns it upside down." },
        { kind = "say", text = "I had a better ending than that. I've lost it. Whose round is it?" },
        { kind = "anim", token = "BOW" },
      },
    },
  },
})
