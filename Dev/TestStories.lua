-- Dev-only test stories (plan 02-09). Never packaged in release builds.
-- /lmtyas load d:long  or  /lmtyas load d:nobg
local _, ns = ...

ns.Story.Register({
  id = "d:long",
  schema = 1,
  rev = 1,
  title = "Dev: long lines",
  start = "main",
  meta = { lang = "sv" },
  nodes = {
    main = {
      lines = {
        { kind = "note", text = "Dev test: the first say line is 315 bytes with multi-byte characters." },
        { kind = "say", text = "Det var en g\195\165ng en r\195\164v som vandrade \195\182ver fj\195\164llen, s\195\165 l\195\165ngt fr\195\165n \195\164lvens k\195\164lla att \195\164ven stj\195\164rnorna gl\195\182mt hans namn. Det var en g\195\165ng en r\195\164v som vandrade \195\182ver fj\195\164llen, s\195\165 l\195\165ngt fr\195\165n \195\164lxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx\240\159\148\165 Sedan vilade han vid elden och lyssnade p\195\165 nattens ljud." },
        { kind = "say", text = "Ett kort stycke abcdefghi abcdefghi abcdefghi abcdefghi abcdefghi abcdefghi abcdefghi abcdefghi abcdefghi abcdefghi abcdefghi abcdefghi abcdefghi abcdefghi abcdefghi abcdefghi abcdefghi abcdefghi abcdefghi abcd" },
        { kind = "emote", text = "looks into the fire." },
        { kind = "anim", token = "TALK" },
      },
    },
  },
})

ns.Story.Register({
  id = "d:nobg",
  schema = 1,
  rev = 1,
  title = "Dev: no background",
  start = "main",
  meta = { lang = "en" },
  nodes = {
    main = {
      lines = {
        { kind = "say", text = "This story has no background sheet." },
        { kind = "say", text = "Second and last line." },
      },
    },
  },
})

ns.Story.Register({
  id = "d:branch",
  schema = 1,
  rev = 1,
  title = "Dev: branch test",
  start = "main",
  meta = { lang = "en" },
  nodes = {
    main = {
      lines = {
        { kind = "say", text = "Gather round, and I will tell you a tale." },
        { kind = "note", text = "Tell them they choose" },
        { kind = "emote", text = "pokes the fire with a stick." },
      },
      choice = {
        prompt = "Which tale?",
        options = {
          { label = "The bell", target = "bell" },
          { label = "The fox", target = "fox" },
          { label = "The wolf", target = "wolf" },
        },
      },
    },
    bell = {
      lines = {
        { kind = "say", text = "Far away a bell rang, though no one had touched it." },
        { kind = "say", text = "It rang until the sun came up." },
      },
      next = "ending",
    },
    fox = {
      lines = { { kind = "say", text = "A fox crept close to the fire, sly and silent." } },
      choice = {
        prompt = "Happy or sad end?",
        options = {
          { label = "Happy", target = "happy" },
          { label = "Sad", target = "sad" },
        },
      },
    },
    wolf = {
      lines = { { kind = "emote", text = "lowers their voice to a growl." } },
      next = "ending",
    },
    happy = {
      lines = { { kind = "say", text = "The fox found a warm den and slept well." } },
      next = "ending",
    },
    sad = {
      lines = { { kind = "say", text = "The fox wandered on and was never seen again." } },
    },
    ending = {
      lines = {
        { kind = "say", text = "And that is the tale." },
        { kind = "anim", token = "BOW" },
      },
    },
  },
})

ns.SlashHandlers.load = function(rest)
  if not ns.Player:Load(rest) then
    print("lmtyas: no story " .. tostring(rest))
    return
  end
  ns.UI:Show()
end

-- One press each. Write down the numbers of those that do not move.
local animLines = { { kind = "yell", text = "This is a yell. Is it red in the chat?" } }
for i, token in ipairs({ "TALKEX", "TALKQ", "NOD", "NO", "SHRUG", "GASP", "COWER", "PONDER", "CHEER", "ROAR", "DANCE", "SING", "PRAY", "BEG", "SLEEP", "EAT", "DRINK", "READ", "CHICKEN", "FLEX", "KISS", "RUDE", "TRAIN" }) do
  animLines[#animLines + 1] = { kind = "note", text = i .. ". /" .. ns.Story.AnimWord(token) .. ": do you move?" }
  animLines[#animLines + 1] = { kind = "anim", token = token }
end
ns.Story.Register({
  id = "d:anims", schema = 1, rev = 1, title = "Dev: new animations", start = "main",
  meta = { lang = "en" }, nodes = { main = { lines = animLines } },
})
