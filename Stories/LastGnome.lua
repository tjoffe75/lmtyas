local _, ns = ...

-- Bundled lore retelling: the last mechagnome of Uldaman (Badlands). Original wording; facts from
-- the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:last_gnome",
  schema = 1,
  rev = 1,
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
    { heading = "Names", text = "The earthen, people of living stone, forebears of the dwarves.\nThe mechagnomes, small servants of metal, forebears of the gnomes.\nArchaedas, the keeper who sealed the vault.\nIronaya, the giantess who built it.\nThe curse of flesh, which turned stone and metal into flesh and blood." },
    { heading = "Places", text = "Uldaman, a titan vault in the Badlands.\nThe Badlands, dry hills south of Loch Modan." },
    { heading = "Facts", text = "Some earthen fell ill with the curse of flesh and asked to sleep until there was a cure.\nArchaedas promised that they would be woken one day. Then he slept as well.\nThe mechagnomes knew that they were cursed too, and offered to stay awake.\nAfter the world broke, most of them turned to flesh, forgot their task and wandered off.\nThe last one tended the vault alone. She woke the earthen with her dying breath.\nThey had become dwarves." },
    { heading = "If asked...", text = "What was she called? \"Nobody wrote it down. She would have been the one to do it.\"\nWas there ever a cure? \"No. They got up and lived without one.\"\nDo the dwarves know this? \"They are digging for it. They are getting close.\"" },
    { heading = "Sources", text = "Uldaman - https://warcraft.wiki.gg/wiki/Uldaman\nEarthen - https://warcraft.wiki.gg/wiki/Earthen\nMechagnome - https://warcraft.wiki.gg/wiki/Mechagnome\nIronaya - https://warcraft.wiki.gg/wiki/Ironaya\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "This is the quietest of them all. If there is a lamp or a candle nearby, put it in front of you." },
        { kind = "emote", text = "cups both hands around a small light, real or not." },
        { kind = "say", text = "This is a tale about somebody who did her job. It does not sound like much, I know. Wait." },
        { kind = "say", text = "Far down under the Badlands there is a vault. It was old before there were kings. In it there were people made of stone, and they had begun to fall ill." },
        { kind = "say", text = "It was a strange illness. They were growing soft. One of them cut her hand, and it was wet. Nobody had ever seen that before.", variants = {
          Dwarf = "It was a strange illness. They were growing soft. One of them cut her hand, and it bled. You see where this is going, cousins.",
        } },
        { kind = "say", text = "They were frightened, and they asked to be put to sleep until somebody found a cure. And the great keeper of that place promised them two things." },
        { kind = "say", text = "You shall sleep safely, he said. And one day you shall be woken." },
        { kind = "emote", text = "draws one finger along the ground, as if closing a door." },
        { kind = "say", text = "But somebody has to stay up, to keep a promise like that. And there were the little ones, the servants, all wheels and springs and good sense." },
        { kind = "say", text = "We will do it, they said. You must understand that they had the same illness. They knew it. They had read the same page. They put up their hands anyway.", variants = {
          Gnome = "We will do it, they said. They had the same illness, and they knew. They had checked the numbers twice. They put up their hands anyway.",
        } },
        { kind = "note", text = "Give that a moment. It is the bravest thing in the tale, and nobody in it notices." },
        { kind = "say", text = "So the stone folk slept. After a while the keeper slept too. And the little ones went round with their lamps, and oiled the doors, and looked in on everyone." },
        { kind = "say", text = "I do not mean for a year. Whole peoples came up into the sunlight, and built towers, and fell down. The little ones went round with their lamps." },
        { kind = "say", text = "Then the world broke. You have heard about that night from others. Down there it was a noise, and dust, and a great many things to repair." },
        { kind = "emote", text = "brushes dust from the light." },
        { kind = "say", text = "And the illness went on with its work. Their hands grew warm. Their thoughts grew cloudy. One would stop in a passage with a lamp and wonder what it was for." },
        { kind = "say", text = "One by one they put the lamps down and walked out of the door, blinking. They were not bad people. They had only forgotten." },
        { kind = "say", text = "Until one evening one of them came back from her round, and there was nobody to tell that all was well." },
        { kind = "note", text = "Do not hurry the next lines. Nothing happens in them for a very long time." },
        { kind = "say", text = "So she told the wall. All is well. And she took the lamp, and went round again." },
        { kind = "say", text = "She could not mend it all. It was built for hundreds. She closed off one hall, and then the next. But never the one with the sleepers." },
        { kind = "say", text = "And she grew warm like the others. Her hands began to shake. One morning she found that she was tired. She had to look for the word." },
        { kind = "emote", text = "rubs one hand slowly with the other." },
        { kind = "say", text = "She was old, you see. Nobody had ever been that before, down there. She did the sum, and she saw that she would not be there to finish her round." },
        { kind = "say", text = "There was still no cure. Nobody had come. But she thought about the promise, and it did not say that there would be a cure. It said that they would be woken." },
        { kind = "say", text = "So she went down to the sleepers. It was not far. It took her a long time. And there was a great lever on the wall, made for bigger hands than hers." },
        { kind = "emote", text = "reaches up with both hands, and pulls down slowly, with all their weight." },
        { kind = "say", text = "And then there was the sound of stone, all through the dark. And somebody coughed." },
        { kind = "note", text = "Wait. Then say the next line as softly as you can." },
        { kind = "say", text = "They sat up and looked at one another. They had beards. They were warm. And by the wall there was a lamp still burning, and a small old woman beside it." },
        { kind = "say", text = "They did not know who she was. They could not have known. They took up the lamp, and it showed them the way out, and that is how there came to be dwarves.", variants = {
          Dwarf = "They did not know who she was. They took up the lamp, and it showed them the way out. And that is us. That is where we come from.",
        } },
        { kind = "say", text = "So when you see a dwarf and a gnome share a table, and squabble over the bill, you might think of it. One of them once stayed up for the other." },
        { kind = "emote", text = "lifts the light a little, and looks round at every face in turn." },
        { kind = "say", text = "All is well. Good night." },
      },
    },
  },
})
