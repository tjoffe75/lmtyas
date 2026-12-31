local _, ns = ...

-- Bundled lore retelling: the last mechagnome of Uldaman (Badlands). Original wording; facts from
-- the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:last_gnome",
  schema = 1,
  rev = 2,
  title = "The Last Lamp in Uldaman",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "Somebody promised to wake the sleepers in the stone. It took thousands of years, and in the end one small servant was left.",
    zones = { "Badlands", "Uldaman" },
    faction = "Neutral",
    tone = "mythic",
    tags = { "uldaman", "titans", "gnome", "dwarf", "origin" },
    suits = { "Gnome", "Dwarf", "Alliance" },
  },
  background = {
    { heading = "Names", text = "The earthen, people of living stone, forebears of the dwarves.\nThe mechagnomes, small servants of metal, forebears of the gnomes.\nArchaedas, the keeper who sealed the vault.\nIronaya, the giantess who built it.\nThe curse of flesh, which turned stone and metal into flesh and blood.\nThe night worker who tells it and what the small servant says, invented for the tale." },
    { heading = "Places", text = "Uldaman, a titan vault in the Badlands.\nThe Badlands, dry hills south of Loch Modan." },
    { heading = "Facts", text = "Some earthen fell ill with the curse of flesh and asked to sleep until there was a cure.\nArchaedas promised that they would be woken one day. Then he slept as well.\nThe mechagnomes knew that they were cursed too, and offered to stay awake.\nAfter the world broke, most of them turned to flesh, forgot their task and wandered off.\nThe last one tended the vault alone. She woke the earthen with her dying breath.\nThey had become dwarves." },
    { heading = "If asked...", text = "What was she called? \"It isn't in the book. She'd have been the one to write it in.\"\nWas there ever a cure? \"No. They got up without one.\"\nDo the dwarves know this? \"They're digging down there now. They've found a lamp.\"" },
    { heading = "Sources", text = "Uldaman - https://warcraft.wiki.gg/wiki/Uldaman\nEarthen - https://warcraft.wiki.gg/wiki/Earthen\nMechagnome - https://warcraft.wiki.gg/wiki/Mechagnome\nIronaya - https://warcraft.wiki.gg/wiki/Ironaya\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You have worked nights. Soft voice, no hurry. If there is a lamp or a candle nearby, put it in front of you." },
        { kind = "emote", text = "cups both hands around a small light, real or not." },
        { kind = "say", text = "If you've ever done nights you'll know there's a time, about four, when you go round and look in on everyone, and they're all asleep, and there's not one of them will ever know you did it." },
        { kind = "say", text = "This is about somebody on nights." },
        { kind = "say", text = "There's a vault under the Badlands, Uldaman, and it was old before there were kings. There were people in there made of stone. They'd started to get ill. They were going soft.", variants = {
          Dwarf = "There's a vault under the Badlands, Uldaman, and it was old before there were kings. There were people in there made of stone. They'd started to go soft. You'll have worked out who they were, cousins. Don't spoil it.",
        } },
        { kind = "say", text = "One of them had cut her hand on something and it was wet. They all came and looked at it. They hadn't got a word for that." },
        { kind = "say", text = "There wasn't a cure. They asked if they could be put to sleep until there was. The keeper of the place told them yes, and he told them they'd be woken." },
        { kind = "emote", text = "draws one finger along the ground, as if closing a door." },
        { kind = "say", text = "You can't promise that and then all go to bed. Someone has to sit up. There were some small ones who did the work down there, all springs and good sense, and they said they'd do it." },
        { kind = "say", text = "They'd got it too, the illness. They knew. They'd seen the same list.", variants = {
          Gnome = "They'd got it too, the illness. They knew. They'd done the sum twice, to be sure, and then they put their hands up. I've got aunts like that.",
        } },
        { kind = "note", text = "Do not point out how brave it is. They did not notice either." },
        { kind = "say", text = "So the stone people slept, and then the keeper did. And the little ones went round with their lamps, and did the hinges, and tucked in anything that had come loose." },
        { kind = "say", text = "I couldn't tell you how long. There were whole kingdoms that came and went on top of them, and all they'd have heard of it was a bit of dust coming down." },
        { kind = "say", text = "The world broke, one of those nights. They'd have put it in the book. \"Noise. Hall six wants sweeping.\"" },
        { kind = "emote", text = "brushes some dust from the light." },
        { kind = "say", text = "They were getting warmer all this time. They got forgetful. You'd find one stood in a corridor, looking at her lamp, trying to think what she'd come in for." },
        { kind = "say", text = "They'd put it down somewhere, and go out for some air, and that'd be the last of them. They didn't mean anything by it. They'd just gone out for some air." },
        { kind = "say", text = "There was one evening she came back off her round, and there wasn't anybody to hand over to." },
        { kind = "note", text = "Leave a gap here, and after each of the next lines." },
        { kind = "say", text = "She said it to the wall. \"All's well.\" Then she picked the lamp up again, because it was time." },
        { kind = "say", text = "It was built for hundreds, that place. She let the far halls go. She'd shut a door, and that was one less to do. She never shut theirs." },
        { kind = "say", text = "Her hands had started to shake. She sat down one morning and there was something the matter with her, and it took her most of the day to find the word. She was tired." },
        { kind = "emote", text = "rubs one hand slowly with the other." },
        { kind = "say", text = "They'd none of them ever been old before. She worked it out. She'd not be there for the end of it." },
        { kind = "say", text = "She still hadn't got a cure for them. She went over it, what had been said to them that first night, and it was only that they'd be woken. No one had said better." },
        { kind = "say", text = "It wasn't far to the sleepers. It took her a good while. There was a lever, and it had been made for someone with a longer arm." },
        { kind = "emote", text = "reaches up with both hands, and pulls down slowly, with all their weight." },
        { kind = "note", text = "Wait. Then go on, as softly as you can." },
        { kind = "say", text = "Somebody coughed." },
        { kind = "say", text = "They sat up. They'd got beards. They were warm, and they were sore, and they'd no idea where they were. That was the first of the dwarves. There was a lamp burning over by the wall, and a little old woman sitting next to it." },
        { kind = "say", text = "They didn't know who she was. How would they? They took the lamp, so they could see their way out.", variants = {
          Dwarf = "They didn't know who she was. How would they? They took the lamp, so they could see their way out. We've still not found out her name. We've looked.",
        } },
        { kind = "emote", text = "lifts the light a little, and goes slowly round every face in the circle with it." },
        { kind = "say", text = "That's everyone. You go to sleep. I'm up anyway." },
      },
    },
  },
})
