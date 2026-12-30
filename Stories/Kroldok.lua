local _, ns = ...

-- Bundled lore retelling: Krol'dok Stronghold (Riverglades). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:kroldok",
  schema = 1,
  rev = 1,
  title = "The Ogres Have Learned a Song",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "Everybody in the Riverglades knows that ogres cannot sing. Then one night a farmer stood in his yard and counted the voices.",
    zones = { "Riverglades", "Krol'dok Stronghold" },
    faction = "Alliance",
    tone = "eerie",
    tags = { "ogre", "riverglades", "twilight's hammer", "song", "dungeon", "short" },
    suits = { "Human", "Dwarf", "Alliance" },
  },
  background = {
    { heading = "Names", text = "The ogres of Krol'dok.\nThe Twilight's Hammer, a cult that serves the Old Gods.\nFern Crimsonleaf, who broke the siege of Farholde with a knife.\nThe farmer, his brother, the pedlar and the singing are invented for the tale." },
    { heading = "Places", text = "The Riverglades, a green country east of the Badlands.\nFarholde, the last human stronghold there.\nWindstead, a village by a lake.\nKrol'dok Stronghold, north of ruined Sunnyglade." },
    { heading = "Facts", text = "There was an old ogre mound in the Riverglades before the wars.\nWhen the Second War was nearly lost, ogres of the Twilight's Hammer fled there from the Tomb of Sargeras.\nThe people of Windstead left for Farholde. Of those who took the road, none lived.\nFarholde was besieged. Fern Crimsonleaf killed the leaders in their camp, and the besiegers were beaten and fled to Krol'dok.\nThe Twilight's Hammer is searching for something under Sunnyglade." },
    { heading = "If asked...", text = "What is the song about? \"Nobody who knows has come back to say.\"\nDid he find his brother? \"He is still asking. You will know him by the lantern.\"\nWhy take people at all? \"There is digging to be done, over in Sunnyglade. And perhaps that is the better answer.\"" },
    { heading = "Sources", text = "Krol'dok Stronghold - https://warcraft.wiki.gg/wiki/Krol'dok_Stronghold\nRiverglades - https://warcraft.wiki.gg/wiki/Riverglades\nSunnyglade - https://warcraft.wiki.gg/wiki/Sunnyglade\nFern Crimsonleaf - https://warcraft.wiki.gg/wiki/Fern_Crimsonleaf\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Start it as a joke about ogres. Let it go cold by itself." },
        { kind = "say", text = "Ogres cannot sing. Everybody in the Riverglades knows that. They shout, and they hit things. A farmer there told me that you get used to it." },
        { kind = "say", text = "They had lived up in Krol'dok for as long as anyone could remember. They stole sheep. It was a nuisance, like the weather." },
        { kind = "say", text = "Then others came, at the end of the war, from over the sea. They were ogres, too, but quiet ones. They belonged to the Twilight's Hammer. They had seen something on the way, and they did not speak of it." },
        { kind = "say", text = "After that nobody lost any sheep. The farmer thought that this was good news." },
        { kind = "say", text = "Then the people of Windstead packed their carts, and took the road south to Farholde. None of them came to the gate.", variants = {
          Human = "Then the people of Windstead packed their carts, and took the road south to Farholde. They were Stormwind folk, like us. None of them came to the gate.",
        } },
        { kind = "say", text = "And then the whole host came down and lay around Farholde, and waited for it to starve. What saved it was one woman who went into their camp in the dark, with a knife. In the morning they had no chiefs." },
        { kind = "say", text = "They ran back up to Krol'dok, and the gate was shut. And Farholde drank for three days, and the farmer with it." },
        { kind = "say", text = "On the fourth night he was sober. He was standing in his yard. And he heard them sing." },
        { kind = "emote", text = "turns their head, and listens to the dark." },
        { kind = "say", text = "It was not shouting. It was slow, and they all kept together. There were no words in it that he knew. It went on until the morning." },
        { kind = "say", text = "He is a careful man. The next night he took a stool out there, and counted the voices. They were deep ones, all of them. He made it forty." },
        { kind = "say", text = "That week there was a pedlar who did not come when he should have. And that night there were forty-one. And the new one was not deep." },
        { kind = "note", text = "Do not explain it. Go straight on." },
        { kind = "say", text = "Then it was a family with a wagon. Then two men who had gone out for wood. He stopped counting, he told me, on the night when he heard his brother." },
        { kind = "say", text = "So they are alive. That is how he looks at it. People who sing are alive. And he asks everyone who comes past with a sword if they are going that way." },
        { kind = "say", text = "If you are, then listen when you get close. If it is quiet, hurry. And if you hear them singing, then whatever you do, do not hum along." },
      },
    },
  },
})
