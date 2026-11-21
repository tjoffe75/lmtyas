local _, ns = ...

-- Bundled lore retelling: Hakkar the Soulflayer (Stranglethorn Vale, Swamp of Sorrows). Original
-- wording; facts from the cited warcraft.wiki.gg pages. Draft for owner review (04-08).
ns.Story.Register({
  id = "b:hakkar",
  schema = 1,
  rev = 1,
  title = "The Blood God's Bargain",
  start = "main",
  meta = {
    author = "tjoffe75",
    lang = "en",
    summary = "A jungle empire, a blood loa and a bargain whose price only grew. A sunken temple, and the fear that it is not over.",
    zones = { "Stranglethorn Vale", "Swamp of Sorrows" },
    faction = "Neutral",
    tone = "eerie",
    tags = { "troll", "loa", "blood", "temple" },
    suits = { "Troll", "Horde", "Alliance" },
  },
  background = {
    { heading = "Names", text = "Hakkar the Soulflayer, a blood loa.\nThe Gurubashi, a jungle troll empire.\nThe Atal'ai, exiled priests of the old bargain.\nJammal'an the Prophet, who led them.\nYsera, a dragon aspect of the Dream." },
    { heading = "Places", text = "Zul'Gurub, the old stronghold in the jungle.\nStranglethorn Vale, the green land around it.\nThe Temple of Atal'Hakkar, in the Swamp of Sorrows." },
    { heading = "Facts", text = "The Gurubashi once bargained with Hakkar.\nHis hunger for sacrifice grew until they rose against him.\nThe Gurubashi and the Zandalari beat him back long ago.\nExiled Atal'ai priests built a temple to call him back.\nThe temple is now sunken in the swamp.\nGreen dragons, touched by the Nightmare, are said to haunt it.\nThe Corrupted Blood sickness is told here only as a folk legend." },
    { heading = "If asked...", text = "Is Hakkar a god? \"A loa, and trolls will argue about the difference.\"\nIs he gone? \"Beaten once. Beaten is not the same as dead.\"\nWas the sickness real? \"A sickness that walked out of the jungle, so the story goes.\"\nWho stopped the temple rite? \"The dragons, they say, and now they guard the ruins.\"" },
    { heading = "Sources", text = "Hakkar the Soulflayer - https://warcraft.wiki.gg/wiki/Hakkar_the_Soulflayer\nZul'Gurub - https://warcraft.wiki.gg/wiki/Zul'Gurub\nTemple of Atal'Hakkar - https://warcraft.wiki.gg/wiki/Temple_of_Atal'Hakkar\nAtal'ai - https://warcraft.wiki.gg/wiki/Atal'ai_tribe\nRetold in original words for lmtyas by tjoffe75." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Slow and low. Let the silences carry the dread, and keep the violence off stage." },
        { kind = "emote", text = "pokes the fire and watches the sparks rise." },
        { kind = "say", text = "Come closer, friends, and keep your voices down. This one is about a bargain, and bargains listen." },
        { kind = "say", text = "I had it from a jungle trader who swore he had it from a troll, and trolls do not give such tales away.", variants = {
          Troll = "My own grandmother told me this one, and she made the sign against the loa before she began, every time.",
          Tauren = "A Tauren hunter heard it from the trolls of the Echo Isles, and told it to me with his hand on his totem.",
        } },
        { kind = "say", text = "Long ago, they say, the jungle trolls of the Gurubashi built an empire of stone and green." },
        { kind = "say", text = "They were proud and strong, and they wanted more. So they looked to the loa, the spirits of old." },
        { kind = "anim", token = "POINT" },
        { kind = "say", text = "One of them answered, a blood loa called Hakkar, whom the tales name the Soulflayer." },
        { kind = "say", text = "He offered power, and he asked for offerings. A small price, at first, so the story goes." },
        { kind = "say", text = "But a hungry spirit is never full. Each season he asked a little more than the season before." },
        { kind = "emote", text = "lowers their voice." },
        { kind = "say", text = "In time the price was more than the people could bear, and some began to say it aloud." },
        { kind = "say", text = "And so the Gurubashi rose against him, and with help from the Zandalari they drove him back.", variants = {
          Horde = "The trolls in Orgrimmar say that rising took more courage than any war they have fought since.",
          Alliance = "A Stormwind scholar told me no army in the south ever acted so wisely as that rebellion did.",
        } },
        { kind = "say", text = "The old stronghold, Zul'Gurub, went quiet. Vines crept over it, and the empire never recovered." },
        { kind = "anim", token = "KNEEL" },
        { kind = "say", text = "But there were priests who had loved the bargain, and they were driven out. They are called the Atal'ai." },
        { kind = "say", text = "They carried the old faith away to the northern marsh, and there, in the swamp, they raised a temple." },
        { kind = "say", text = "Their prophet, Jammal'an, taught that the loa would reward them, and some say, with life without end." },
        { kind = "say", text = "They meant to call Hakkar back through that temple, and the tale says he was listening." },
        { kind = "emote", text = "glances at the dark beyond the firelight." },
        { kind = "say", text = "Then the dragons came. Ysera's green brood, they say, brought the temple down into the swamp." },
        { kind = "say", text = "It lies half drowned now. But the greens that guard it, I am told, carry a nightmare of their own." },
        { kind = "say", text = "The priests are said to walk there still, and they will not suffer visitors." },
        { kind = "say", text = "There is an old whisper, too, of a sickness that walked out of the jungle one day, and fell on whole towns." },
        { kind = "say", text = "I only tell it as a whisper. Nobody I trust can say where it came from, or when it ended." },
        { kind = "anim", token = "TALK" },
        { kind = "say", text = "So that is the bargain, friends. A little power, and a price that only ever rose." },
        { kind = "say", text = "Some say the loa is beaten. I say beaten is not the same as gone. Sleep lightly tonight." },
        { kind = "anim", token = "BOW" },
      },
    },
  },
})
