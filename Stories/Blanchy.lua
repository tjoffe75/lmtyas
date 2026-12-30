local _, ns = ...

-- Bundled lore retelling: Old Blanchy and the Furlbrows (Westfall). Original wording; facts from
-- the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:blanchy",
  schema = 1,
  rev = 1,
  title = "Eight Handfuls of Oats",
  start = "main",
  meta = {
    author = "Hukos",
    lang = "en",
    summary = "Bandits, machines and murlocs, and all for a horse's supper. A small tale of heroism from Westfall.",
    zones = { "Westfall" },
    faction = "Alliance",
    tone = "humorous",
    tags = { "horse", "westfall", "farm", "short" },
    suits = { "Human", "Alliance" },
  },
  background = {
    { heading = "Names", text = "Old Blanchy, a tired horse.\nVerna and Theodore Furlbrow, who owned a farm and a wagon.\nThe Defias Brotherhood, the bandits of Westfall.\nThe young hero, an invented figure of the tale." },
    { heading = "Places", text = "Westfall, farmland gone wild.\nThe Jansen Stead, near the road to Elwynn." },
    { heading = "Facts", text = "The Furlbrows fled their farm when the Defias took it.\nTheir wagon broke down near the road, so they stayed there.\nVerna asks passers-by to gather oats for Blanchy.\nThe oats lie about on farms held by bandits and harvest machines gone mad.\nVerna is also known for a stew." },
    { heading = "If asked...", text = "Is Blanchy well? \"She was chewing when I left. She is generally chewing.\"\nWhy not mend the wagon? \"Somebody would have to stop fetching oats.\"\nWhat is in the stew? \"I asked that too. After the second bowl.\"" },
    { heading = "Sources", text = "Old Blanchy - https://warcraft.wiki.gg/wiki/Old_Blanchy\nVerna Furlbrow - https://warcraft.wiki.gg/wiki/Verna_Furlbrow\nPoor Old Blanchy - https://warcraft.wiki.gg/wiki/Poor_Old_Blanchy\nWestfall Stew - https://warcraft.wiki.gg/wiki/Westfall_Stew\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Tell it like a great war tale, with a serious face. It is about a horse." },
        { kind = "say", text = "You have all heard of the great deeds. The dragons, the dark towers. Tonight I sing of oats." },
        { kind = "anim", token = "STAND" },
        { kind = "say", text = "On the road out of Westfall there is a wagon with a broken wheel. Beside the wagon are the Furlbrows. And beside the Furlbrows stands Old Blanchy." },
        { kind = "say", text = "She is a horse. I would not say a fine horse. She has the look of someone who has been asked to help just once more." },
        { kind = "say", text = "They lost their farm to bandits, those good people, and got as far as that wheel would take them. It was not very far." },
        { kind = "say", text = "Along comes a young hero, on the way to glory, with a new sword. And Verna Furlbrow says: oh, you look strong. Could you find her a few oats?", variants = {
          Human = "Along comes a young hero out of Stormwind, the way we all did once, with a new sword. And Verna says: oh, could you find her a few oats?",
        } },
        { kind = "say", text = "A few oats! What could be simpler? There are farms all over Westfall. The sacks are simply lying about in the fields." },
        { kind = "note", text = "Lean in. Now comes the danger." },
        { kind = "say", text = "So are the bandits. So are the gnolls. And there are the machines, the harvesters, that went mad and now harvest whatever is standing up." },
        { kind = "emote", text = "swings both arms in stiff, terrible circles." },
        { kind = "say", text = "For one handful the hero fought two men in red masks. For the second, a scarecrow with a grudge. The third was in a tree. Do not ask me how." },
        { kind = "say", text = "It took all day. The hero lost a boot, a good deal of blood, and an argument with a gnoll. By sunset there were eight handfuls in the bag. Eight!" },
        { kind = "say", text = "The hero limped back up the road, and knelt, and held them out in both hands. The wind dropped. The whole of Westfall held its breath." },
        { kind = "emote", text = "kneels, and offers two cupped hands to the nearest listener." },
        { kind = "say", text = "And Blanchy looked at the oats. And she looked at the hero. And she ate them all in about the time it takes to say so." },
        { kind = "say", text = "Then she looked in the bag, to see if there were more." },
        { kind = "say", text = "I have known kings who were served worse, and thanked people less. So raise a cup, friends. To the oats, and to all who went for them." },
      },
    },
  },
})
