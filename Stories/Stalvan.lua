local _, ns = ...

-- Bundled lore retelling: Stalvan Mistmantle (Duskwood). Original wording; facts from the
-- cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:stalvan",
  schema = 1,
  rev = 3,
  title = "The Ring of Manor Mistmantle",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "You are the night patrol in Darkshire. There is a house on the hill, and somebody up there is chopping wood. When the hand goes up, be quiet.",
    zones = { "Duskwood" },
    faction = "Alliance",
    tone = "eerie",
    tags = { "ghost", "mystery", "grudge", "undead" },
    suits = { "Human", "Alliance" },
  },
  background = {
    { heading = "Names", text = "Stalvan Mistmantle, a former tutor, now undead.\nMadame Eva, the fortune-teller of Darkshire.\nAlyssa, her granddaughter.\nTilloa, a pupil he fell in love with. A flower at the manor has her name.\nInvented for the tale: the patrol and its leader, the words from the diary, the watered flower, the writing on the wall and the sound of the axe at night." },
    { heading = "Places", text = "Darkshire, the gloomy town of Duskwood.\nManor Mistmantle, the house north of Darkshire." },
    { heading = "Facts", text = "Stalvan came from Silverpine Forest and later lived in Stormwind.\nHe taught at Moonbrook and tutored a family.\nA killing with an axe ended that life; the lore itself is unclear on the details.\nHe withdrew to the manor, was consumed by grief and anger, and became undead by unknown means.\nMadame Eva read a threat to Alyssa in the cards and sent travellers after him.\nPapers about him were left in Moonbrook, Goldshire, Stormwind and Eastvale.\nIn the quests his ring ends up with Madame Eva." },
    { heading = "If asked...", text = "Is Stalvan real? \"I've stood in his kitchen.\"\nWho waters the flower? \"Not me. I've asked the others.\"\nWho is Madame Eva? \"She reads cards. I've stopped laughing about it.\"\nIs he gone now? \"They brought back the ring. Nobody brought back the axe.\"" },
    { heading = "Sources", text = "Stalvan Mistmantle - https://warcraft.wiki.gg/wiki/Stalvan_Mistmantle\nMadame Eva - https://warcraft.wiki.gg/wiki/Madame_Eva\nManor Mistmantle - https://warcraft.wiki.gg/wiki/Manor_Mistmantle\nThe Legend of Stalvan - https://warcraft.wiki.gg/wiki/The_Legend_of_Stalvan\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You are taking a patrol through the dark, and the listeners are in it. When your hand goes up, everybody goes silent. Keep it up a little longer every time." },
        { kind = "emote", text = "counts the listeners with one finger, and does not like the answer." },
        { kind = "say", text = "Is this all they sent me? Fine. You're the night patrol. This is Darkshire, it's gone midnight, and there's one rule. When my hand goes up, you shut up. Let's try it.", variants = {
          Horde = "Is this all they sent me? Fine. You're humans tonight, don't moan, so am I. You're the night patrol. This is Darkshire, it's gone midnight, and there's one rule. When my hand goes up, you shut up. Let's try it.",
          Scourge = "Is this all they sent me? Fine. You're the living tonight, those of you who can manage it. This is Darkshire, it's gone midnight, and there's one rule. When my hand goes up, you shut up. Let's try it.",
        } },
        { kind = "emote", text = "raises one hand." },
        { kind = "note", text = "Wait until it is really quiet. Then take the hand down." },
        { kind = "say", text = "Not bad. One of you breathes like a cow. Off we go." },
        { kind = "say", text = "See that light in the trees? That isn't a lamp. Don't wave at it." },
        { kind = "say", text = "There's a house up on this hill, and a man called Stalvan Mistmantle. He was a schoolteacher. Quiet, polite, beautiful handwriting. A family took him in to teach their children, and he fell in love with the daughter. Tilloa." },
        { kind = "say", text = "She was nice to him. She was nice to everybody." },
        { kind = "emote", text = "raises one hand." },
        { kind = "note", text = "Listen hard. Look at the dark behind the listeners. Then shake your head." },
        { kind = "say", text = "Fox. Keep up." },
        { kind = "say", text = "Then she told them all she was getting married, and it wasn't to him. He kept a diary. I've seen the page. It says, \"I wished her joy.\" And under that, just as neat, it says, \"I have been down to the shed for the axe.\"" },
        { kind = "say", text = "Nobody in that house came down to breakfast." },
        { kind = "emote", text = "raises one hand. Then, slowly, knocks on a log. Once. Twice. Three times." },
        { kind = "say", text = "You heard that? That's somebody chopping wood. At one in the morning." },
        { kind = "say", text = "He's dead, by the way. I should have said. He's been dead for years, and it hasn't slowed him down." },
        { kind = "say", text = "And he's picked somebody new. Old Madame Eva saw it in the cards, his name, right on top of her granddaughter's. So we're going up there to see if he's at home. There's the house." },
      },
      choice = {
        prompt = "There are two ways in. Which one do we take?",
        options = {
          { label = "Through the garden", target = "garden" },
          { label = "In by the kitchen", target = "kitchen" },
        },
      },
    },
    garden = {
      lines = {
        { kind = "say", text = "The garden, then. Stay behind me. It's all slime, and dead roses, and that's a hand. Step over the hand." },
        { kind = "say", text = "There's a flower. Look, just the one, in all this muck. It's as fresh as a daisy. Tear of Tilloa, they call it." },
        { kind = "say", text = "Somebody's been watering it." },
      },
      next = "manor",
    },
    kitchen = {
      lines = {
        { kind = "say", text = "The kitchen, then. The door's open. I'd have liked it better locked. The table's laid for a whole family, and there's dust on the soup." },
        { kind = "say", text = "There's writing on the wall. It goes all the way round the room, ever so neat. \"Tilloa. Tilloa. Tilloa.\" That must have taken him years." },
        { kind = "say", text = "The last one says \"Alyssa\". That's Eva's girl. It's still wet." },
      },
      next = "manor",
    },
    manor = {
      lines = {
        { kind = "emote", text = "raises one hand, and does not breathe." },
        { kind = "note", text = "The longest one. Count to ten. Then whisper." },
        { kind = "say", text = "The chopping's stopped." },
        { kind = "say", text = "Nobody turn round." },
        { kind = "emote", text = "turns round, very slowly, and looks up, and up." },
        { kind = "note", text = "Shout the next line as suddenly as you can." },
        { kind = "say", text = "RUN!" },
        { kind = "emote", text = "drops down by the fire, gasping, and starts to count the listeners." },
        { kind = "say", text = "All here? Is that everyone? Whose boot is this?" },
        { kind = "say", text = "Some travellers went up and finished him, a week later. They had swords, and a lot more sense than us. They brought Eva the ring off his finger. \"Is he dead?\" she said. \"Yes,\" they said. She said, \"He was dead before.\"" },
        { kind = "say", text = "So we still do the round, every night. It's very quiet up there now. It's lovely. You can hear the owls, you can hear the" },
        { kind = "emote", text = "raises one hand." },
        { kind = "note", text = "Keep it up. Do not take it down again. That is the end." },
      },
    },
  },
})
