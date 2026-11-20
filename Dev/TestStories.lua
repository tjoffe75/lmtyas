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

ns.SlashHandlers.load = function(rest)
  if not ns.Player:Load(rest) then
    print("lmtyas: no story " .. tostring(rest))
    return
  end
  ns.UI:Show()
end
