local _, ns = ...

-- Bundled lore retelling: Pyrewood Village (Silverpine Forest). Original wording; facts from the
-- cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:pyrewood",
  schema = 1,
  rev = 3,
  title = "Bar the Door in Pyrewood",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "By day the people of Pyrewood sell you a good coat and wish you well. They would like you gone before dark.",
    zones = { "Silverpine Forest" },
    faction = "Neutral",
    tone = "eerie",
    tags = { "pyrewood", "worgen", "curse", "arugal", "short" },
    suits = { "Human", "Scourge", "Alliance" },
  },
  background = {
    { heading = "Names", text = "Pyrewood, a village of Gilneans outside their own wall.\nArugal, the archmage in Shadowfang Keep.\nThe Moonrage, what the villagers become at night.\nThe pedlar who tells it, invented for the tale. So are the times and the wheel that came off." },
    { heading = "Places", text = "Pyrewood Village, in the south of Silverpine Forest.\nShadowfang Keep, on the bluff above it.\nThe Greymane Wall, which closed Gilneas off." },
    { heading = "Facts", text = "Pyrewood belonged to Gilneas before the wall was built, and was left outside it.\nArugal called up the worgen against the Scourge. They turned on the living too.\nHe was driven mad by guilt and took the worgen as his children.\nHe cursed Pyrewood. The people are worgen at night and human again at dawn.\nBy day they still sell cloth, leather and mail to Alliance travellers." },
    { heading = "If asked...", text = "Do they remember the nights? \"I've never asked. They sweep up very thoroughly.\"\nWhy not leave? \"You heard him. Where would he get to?\"\nIs it true about the shop? \"Every word. Best mail in Silverpine. Be there for ten.\"" },
    { heading = "Sources", text = "Pyrewood Village - https://warcraft.wiki.gg/wiki/Pyrewood_Village\nArugal - https://warcraft.wiki.gg/wiki/Arugal\nShadowfang Keep - https://warcraft.wiki.gg/wiki/Shadowfang_Keep\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You are a pedlar giving trade advice to a newer pedlar. Brisk and helpful. Do not play it for horror." },
        { kind = "emote", text = "ties up a pack, lifts it to test the weight, and moves something heavy to the bottom." },
        { kind = "say", text = "You're going through Silverpine with stock, are you? Then you'll want Pyrewood. It's a good stop. I'll give you the times." },
        { kind = "say", text = "Smith's on the left as you come in. He does a mail shirt that'll outlast you, and he won't haggle, because he's in a hurry. Cloth's across the way. Get there for ten.", variants = {
          Scourge = "The smith's on the left as you come in. He won't serve me, for obvious reasons, but I've seen the shirts, and I've seen them hold. Living customers want to be there for ten.",
        } },
        { kind = "say", text = "Lovely people. Gilneans. Their king put up his wall and they were on this side of it, and when the dead came they went and knocked, and he left it shut." },
        { kind = "say", text = "They got through that on their own. I wouldn't bring it up. They'll give you soup, and they'll keep looking past you at the window while you eat it." },
        { kind = "say", text = "You want to be packed by three." },
        { kind = "note", text = "Say the times plainly, like opening hours." },
        { kind = "say", text = "There's a keep up on the hill, you'll see it, you can't not. Arugal's in there. He's the wizard who called up those wolves that walk about on their hind legs, for the war." },
        { kind = "say", text = "They were meant for the dead. They didn't stop there, and he took it hard. He went a bit soft in the head, and he got to thinking of them as his family." },
        { kind = "say", text = "Well, you know how it is with some people and a family. He looked down the hill one day and saw all those chimneys." },
        { kind = "emote", text = "pulls a strap tight." },
        { kind = "say", text = "At four the smith puts his hammer away. He'll pay you, he'll say thank you, he'll walk you to the end of the street. Let him. He's being kind." },
        { kind = "say", text = "If you've dawdled, you'll hear the shutters go. They start at the top end and come down the street towards you. That's them locking themselves in." },
        { kind = "say", text = "You'll hear it after that as well. I had a wheel come off once, just past the bridge. I sat under the cart till morning with my hands over my ears." },
        { kind = "say", text = "In the morning they open up again. They'll have swept. There was a big scratch down the inside of the smith's door, so I looked at the shirts." },
        { kind = "say", text = "I did ask him why he didn't leave. He looked up at the sun, to see how much of it he'd got. \"Where would I get to?\" he said.", variants = {
          Human = "I did ask him why he didn't leave. He's one of ours, after all. He looked up at the sun, to see how much of it he'd got. \"Where would I get to?\" he said.",
        } },
        { kind = "emote", text = "shoulders the pack." },
        { kind = "say", text = "Pay what he's asking. And don't stop to try it on, they come up big, but you'll grow into it." },
      },
    },
  },
})
