local _, ns = ...

-- Bundled lore retelling: Alexi and Weldon Barov (Western Plaguelands). Original wording; facts
-- from the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:barov",
  schema = 1,
  rev = 1,
  title = "Two Letters from the Barov Brothers",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "Two brothers want the same inheritance. One of them is dead, which has not made it simpler. Your listeners pick a side.",
    zones = { "Western Plaguelands", "Tirisfal Glades" },
    faction = "Neutral",
    tone = "humorous",
    tags = { "barov", "scholomance", "brothers", "choice", "gold" },
    suits = { "Scourge", "Human", "Alliance", "Horde" },
  },
  background = {
    { heading = "Names", text = "Alexi Barov, a Forsaken gentleman at the Bulwark.\nWeldon Barov, a living gentleman at Chillwind Camp.\nKel'Thuzad, a dead wizard with a school to open.\nThe hired hand, an invented figure of the tale." },
    { heading = "Places", text = "Caer Darrow, the island where the family lived.\nScholomance, the school under the house." },
    { heading = "Facts", text = "The parents gave their house to Kel'Thuzad, and hoped to live for ever.\nWeldon got out alive. Alexi did not, but he broke free later.\nThere are four deeds: to Brill, Southshore, Tarren Mill and Caer Darrow.\nEach brother pays travellers to fetch the deeds and kill the other.\nThey met once afterwards, and Weldon let Alexi go." },
    { heading = "If asked...", text = "Who should have the money? \"The people who used to live there, I should think.\"\nWhat do they pay with? \"A bell. You ring it, and servants come. I would not ask from where.\"\nDid they ever make it up? \"They are still writing letters. It is a kind of closeness.\"" },
    { heading = "Sources", text = "Alexi Barov - https://warcraft.wiki.gg/wiki/Alexi_Barov\nWeldon Barov - https://warcraft.wiki.gg/wiki/Weldon_Barov\nHouse of Barov - https://warcraft.wiki.gg/wiki/House_of_Barov\nCaer Darrow - https://warcraft.wiki.gg/wiki/Caer_Darrow\nScholomance - https://warcraft.wiki.gg/wiki/Scholomance\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Give each brother a voice: Alexi is dry and tired, Weldon is loud and hurt. They must be equally in the right." },
        { kind = "emote", text = "takes two invisible letters out of their coat, and weighs one against the other." },
        { kind = "say", text = "I once knew a sword for hire who was offered the same job twice in one week. It was good money. Kill a man named Barov, and bring some papers." },
        { kind = "say", text = "And only when he laid the two letters side by side did he see the difficulty. They were both signed Barov." },
        { kind = "anim", token = "PONDER" },
        { kind = "say", text = "It was a very old family, you see. They owned four towns and an island. They had silver spoons for their silver spoons. They had two boys, who fought over the bath." },
        { kind = "say", text = "And then the parents grew old, and they did not care for it. So when a wizard came by who promised that they would never die, they gave him the cellar." },
        { kind = "say", text = "He put a school in it. You can guess what sort. And he kept his promise. They have not died. They have not been able to stop getting up since." },
        { kind = "say", text = "Weldon went out by a window. Alexi was always slower at the window. So one of them is alive, and the other is only awake.", variants = {
          Scourge = "Weldon went out by a window. Alexi was always slower at the window. So one of them is breathing, and the other is one of us, and better company.",
        } },
        { kind = "emote", text = "holds up one letter in each hand." },
        { kind = "say", text = "Somewhere in that school are four papers. Whoever holds them all is lord of four towns. There are murlocs in the first one, and the last is on fire. But a deed is a deed." },
        { kind = "say", text = "So the poor man sat there with a letter in each hand. He was honest, in his way. He would only betray one of them. And now you may help him." },
      },
      choice = {
        prompt = "Which brother does he work for?",
        options = {
          { label = "Alexi, the dead one", target = "alexi" },
          { label = "Weldon, the living one", target = "weldon" },
          { label = "Neither of them", target = "neither" },
        },
      },
    },
    alexi = {
      lines = {
        { kind = "say", text = "Alexi! He keeps an office at the Bulwark. It is a table in a field. He offered my friend a chair, and apologised for the smell." },
        { kind = "say", text = "I am the elder, he said. It is a matter of law. The law does not say that one must have a pulse. I have looked it up. I have had time to look it up." },
        { kind = "say", text = "Is there no one else you could ask, said my friend. And Alexi thought about it. There was my brother, he said. He used to do my sums for me." },
      },
      next = "letter",
    },
    weldon = {
      lines = {
        { kind = "say", text = "Weldon! He has a tent at Chillwind Camp, with a carpet in it. He shook my friend by both hands. He had been waiting for somebody to shout at." },
        { kind = "say", text = "He is dead! he cried. I am very sorry about it! But one does not inherit from one's own grave! And he sits there and calls himself the elder!" },
        { kind = "say", text = "Is there no one else you could ask, said my friend. And Weldon sat down on his carpet. My brother was the one for papers, he said. I never had the patience." },
      },
      next = "letter",
    },
    neither = {
      lines = {
        { kind = "say", text = "Neither! Now that is what I should have said. But he was a curious man. So he went to see them both, and he told each of them that he was still thinking." },
        { kind = "say", text = "The dead one sat at a table in a field, and was polite. The living one stood on a carpet in a tent, and was not. They both had the same nose." },
        { kind = "say", text = "And they both asked him the same thing. When he was already at the door. It was only by the way. They both looked at something else as they said it." },
      },
      next = "letter",
    },
    letter = {
      lines = {
        { kind = "note", text = "The voices drop here. This is the part that they would deny." },
        { kind = "say", text = "You have seen him, I suppose, he said. My brother. How does he look?" },
        { kind = "say", text = "And my friend said, for he was honest: he looks tired. And he asked me the same about you." },
        { kind = "emote", text = "folds an invisible letter very small, and does not know where to put it." },
        { kind = "say", text = "Did you know that they met once, after it all? On the road, in the dark. The living one had a sword, and the dead one had none. And nobody ever heard of it." },
        { kind = "say", text = "He let him go. He has not told that to a soul. He says that his arm was sore." },
        { kind = "say", text = "Well, the money is still there. The letters still go out. Every week a new sword for hire comes up the road, and each brother hears that the other is well.", variants = {
          Alliance = "Well, the money is still there. The letters still go out. Every week some lad comes up from Stormwind, and each brother hears that the other is well.",
        } },
        { kind = "say", text = "They could stop, of course. One of them could simply write: come home. But then who would they be? They would be two men in a field, with no towns." },
        { kind = "emote", text = "tosses both letters into the fire, and brushes off their hands." },
        { kind = "say", text = "My friend took the job in the end, from both of them. He took both advances as well, and he moved to Booty Bay. He says that it is what families are for." },
      },
    },
  },
})
