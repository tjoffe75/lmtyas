local _, ns = ...

-- Bundled lore retelling: Alexi and Weldon Barov (Western Plaguelands). Original wording; facts
-- from the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:barov",
  schema = 1,
  rev = 3,
  title = "Two Letters from the Barov Brothers",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "Two brothers want the same inheritance, and one of them is dead. Your listeners pick a side.",
    zones = { "Western Plaguelands", "Tirisfal Glades", "Scholomance" },
    faction = "Neutral",
    tone = "humorous",
    tags = { "barov", "scholomance", "brothers", "choice", "gold" },
    suits = { "Scourge", "Human", "Alliance", "Horde" },
  },
  background = {
    { heading = "Names", text = "Alexi Barov, a Forsaken gentleman at the Bulwark.\nWeldon Barov, a living gentleman at Chillwind Camp.\nKel'Thuzad, a dead wizard with a school to open.\nThe postman who tells it, invented for the tale. So are the letters and the meeting on the road." },
    { heading = "Places", text = "Caer Darrow, the island where the family lived.\nScholomance, the school under the house." },
    { heading = "Facts", text = "The parents gave their house to Kel'Thuzad, and hoped to live for ever.\nWeldon got out alive. Alexi did not, but he broke free later.\nThere are four deeds: to Brill, Southshore, Tarren Mill and Caer Darrow.\nEach brother pays travellers to fetch the deeds and kill the other.\nThey met once afterwards, and Weldon let Alexi go." },
    { heading = "If asked...", text = "Who should have the money? \"I'd ask the people who lived in those towns. I used to have letters for them.\"\nWhat do they pay with? \"There's a bell. You ring it and servants turn up. I didn't ask from where.\"\nDid they ever make it up? \"I'm still on the round, aren't I?\"" },
    { heading = "Sources", text = "Alexi Barov - https://warcraft.wiki.gg/wiki/Alexi_Barov\nWeldon Barov - https://warcraft.wiki.gg/wiki/Weldon_Barov\nHouse of Barov - https://warcraft.wiki.gg/wiki/House_of_Barov\nCaer Darrow - https://warcraft.wiki.gg/wiki/Caer_Darrow\nScholomance - https://warcraft.wiki.gg/wiki/Scholomance\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You are the postman. You know what is in the letters, and you would rather not say how. Weary, tactful, and fair to both of them." },
        { kind = "emote", text = "takes two letters out of a bag, sniffs at one of them, and holds them well apart." },
        { kind = "say", text = "I've had this round four years. It's two stops, and they're a morning's walk from each other, and they're brothers, and one of them's dead." },
        { kind = "say", text = "I ought to explain. They're Barovs. It's an old family. They'd four towns and an island, and a boy whose job it was to polish the other boy's spoons. They'd two sons, and those two fought over who got the bath first." },
        { kind = "say", text = "Mother and Father didn't like getting old. A wizard came to see them. He said they needn't, and could he have the use of the cellar?" },
        { kind = "anim", token = "PONDER" },
        { kind = "say", text = "It's a school. It's called Scholomance. I don't deliver there. They got what they'd asked for, the parents, they haven't died, and I've seen them, and I'd call that a complaint you couldn't write in about." },
        { kind = "say", text = "Weldon got out of a window. Alexi was behind him. He'd always been the slow one at windows. That's why there's one of them breathing, and the other one's only up and about.", variants = {
          Scourge = "Weldon got out of a window. Alexi was behind him. He'd always been the slow one at windows. That's why there's one of them breathing, and there's one who's come over to us. He's no trouble. He tips.",
        } },
        { kind = "emote", text = "holds up one letter in each hand." },
        { kind = "say", text = "It's about some deeds. There are four of them, they're down in the school somewhere, and whoever's got them is lord of the four towns. One of those towns is mostly fish people. It doesn't put them off." },
        { kind = "say", text = "They both hire swordsmen. \"Fetch me the papers, and kill my brother.\" It's the same advert. I deliver the replies." },
        { kind = "say", text = "You're not supposed to read other people's post. The flaps come up in the wet, is all. Would you like to hear one?" },
      },
      choice = {
        prompt = "Whose letter?",
        options = {
          { label = "Alexi's, the dead one", target = "alexi" },
          { label = "Weldon's, the living one", target = "weldon" },
          { label = "Neither, that's private", target = "neither" },
        },
      },
    },
    alexi = {
      lines = {
        { kind = "say", text = "Alexi's. He's got a table in a field, up at the Bulwark. It's very neat. He'll offer you a chair, and he'll say he's sorry about the smell before you've had time to notice." },
        { kind = "say", text = "\"I am the elder,\" it says. \"The law is quite clear. It does not mention a pulse. I have looked it up. I have had the time to look it up.\"" },
        { kind = "say", text = "There's a bit at the bottom, in smaller writing. \"My brother used to do my sums for me. I find I have made a mistake somewhere, and there is nobody to ask.\"" },
      },
      next = "letter",
    },
    weldon = {
      lines = {
        { kind = "say", text = "Weldon's. He's got a tent at Chillwind Camp, with a carpet. He'll shake you by both hands. He's been waiting all week for somebody to shout at." },
        { kind = "say", text = "\"HE IS DEAD,\" it says, that's underlined. \"I am SORRY that he is dead. One does not INHERIT from one's own GRAVE.\" He's gone through the paper there." },
        { kind = "say", text = "There's a bit at the bottom, in smaller writing. \"He was the one for forms. I never had the patience. I have filled this one in four times.\"" },
      },
      next = "letter",
    },
    neither = {
      lines = {
        { kind = "say", text = "Good for you. That's more than I managed. I'll put them away." },
        { kind = "say", text = "I'll tell you what happens at the door, then, because that's not post. One's polite and one isn't. They've got the same nose. They each take the bundle off me and go through it quickly, right to the bottom." },
        { kind = "say", text = "There's nothing there from the other one. There never is. They both say, \"Is this everything?\"" },
      },
      next = "letter",
    },
    letter = {
      lines = {
        { kind = "note", text = "Drop your voice. This is the part that they would deny." },
        { kind = "say", text = "I'm always on my way out when it comes. It's always by the way, and they're always looking at something else. \"I suppose you've seen him,\" they'll say. \"My brother. How's he looking?\"" },
        { kind = "say", text = "I say he looks tired. I say, \"He was asking after you.\"" },
        { kind = "emote", text = "puts one of the letters in the wrong side of the bag, notices, and moves it." },
        { kind = "say", text = "I've got one more thing, and you didn't have it from me. They met. It was on the road, at night, some years after. Weldon had a sword with him, and Alexi hadn't." },
        { kind = "say", text = "He let him walk past. He's never told anyone. He told me that he'd had a bad arm that week." },
        { kind = "say", text = "Now there's a new swordsman up the road every few days. He goes to the one, and he gets asked about the other. They're the best informed pair of brothers I know.", variants = {
          Alliance = "Now there's a new lad up the road from Stormwind every few days. He goes to the one, and he gets asked about the other. They're the best informed pair of brothers I know.",
        } },
        { kind = "say", text = "I did think, one time, I could write one myself. It'd only have to say \"come home\". I know both the hands. I bought the paper." },
        { kind = "emote", text = "does up the straps on the bag, one after the other." },
        { kind = "say", text = "They'd stop the post, though, wouldn't they, if they made it up. I'd miss them. It's a nice walk." },
      },
    },
  },
})
