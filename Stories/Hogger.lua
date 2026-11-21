local _, ns = ...

-- Bundled lore retelling: Hogger of the Riverpaw (Elwynn Forest). Original wording; facts from
-- the cited warcraft.wiki.gg pages. Draft for owner review (04-06).
ns.Story.Register({
  id = "b:hogger",
  schema = 1,
  rev = 1,
  title = "Hogger of the Riverpaw",
  start = "main",
  meta = {
    author = "tjoffe75",
    lang = "en",
    summary = "A gnoll chieftain, a bounty at Goldshire and three ways a farm lad might face him. A tavern tale with a grin.",
    zones = { "Elwynn Forest" },
    faction = "Alliance",
    tone = "humorous",
    tags = { "gnoll", "bounty", "goldshire", "humor" },
    suits = { "Human", "Alliance" },
  },
  background = {
    { heading = "Names", text = "Hogger, the gnoll who led the Riverpaw pack.\nMarshal Dughan, who keeps order at Goldshire.\nThe farm lad, an invented figure of the tale.\nThe Defias Brotherhood, said to have armed the gnolls." },
    { heading = "Places", text = "Hogger Hill, in the southwest of Elwynn Forest.\nGoldshire, the village at the heart of the forest.\nThe Lion's Pride Inn, where travellers swap stories.\nStormwind, whose marshals set the bounty." },
    { heading = "Facts", text = "Hogger led the Riverpaw gnoll pack on Hogger Hill.\nThe pack raided farms and villages in Elwynn Forest.\nThe Defias Brotherhood is said to have supplied the gnolls with arms and guidance.\nStormwind marshals offered a reward for him; his claw was the proof.\nThe claw was handed to Marshal Dughan, who keeps Goldshire.\nYoung travellers met him early, and many misjudged him." },
    { heading = "If asked...", text = "Is Hogger real? \"As real as the bounty on him.\"\nDid he really win every time? \"They say he was never beaten the same way twice.\"\nWho paid the bounty? \"The marshals of Stormwind, through Marshal Dughan.\"\nAnd the farm lad? \"A figure of the tale. Every village has one.\"" },
    { heading = "Sources", text = "Hogger - https://warcraft.wiki.gg/wiki/Hogger\nMarshal Dughan - https://warcraft.wiki.gg/wiki/Marshal_Dughan\nGnoll - https://warcraft.wiki.gg/wiki/Gnoll\nDefias Brotherhood - https://warcraft.wiki.gg/wiki/Defias_Brotherhood\nRetold in original words for lmtyas by tjoffe75." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Keep it light. This one is for laughs, so let the pauses land." },
        { kind = "emote", text = "raises an imaginary mug and grins around the fire." },
        { kind = "say", text = "Settle in, friends. This one is for lighter hearts, and it comes from a tavern, not a graveyard." },
        { kind = "say", text = "I first heard it at the Lion's Pride Inn in Goldshire, from a man with a very bruised hat.", variants = {
          Human = "My cousin in Goldshire swore this tale by his mother's stew pot, and he is a careful man.",
          Gnome = "A gnome engineer told me this, and she insisted it could be solved with a better trap.",
          Alliance = "A Stormwind guardsman told me this tale, and he made me promise not to laugh. I laughed.",
        } },
        { kind = "say", text = "In the southwest of Elwynn Forest there is a hill, and folk have learned not to climb it." },
        { kind = "say", text = "On top of it sat Hogger, who ruled the Riverpaw gnolls, and he did not like visitors." },
        { kind = "anim", token = "POINT" },
        { kind = "say", text = "His pack raided farms and little villages, and the whisper was that the Defias had armed them." },
        { kind = "say", text = "The marshals of Stormwind lost their patience, and they put a fat bounty on his head." },
        { kind = "say", text = "Proof was a claw, to be brought to Marshal Dughan, the lawman of Goldshire. Hunters came, and some came home.", variants = {
          Horde = "The orcs I know laugh at this part, and say a Horde warrior would have brought the whole hill.",
        } },
        { kind = "emote", text = "leans in as if sharing a secret." },
        { kind = "say", text = "Now, there was a farm lad, no more than a pitchfork and a good heart, who went to see for himself." },
        { kind = "say", text = "And here the tellers disagree, as tellers always do, on just how he met the beast." },
      },
      choice = {
        prompt = "How did the farm lad face Hogger?",
        options = {
          { label = "Bravely, sword first", target = "brave" },
          { label = "Cleverly, with a trap", target = "clever" },
          { label = "He ran, and lived to tell it", target = "ran" },
        },
      },
    },
    brave = {
      lines = {
        { kind = "say", text = "Some swear the lad took a rusty sword from his father's barn and marched straight up the hill." },
        { kind = "say", text = "He shouted a challenge, and the gnolls, they say, stopped to listen out of pure surprise." },
        { kind = "say", text = "Hogger answered in the only way he knew, and the lad flew down the hill a good deal faster." },
        { kind = "emote", text = "mimes a very short and very bad flight." },
        { kind = "say", text = "He came back three times, each time with a new plan and the same sword." },
        { kind = "say", text = "On the third try he held his ground long enough to take one claw, or so he says." },
      },
      next = "dughan",
    },
    clever = {
      lines = {
        { kind = "say", text = "Others say the lad was no fighter, but he was nobody's fool." },
        { kind = "say", text = "He dug a pit on the path, covered it with branches, and hid behind a tree with a lantern." },
        { kind = "say", text = "Hogger came down the hill in a hurry, and the whole forest heard what he thought about the pit." },
        { kind = "anim", token = "LAUGH" },
        { kind = "say", text = "He climbed out grumbling, and the lad, they say, was already running to Goldshire." },
        { kind = "say", text = "It was not a clean win, but the lad swore it was a clever one." },
      },
      next = "dughan",
    },
    ran = {
      lines = {
        { kind = "say", text = "And a few swear the lad took one look at the chieftain and chose his boots over his courage." },
        { kind = "say", text = "He ran across the fields and through a cabbage patch, and a goose chased him all the way." },
        { kind = "say", text = "Hogger, they say, stood on the hill and watched him go with something close to respect." },
        { kind = "emote", text = "chuckles and shakes their head." },
        { kind = "say", text = "The lad lived, and I will tell you, a living coward tells a better tale than a dead hero." },
        { kind = "say", text = "He did not bring a claw, but he brought back every one of his fingers." },
      },
      next = "dughan",
    },
    dughan = {
      lines = {
        { kind = "say", text = "However the lad did it, he ended up in front of Marshal Dughan at Goldshire, out of breath and out of ideas." },
        { kind = "say", text = "The marshal heard the whole thing in silence, and then he sighed the sigh of a tired man." },
        { kind = "say", text = "He said the bounty still stood, and that the gnolls were still raiding, and that heroes were thin on the ground." },
        { kind = "anim", token = "SALUTE" },
        { kind = "say", text = "The lad saluted, because he did not know what else to do, and the marshal almost smiled." },
        { kind = "say", text = "They say Hogger has never been beaten the same way twice, and he has been beaten, mind you.", variants = {
          Dwarf = "A dwarf in Goldshire told me Hogger has never been beaten the same way twice, and then bought a round.",
        } },
        { kind = "emote", text = "tips an invisible hat toward the fire." },
        { kind = "say", text = "So if you pass Hogger Hill, friends, go carefully, and bring a better plan than a pitchfork." },
        { kind = "anim", token = "BOW" },
      },
    },
  },
})
