local _, ns = ...

-- Bundled lore retelling: Old Blanchy and the Furlbrows (Westfall). Original wording; facts from
-- the cited warcraft.wiki.gg pages.
ns.Story.Register({
  id = "b:blanchy",
  schema = 1,
  rev = 2,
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
    { heading = "Names", text = "Old Blanchy, a tired horse.\nVerna and Theodore Furlbrow, who owned a farm and a wagon.\nThe Defias Brotherhood, the bandits of Westfall.\nThe bard and the young hero, invented for the tale. The song is the bard's own work." },
    { heading = "Places", text = "Westfall, farmland gone wild.\nThe Jansen Stead, near the road to Elwynn." },
    { heading = "Facts", text = "The Furlbrows fled their farm when the Defias took it.\nTheir wagon broke down near the road, so they stayed there.\nVerna asks passers-by to gather oats for Blanchy.\nThe oats lie about on farms held by bandits and harvest machines gone mad.\nVerna is also known for a stew." },
    { heading = "If asked...", text = "Is Blanchy well? \"She thrives! She was chewing when I left. She was looking at my hat.\"\nWhy not mend the wagon? \"Who'd do it? They're all out fetching oats.\"\nWhat is in the stew? \"There's a verse about that. I've been asked not to.\"" },
    { heading = "Sources", text = "Old Blanchy - https://warcraft.wiki.gg/wiki/Old_Blanchy\nVerna Furlbrow - https://warcraft.wiki.gg/wiki/Verna_Furlbrow\nPoor Old Blanchy - https://warcraft.wiki.gg/wiki/Poor_Old_Blanchy\nWestfall Stew - https://warcraft.wiki.gg/wiki/Westfall_Stew\nRetold in original words for lmtyas by Hukos." },
  },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "You are a bard who was promised a hall, a harp and a hundred warriors. You have got this instead. Give it everything you have." },
        { kind = "emote", text = "rises, throws back an invisible cloak, and waits for a silence that nobody is keeping." },
        { kind = "say", text = "O hear me, ye mighty! I was told there'd be a harp. O hear me anyway! I sing of blood, of iron, and of oats!" },
        { kind = "anim", token = "STAND" },
        { kind = "say", text = "Upon the western road there stands a wagon, and its wheel is broken, like the hearts of kings! That's the Furlbrows' wagon. Bandits took the farm. They got about a mile." },
        { kind = "say", text = "And by that wagon, wind-whipped, noble, unbowed! Well, slightly bowed. She's nineteen. By that wagon stands the mare they call Old Blanchy!" },
        { kind = "say", text = "Then came a hero, young and fair of face, whose sword had never yet been out of its wrapper. And unto him spake the lady Verna: \"You look strong, dear. She'd love a few oats.\"", variants = {
          Human = "Then came a hero out of Stormwind, fair of face, whose sword had never yet been out of its wrapper. It might have been any of us. And unto him spake the lady Verna: \"You look strong, dear. She'd love a few oats.\"",
        } },
        { kind = "say", text = "\"Lady,\" he cried, \"is that all?\" And the crows fell silent, for even the crows knew." },
        { kind = "note", text = "Lean in. Drop to a terrible whisper." },
        { kind = "say", text = "For Westfall's fields are sown with death! The bandits have the barns, the gnolls have got the ditches, and there are the reapers, great engines of brass that went mad at harvest, and they are harvesting yet!" },
        { kind = "emote", text = "swings both arms in stiff, terrible circles." },
        { kind = "say", text = "The first handful he won from two men in crimson masks! The second, from a scarecrow. I don't know what it had against him. The third was up a tree, and history does not say how it got there." },
        { kind = "say", text = "The fourth! I'll be honest, the fourth was just lying on a wall." },
        { kind = "say", text = "All day the battle raged! He lost a boot. He lost much blood. He lost an argument with a gnoll about whose field it was, and in fairness the gnoll had a point." },
        { kind = "say", text = "And as the red sun sank, he counted what was in the bag. Eight! Eight handfuls! Sing it with me! You needn't sing it with me." },
        { kind = "emote", text = "staggers forward, falls to both knees, and offers two cupped hands to the nearest listener." },
        { kind = "say", text = "On bended knee he held them out to her. The wind stood still. The very stars leaned down!" },
        { kind = "note", text = "Hold the pose until somebody laughs, or until your knees hurt." },
        { kind = "say", text = "And she ate them." },
        { kind = "say", text = "It took about as long as it takes to say so. Then she looked in the bag." },
        { kind = "emote", text = "gets up with some difficulty, and dusts both knees." },
        { kind = "say", text = "There's a verse here where the king makes him a lord. That's from another song, I put it in when there's a king present. What he got was a bowl of Verna's stew, and he was sick." },
        { kind = "say", text = "And still she stands there! And still she's hungry! And still they come up that road, the young, the brave, with their swords in the wrapper!" },
        { kind = "emote", text = "bows very low, and holds out a hat." },
        { kind = "say", text = "It's traditional to throw something. I take oats." },
      },
    },
  },
})
