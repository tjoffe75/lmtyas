local _, ns = ...

-- Bundled lore retelling: Krol'dok Stronghold (Riverglades). Original wording; facts from the cited
-- warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:kroldok",
  schema = 1,
  rev = 2,
  title = "The Ogres Have Learned a Song",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "Everybody in the Riverglades knows that ogres cannot sing. Then one night a singing teacher stood in the yard and heard them do it well.",
    zones = { "Riverglades", "Krol'dok Stronghold" },
    faction = "Alliance",
    tone = "eerie",
    tags = { "ogre", "riverglades", "twilight's hammer", "song", "dungeon", "short" },
    suits = { "Human", "Dwarf", "Alliance" },
  },
  background = {
    { heading = "Names", text = "The ogres of Krol'dok.\nThe Twilight's Hammer, a cult that serves the Old Gods.\nFern Crimsonleaf, who broke the siege of Farholde with a knife.\nThe singing teacher who tells it, the neighbour, his brother, the pedlar and the singing are invented for the tale." },
    { heading = "Places", text = "The Riverglades, a green country east of the Badlands.\nFarholde, the last human stronghold there.\nWindstead, a village by a lake.\nKrol'dok Stronghold, north of ruined Sunnyglade." },
    { heading = "Facts", text = "There was an old ogre mound in the Riverglades before the wars.\nWhen the Second War was nearly lost, ogres of the Twilight's Hammer fled there from the Tomb of Sargeras.\nThe people of Windstead left for Farholde. Of those who took the road, none lived.\nFarholde was besieged. Fern Crimsonleaf killed the leaders in their camp, and the besiegers were beaten and fled to Krol'dok.\nThe Twilight's Hammer is searching for something under Sunnyglade." },
    { heading = "If asked...", text = "What is the song about? \"I don't know the language. The phrasing's beautiful.\"\nDid he find his brother? \"He hears him every night. He's very happy about it.\"\nWhy take people at all? \"I'd have said they were short of tenors. There's digging going on over in Sunnyglade, too.\"" },
    { heading = "Sources", text = "Krol'dok Stronghold - https://warcraft.wiki.gg/wiki/Krol'dok_Stronghold\nRiverglades - https://warcraft.wiki.gg/wiki/Riverglades\nSunnyglade - https://warcraft.wiki.gg/wiki/Sunnyglade\nFern Crimsonleaf - https://warcraft.wiki.gg/wiki/Fern_Crimsonleaf\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You teach singing, and you listen for a living. Begin with a joke about ogres. Let it go cold by itself." },
        { kind = "emote", text = "hums one note, holds up a finger, and hums it again a little lower." },
        { kind = "say", text = "Everyone can sing. I tell all my pupils that. Then I moved to the Riverglades, and I met ogres." },
        { kind = "say", text = "They lived up in Krol'dok, and they'd come down for sheep, and they'd be bellowing. It was always the same two notes and neither of them was a note. I used to lie in bed and correct them." },
        { kind = "say", text = "Then there was a second lot, after the war, from over the sea. They were quiet. They belonged to the Twilight's Hammer. They moved in with the others, and after that I didn't hear any bellowing at all." },
        { kind = "say", text = "The farmers were delighted. There wasn't a sheep missing." },
        { kind = "say", text = "A whole village went that autumn, Windstead. They packed up their carts to go south to Farholde, where there's a wall. They had a decent little choir there. Farholde never saw a single cart.", variants = {
          Human = "A whole village went that autumn, Windstead. They were Stormwind people, I'd taught half of them. They packed up their carts to go south to Farholde, where there's a wall. They had a decent little choir. Farholde never saw a single cart.",
        } },
        { kind = "say", text = "Farholde was next. The ogres and their friends sat down all round it to wait. There was a woman inside called Fern Crimsonleaf, and she went out in the dark with a knife. By morning they hadn't a leader left, and they ran home and shut the gate." },
        { kind = "say", text = "We had three days of drinking. I conducted." },
        { kind = "say", text = "It was the fourth night, and I was in the yard, being sorry for myself. I heard them start." },
        { kind = "emote", text = "turns their head, and listens to the dark." },
        { kind = "say", text = "It was together. You don't know how hard that is. I've had choirs for thirty years, and I've had about four evenings when it was really together. It was very slow, and very low, and I didn't know the language. I stood there with my mouth open." },
        { kind = "say", text = "I'm ashamed to say it. I thought, who's teaching them?" },
        { kind = "note", text = "Keep the voice of somebody who is interested in music." },
        { kind = "say", text = "I went out with a chair the next night. I wanted to know how he'd laid out the parts. It was all basses. I counted forty." },
        { kind = "say", text = "There was a pedlar who'd been due on the Thursday, with my strings. He didn't turn up. That night there were forty-one, and one was a tenor." },
        { kind = "say", text = "He was flat. He was dragging behind the others, the way you do when you don't know the words. By Sunday he had it perfectly." },
        { kind = "note", text = "Do not explain it. Go straight on." },
        { kind = "say", text = "Then there was a family with a wagon. I heard that come in. It was two sopranos." },
        { kind = "say", text = "My neighbour sits out there with me now. His brother went up for firewood. He asked me if I could tell, by the sound, whether they were all right. I told him you can't sing if you can't breathe. He was so grateful. He says it to everyone who comes by." },
        { kind = "say", text = "He heard him last week. \"That's him! That's him, he always goes up at the end!\" He had hold of my arm. I didn't like to tell him that everybody goes up at the end." },
        { kind = "say", text = "You'll be going up there, I suppose, with those swords. I wish you'd listen for me when you get close. There's a place in the second verse, and I can't make out from here how they do it." },
        { kind = "emote", text = "hums the note again, lower than before, and stops very suddenly." },
        { kind = "say", text = "I didn't teach you that one." },
      },
    },
  },
})
