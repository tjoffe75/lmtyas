local _, ns = ...

LMTYAS_DB = nil
LMTYAS_CharDB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local S = ns.Story

local function errsOf(meta)
  local errors = {}
  S.ValidateMeta(meta, errors)
  return errors
end
local function valid(meta) return #errsOf(meta) == 0 end

-- ===== ValidateMeta =====
T.ok(valid({ starter = true, author = "Hukos", lang = "en" }), "starter meta valid")
T.ok(valid({ own = true }), "own meta valid")
T.ok(valid({
  zones = { "Duskwood" }, faction = "Alliance", tone = "eerie", tags = { "ghost" },
  suits = { "Human", "Alliance" }, author = "Hukos", summary = ("s"):rep(120),
}), "full meta valid")
T.ok(not valid({ tone = "spooky" }), "bad tone")
T.ok(not valid({ faction = "Scourge" }), "bad faction")
T.ok(not valid({ zones = "Duskwood" }), "zones not a table")
T.ok(not valid({ zones = { "a", "b", "c", "d", "e" } }), "5 zones")
T.ok(not valid({ zones = { ("z"):rep(41) } }), "long zone")
T.ok(not valid({ zones = { "a|b" } }), "pipe zone")
T.ok(not valid({ zones = { "a\1b" } }), "control zone")
T.ok(not valid({ tags = { "1", "2", "3", "4", "5", "6", "7", "8", "9" } }), "9 tags")
T.ok(not valid({ suits = { "Murloc" } }), "unknown suit")
T.ok(not valid({ suits = { "Neutral" } }), "neutral is not a suit")
T.ok(not valid({ suits = { "Human", "Dwarf", "Orc", "Troll", "Gnome", "Tauren", "Alliance" } }), "7 suits")
T.ok(not valid({ summary = ("s"):rep(201) }), "long summary")
T.ok(valid({ summary = ("s"):rep(200) }), "200 byte summary ok")
T.ok(not valid({ author = 5 }), "author not a string")
T.ok(not valid("meta"), "meta not a table")

-- ===== Story.Validate integration =====
local function story(meta)
  return {
    id = "b:metafix", schema = 1, rev = 1, title = "Meta fixture", start = "main", meta = meta,
    nodes = { main = { lines = { { kind = "say", text = "hello" } } } },
  }
end
T.ok(S.Validate(story({ tone = "eerie" })), "good meta validates")
T.ok(not S.Validate(story({ tone = "spooky" })), "bad meta fails Validate")
T.ok(not S.Validate(story("x")), "non-table meta fails Validate")
T.ok(not S.Register(story({ faction = "Murloc" })), "bad bundled meta does not register")
T.eq(ns.Library["b:metafix"], nil, "bad meta not in library")

-- ===== CleanMeta =====
T.eq(S.CleanMeta(nil), nil, "nil meta")
T.eq(S.CleanMeta(5), nil, "number meta")
T.eq(S.CleanMeta("x"), nil, "string meta")
local c = S.CleanMeta({
  zones = { " Duskwood ", 5, "x|y" }, tone = "EERIE", faction = "Horde",
  tags = { "Ghost", "ghost", "" }, suits = { "Dwarf", "Murloc" },
})
T.eq(#c.zones, 1, "one zone")
T.eq(c.zones[1], "Duskwood", "zone trimmed")
T.eq(c.tone, "eerie", "tone folded")
T.eq(c.faction, "Horde", "faction kept")
T.eq(#c.tags, 1, "tags deduped")
T.eq(c.tags[1], "ghost", "tag lowercased")
T.eq(#c.suits, 1, "one suit")
T.eq(c.suits[1], "Dwarf", "suit kept")
T.eq(S.CleanMeta({ faction = "horde" }).faction, "Horde", "faction canonical")
T.eq(S.CleanMeta({ zones = {}, tone = "nope", tags = { 1, 2 }, suits = {} }), nil, "all-empty is nil")
T.eq(S.CleanMeta({ summary = " A |lost bell. " }).summary, S.Sanitize("A |lost bell."), "summary cleaned")
T.eq(#S.CleanMeta({ summary = ("a"):rep(199) .. "\195\165" }).summary, 199, "summary is cut between letters")
T.eq(S.CleanMeta({ summary = "  " }), nil, "blank summary")
local many = {}
for i = 1, 50 do many[i] = "tag" .. i end
T.eq(#S.CleanMeta({ tags = many }).tags, 8, "50 tags capped to 8")
T.ok(pcall(S.CleanMeta, { zones = { {}, true }, tags = "x", suits = 7, tone = {}, faction = 3 }), "never raises")

-- ===== PathRange =====
local function lines(n, prefix)
  local out = {}
  for i = 1, n do out[i] = { kind = "say", text = (prefix or "l") .. i } end
  return out
end
local function mk(nodes) return { id = "b:pr", schema = 1, rev = 1, title = "pr", start = "main", nodes = nodes } end

local lo, hi = S.PathRange(mk({ main = { lines = lines(20) } }))
T.eq(lo, 20, "linear min")
T.eq(hi, 20, "linear max")

local branchy = mk({
  main = { lines = lines(10), choice = { prompt = "Which?", options = {
    { label = "A", target = "a" }, { label = "B", target = "b" } } } },
  a = { lines = lines(3), next = "rejoin" },
  b = { lines = lines(7), next = "rejoin" },
  rejoin = { lines = lines(5) },
})
lo, hi = S.PathRange(branchy)
T.eq(lo, 18, "branch min")
T.eq(hi, 22, "branch max")

local loop = mk({
  main = { lines = lines(2), choice = { prompt = "Again?", options = {
    { label = "Again", target = "main" }, { label = "Done", target = "fin" } } } },
  fin = { lines = lines(3) },
})
lo, hi = S.PathRange(loop)
T.ok(lo and hi and lo >= 0 and hi >= lo and hi < 1000, "loop terminates with finite range")
T.eq(lo, 5, "loop min")

lo, hi = S.PathRange(mk({
  main = { lines = {}, choice = { prompt = "Pick", options = {
    { label = "A", target = "a" }, { label = "B", target = "b" } } } },
  a = { lines = lines(2) }, b = { lines = lines(4) },
}))
T.eq(lo, 2, "empty main min")
T.eq(hi, 4, "empty main max")

local mixed = mk({ main = { lines = {
  { kind = "say", text = "a" }, { kind = "emote", text = "b" }, { kind = "anim", token = "BOW" }, { kind = "note", text = "n" },
} } })
lo = S.PathRange(mixed)
T.eq(lo, S.Stats(mixed).sendable, "PathRange matches Stats sendable kinds")
T.eq(lo, 3, "say, emote and anim count")
