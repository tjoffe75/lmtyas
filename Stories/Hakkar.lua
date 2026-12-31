local _, ns = ...

-- Bundled lore retelling: Hakkar the Soulflayer (Stranglethorn Vale, Swamp of Sorrows). Original
-- wording; facts from the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:hakkar",
  schema = 1,
  rev = 2,
  title = "The Blood God's Bargain",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "A jungle empire, a blood loa and a bargain whose price only grew. A sunken temple, and the fear that it is not over.",
    zones = { "Stranglethorn Vale", "Swamp of Sorrows", "Sunken Temple" },
    faction = "Neutral",
    tone = "eerie",
    tags = { "troll", "loa", "blood", "temple" },
    suits = { "Troll", "Horde", "Alliance" },
  },
  background = {
    { heading = "Names", text = "Hakkar the Soulflayer, a blood loa.\nThe Gurubashi, a jungle troll empire.\nThe Atal'ai, exiled priests of the old bargain.\nJammal'an the Prophet, who led them.\nYsera, a dragon aspect of the Dream.\nThe moneylender who tells it, invented for the tale. So are the goats and the clerk." },
    { heading = "Places", text = "Zul'Gurub, the old stronghold in the jungle.\nStranglethorn Vale, the green land around it.\nThe Temple of Atal'Hakkar, in the Swamp of Sorrows." },
    { heading = "Facts", text = "The Gurubashi once bargained with Hakkar.\nHis hunger for sacrifice grew until they rose against him.\nThe Gurubashi and the Zandalari beat him back long ago.\nExiled Atal'ai priests built a temple to call him back.\nThe temple is now sunken in the swamp.\nGreen dragons, touched by the Nightmare, are said to haunt it.\nThe Corrupted Blood sickness is told here only as a folk legend." },
    { heading = "If asked...", text = "Is Hakkar a god? \"A loa. Ask a troll about the difference, and bring a chair.\"\nIs he gone? \"He's been thrown out. That's not the same thing.\"\nWas the sickness real? \"I knew people in one of those towns.\"\nWho stopped the temple rite? \"Green dragons. They don't do talks.\"" },
    { heading = "Sources", text = "Hakkar the Soulflayer - https://warcraft.wiki.gg/wiki/Hakkar_the_Soulflayer\nZul'Gurub - https://warcraft.wiki.gg/wiki/Zul'Gurub\nTemple of Atal'Hakkar - https://warcraft.wiki.gg/wiki/Temple_of_Atal'Hakkar\nAtal'ai - https://warcraft.wiki.gg/wiki/Atal'ai_tribe\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You lend money for a living. To you this is a story about a very bad contract, and you find it interesting." },
        { kind = "emote", text = "takes out a small notebook, licks a thumb, and finds the page." },
        { kind = "say", text = "I lend money. Don't get up, I'm not here about that. I want to talk about the worst loan I ever heard of.", variants = {
          Troll = "I lend money. Don't get up, I'm not here about that. I want to talk about the worst loan I ever heard of, and it was my own people who took it out.",
        } },
        { kind = "say", text = "The borrowers were the Gurubashi. Jungle trolls, stone cities all over Stranglethorn, a proper empire. You'd have said they were good for anything." },
        { kind = "say", text = "They wanted to be bigger. They went round the loa, that's the spirits, asking who'd back them, and one of them said yes straight away." },
        { kind = "say", text = "I'd have got my hat at that point. You want them to think about it for a day or two." },
        { kind = "say", text = "It was Hakkar. They call him the Soulflayer, and you'd think one of them might have asked how he came by that." },
        { kind = "say", text = "He gave them what they'd come for, and all he wanted back was a little blood. I expect it was goats, the first year." },
        { kind = "emote", text = "writes a small number in the notebook, and then a bigger one under it." },
        { kind = "say", text = "Nobody had asked him about the rate. He'd turn up every season and it was a bit more, and what can you say? You've paid in so much by then." },
        { kind = "say", text = "It wasn't goats any more." },
        { kind = "note", text = "Shut the notebook. Look at one person for the next line." },
        { kind = "say", text = "There'll have been some clerk, I always think, who sat down one night with the figures and saw there weren't enough people in the empire to cover it." },
        { kind = "say", text = "They tore it up. I take my hat off to them, I've never once known a client do that. They turned on him, and the Zandalari came over to help, and between them they threw him out of the world.", variants = {
          Horde = "They tore it up. I take my hat off to them. Ask the trolls in Orgrimmar about that, they'll buy you a drink. They turned on him, and the Zandalari came over to help, and between them they threw him out of the world.",
        } },
        { kind = "say", text = "It finished them, mind. Go and look at Zul'Gurub, that was the capital. There are trees coming up through the floors." },
        { kind = "say", text = "You'd call that a closed file. It isn't, because he'd had people on the inside." },
        { kind = "say", text = "The Atal'ai, they're called. They'd been his priests, and they thought he'd been very fair. They were run out of the jungle, and they went up to the swamp and built him a temple, so he'd have a door to come back in by." },
        { kind = "say", text = "A prophet had charge of it, Jammal'an. He told them they'd live for ever. I always ask to have that sort of thing in writing." },
        { kind = "say", text = "They were a good way along when the green dragons came. Ysera's lot. They don't do talks. They put the whole temple under the water with the priests still in it." },
        { kind = "emote", text = "starts to put the notebook away, and changes their mind." },
        { kind = "say", text = "I went up there. Professional interest. The roof sticks out." },
        { kind = "say", text = "They're still inside, and I suppose they did get to live for ever, if you're not fussy about it. The dragons stayed on to keep an eye on them. I hear the dragons don't sleep well." },
        { kind = "say", text = "And there was that sickness, a while back, that came walking out of the jungle and into the towns. I can't prove a connection. I've made a note of it." },
        { kind = "emote", text = "turns the notebook round, so that everyone can see the page." },
        { kind = "say", text = "There. Nothing paid since, nothing written off. That's my own handwriting at the bottom, where it says open." },
      },
    },
  },
})
