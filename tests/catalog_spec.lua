local _, ns = ...

LMTYAS_DB = nil
LMTYAS_CharDB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local C, Copy = ns.Catalog, ns.Copy

local function mk(id, title, o)
  o = o or {}
  local suits = o.suits or {}
  return {
    id = id, title = title, own = o.own or false, broken = o.broken,
    zones = o.zones or {}, zone1 = (o.zones or {})[1], tone = o.tone, faction = o.faction,
    tags = o.tags or {}, suits = suits, explicitSuits = #suits > 0,
  }
end

local function ids(list)
  local out = {}
  for _, e in ipairs(list) do out[#out + 1] = e.id end
  return table.concat(out, ",")
end

-- ===== Search =====
local widow = mk("b:w", "The Widow's Lament", { tags = { "ghost", "grief" }, zones = { "Duskwood", "Westfall" }, tone = "tragic", faction = "Alliance" })
local fox = mk("b:f", "Fox Tale", { own = true })
local plain = mk("b:p", "Plain Road", { tone = "heroic", faction = "Neutral", zones = { "Elwynn Forest" } })
local all = { widow, fox, plain }

T.eq(ids(C.Filter(all, { q = "WIDOW" })), "b:w", "search is case-insensitive on title")
T.eq(ids(C.Filter(all, { q = "ghost" })), "b:w", "search matches a tag")
T.eq(#C.Filter(all, { q = "%a" }), 0, "pattern chars match literally")
T.eq(#C.Filter(all, { q = "[" }), 0, "open bracket does not error")
T.eq(#C.Filter(all, { q = "  " }), 3, "blank query matches everything")
T.eq(#C.Filter(all, { q = ("x"):rep(200) }), 0, "long query is harmless")
T.eq(#C.Filter(all, { q = ("w"):rep(59) .. "idow" }), 0, "query capped to 60 bytes")
T.eq(ids(C.Filter(all, { q = "fox " })), "b:f", "query is trimmed")
T.eq(#C.Filter(all, {}), 3, "empty state keeps all")
T.eq(#C.Filter(all, nil), 3, "nil state keeps all")

-- ===== Zone / tone / faction =====
T.eq(ids(C.Filter(all, { zone = "Westfall" })), "b:w", "zone matches any listed zone")
T.eq(ids(C.Filter(all, { zone = "Duskwood" })), "b:w", "zone matches first zone")
T.eq(ids(C.Filter(all, { zone = C.UNSPECIFIED })), "b:f", "unspecified zone")
T.eq(ids(C.Filter(all, { tone = "tragic" })), "b:w", "tone exact")
T.eq(ids(C.Filter(all, { tone = C.UNSPECIFIED })), "b:f", "unspecified tone")
T.eq(ids(C.Filter(all, { faction = "Neutral" })), "b:p", "Neutral is its own faction value")
T.eq(ids(C.Filter(all, { faction = "Alliance" })), "b:w", "faction exact")
T.eq(ids(C.Filter(all, { faction = C.UNSPECIFIED })), "b:f", "unspecified faction")
T.eq(ids(C.Filter(all, { tone = "heroic", faction = "Neutral", zone = "Elwynn Forest" })), "b:p", "filters combine")
T.eq(#C.Filter(all, { tone = "eerie" }), 0, "no match")

-- ===== Suits =====
local hum = mk("s1", "S1", { suits = { "Human", "Alliance" } })
T.eq(C.Suits(hum, { race = "Human" }), true, "suits by race")
T.eq(C.Suits(hum, { race = "Gnome", faction = "Alliance" }), true, "suits by faction")
T.eq(C.Suits(hum, { race = "Orc", faction = "Horde" }), false, "does not suit the other faction")
T.eq(C.Suits(hum, {}), false, "neutral ctx: explicit suits do not match")
T.eq(C.Suits(hum, nil), false, "nil ctx: explicit suits do not match")
T.eq(C.Suits(plain, { race = "Orc", faction = "Horde" }), true, "no suits suits everyone")
T.eq(C.Suits(plain, {}), true, "no suits suits neutral")
T.eq(C.ExplicitMatch(hum, { race = "Human" }), true, "explicit match")
T.eq(C.ExplicitMatch(plain, { race = "Human" }), false, "no suits is not an explicit match")
T.eq(C.ExplicitMatch(hum, {}), false, "neutral ctx has no explicit match")
local orcCtx = { race = "Orc", faction = "Horde" }
T.eq(ids(C.Filter({ hum, plain }, { mine = true }, orcCtx)), "b:p", "mine drops stories that do not suit")
T.eq(#C.Filter({ hum, plain }, { mine = true }, {}), 1, "mine under neutral keeps only unrestricted")
T.eq(#C.Filter({ hum, plain }, { mine = false }, orcCtx), 2, "mine off keeps all")

-- ===== Group: source =====
local own1 = mk("u:1", "Zeta Own", { own = true })
local own2 = mk("u:2", "Alpha Own", { own = true })
local bB = mk("b:b", "beta", {})
local bA = mk("b:a", "Alpha", {})
local bA2 = mk("b:a2", "Alpha", {})
local g = C.Group({ own1, own2, bB, bA2, bA }, "source", {})
T.eq(g[1].header, Copy.groupOwn, "own group first")
T.eq(g[2].header, Copy.groupBundled, "bundled group second")
T.eq(ids(g[1].items), "u:1,u:2", "own keep input order")
T.eq(ids(g[2].items), "b:a,b:a2,b:b", "bundled by lowercase title then id")
g = C.Group({ bB }, "source", {})
T.eq(g[1].hint, Copy.emptyOwn, "empty own group carries the hint")
T.eq(#g[1].items, 0, "empty own group has no items")

-- ===== Group: zone / tone / faction =====
local a = mk("a", "A", { zones = { "Westfall", "Duskwood" }, tone = "tragic", faction = "Horde" })
local b = mk("b", "B", { zones = { "Duskwood" }, tone = "eerie", faction = "Alliance" })
local c = mk("c", "C", { tone = "eerie" })
local d = mk("d", "D", { zones = { "Ashenvale" }, tone = "mythic", faction = "Neutral" })
local set = { a, b, c, d }
g = C.Group(set, "zone", {})
T.eq(g[1].header, "Ashenvale", "zone groups sorted")
T.eq(g[2].header, "Duskwood", "zone uses zones[1] only (b)")
T.eq(g[3].header, "Westfall", "story a sits under its first zone")
T.eq(g[#g].header, Copy.unspecified, "unspecified zone last")
T.eq(#g, 4, "four zone groups")
g = C.Group(set, "tone", {})
T.eq(g[1].header, "Eerie", "tone follows Story.TONES order, capitalised")
T.eq(g[2].header, "Tragic", "tragic second")
T.eq(g[3].header, "Mythic", "mythic after tragic per TONES order")
T.eq(#g, 3, "no empty tone groups and no unspecified without need")
g = C.Group(set, "faction", {})
T.eq(g[1].header, "Alliance", "faction order Alliance")
T.eq(g[2].header, "Horde", "faction order Horde")
T.eq(g[3].header, "Neutral", "faction order Neutral")
T.eq(g[4].header, Copy.unspecified, "unspecified faction last")

-- ===== For you =====
local dw = mk("dw", "Dwarf Tale", { suits = { "Dwarf" } })
local al = mk("al", "Alli Tale", { suits = { "Alliance" } })
local hd = mk("hd", "Horde Tale", { suits = { "Horde" } })
local free = mk("fr", "Free Tale", { zones = { "Loch Modan" } })
local pool = { dw, al, hd, free }
local dwarfCtx = { race = "Dwarf", faction = "Alliance", label = "Dwarf" }
g = C.Group(pool, "source", dwarfCtx)
T.eq(g[1].header, "For you (Dwarf)", "for-you group first")
T.eq(g[1].key, "foryou", "for-you key")
T.eq(ids(g[1].items), "al,dw", "for-you lists explicit matches")
for i = 2, #g do
  for _, e in ipairs(g[i].items) do
    T.ok(e.id ~= "dw" and e.id ~= "al", "for-you stories not repeated below")
  end
end
g = C.Group(pool, "source", {})
T.ok(g[1].header ~= "For you (Dwarf)" and g[1].key ~= "foryou", "neutral ctx has no for-you group")
g = C.Group({ free, hd }, "source", { mode = "auto" })
T.ok(g[1].key ~= "foryou", "ctx without race and faction has no for-you group")
g = C.Group({ free }, "source", dwarfCtx)
T.ok(g[1].key ~= "foryou", "no explicit match, no for-you group")

-- ===== Union rule =====
local function multiset(groups)
  local seen, n = {}, 0
  for _, gr in ipairs(groups) do
    for _, e in ipairs(gr.items) do
      seen[e.id] = (seen[e.id] or 0) + 1
      n = n + 1
    end
  end
  return seen, n
end
local universe = { a, b, c, d, dw, al, hd, free, own1, bB }
for _, by in ipairs({ "source", "zone", "tone", "faction" }) do
  for _, cx in ipairs({ {}, dwarfCtx, orcCtx }) do
    local seen, n = multiset(C.Group(universe, by, cx))
    T.eq(n, #universe, "union size for " .. by)
    local once = true
    for _, e in ipairs(universe) do
      if seen[e.id] ~= 1 then once = false end
    end
    T.ok(once, "every entry exactly once for " .. by)
  end
end

-- ===== Pick =====
local one = function() return 1 end
local cands = { mk("p1", "P1"), mk("p2", "P2"), mk("bx", "Bx", { broken = "bad" }) }
T.eq(C.Pick(cands, nil, one), "p1", "pick uses rng over candidates")
T.eq(C.Pick(cands, "p1", one), "p2", "pick avoids an immediate repeat")
T.eq(C.Pick({ cands[1], cands[3] }, "p1", one), "p1", "single candidate returned even if repeat")
T.eq(C.Pick({ cands[3] }, nil, one), nil, "only broken: nil")
T.eq(C.Pick({}, nil, one), nil, "empty: nil")
local picked = C.Pick(cands)
T.ok(picked == "p1" or picked == "p2", "default rng works and never picks broken")

-- ===== Zones =====
local zl = C.Zones({ a, b, d, c })
T.eq(table.concat(zl, ","), "Ashenvale,Duskwood,Westfall", "zones sorted unique")

-- ===== Minutes / LengthText =====
T.eq(C.Minutes(28), 6, "28 lines is 6 min")
T.eq(C.Minutes(1), 1, "1 line is 1 min")
T.eq(C.Minutes(0), 1, "0 lines is 1 min")
T.eq(C.LengthText({ min = 28, max = 28 }), "28 lines (~6 min)", "fixed length text")
T.eq(C.LengthText({ min = 18, max = 26 }), "18-26 lines (~4-6 min)", "range length text")
T.eq(C.LengthText({ stats = { sendable = 5 } }), "5 lines (~1 min)", "stats fallback")
T.eq(C.LengthText({}), "", "no length data")

-- ===== Entry / Entries with real stories =====
local lines = {}
for i = 1, 4 do lines[i] = { kind = "say", text = "line " .. i } end
ns.Story.Register({
  id = "b:cat1", schema = 1, rev = 1, title = "Cat | One", start = "main",
  meta = {
    zones = { "Duskwood" }, tone = "eerie", faction = "Alliance", tags = { "ghost" },
    suits = { "Human" }, author = "tjoffe75", summary = "A summary",
  },
  background = {
    { heading = "Names", text = "x" },
    { heading = "Sources", text = "https://warcraft.wiki.gg/wiki/A\nnot a url\nhttps://warcraft.wiki.gg/wiki/B" },
  },
  nodes = { main = { lines = lines } },
})
local e = C.Entry("b:cat1", ns.Library["b:cat1"], {})
T.eq(e.sources, 2, "sources counts https lines")
T.eq(e.zone1, "Duskwood", "entry zone1")
T.eq(e.tone, "eerie", "entry tone")
T.eq(e.explicitSuits, true, "entry explicit suits")
T.eq(e.stats.sendable, 4, "entry stats")
T.eq(e.min, 4, "entry min")
T.eq(e.branching, false, "entry not branching")
T.ok(not e.title:find("|", 1, true), "entry title sanitized")
T.eq(e.own, false, "bundled entry is not own")

local _, oid = ns.Own.Save("My Tale", "m1\nm2")
local list = C.Entries({})
T.eq(list[1].id, oid, "own stories first")
T.eq(list[1].own, true, "own flag")
local seenStarter = false
for _, x in ipairs(list) do
  if x.id == "b:starter" then seenStarter = true end
end
T.ok(seenStarter, "bundled stories included")

LMTYAS_DB.stories["u:90"] = { id = "u:90", title = "Cracked", source = "Hi\n-> @nowhere", created = 1, modified = 1 }
ns.DB:Init()
list = C.Entries({})
local brokenEntry
for _, x in ipairs(list) do
  if x.id == "u:90" then brokenEntry = x end
end
T.ok(brokenEntry ~= nil and brokenEntry.broken ~= nil and brokenEntry.stats == nil, "broken own entry has no stats")

-- ===== Figures are computed once per story (SC-7) =====
do
  local S, Own = ns.Story, ns.Own
  local real = { PathRange = S.PathRange, Stats = S.Stats }
  local calls = { PathRange = {}, Stats = {} }
  for name, fn in pairs(real) do
    S[name] = function(story)
      table.insert(calls[name], story.id)
      return fn(story)
    end
  end
  local function reset() calls.PathRange, calls.Stats = {}, {} end
  local function entry(id)
    for _, x in ipairs(C.Entries({})) do
      if x.id == id then return x end
    end
  end

  local _, id = Own.Save("Counted", "one\ntwo")
  local _, other = Own.Save("Other", "one")
  C.Entries({})
  reset()
  local before = entry(id)
  C.Entries({})
  T.eq(#calls.PathRange + #calls.Stats, 0, "nothing is computed again")
  T.ok(before.min == 2 and before.max == 2 and before.stats.sendable == 2, "figures from the cache are right")

  T.ok(Own.Save("Counted", "one\ntwo\nthree\n? Q\n-> A @a\n-> B @b\n@a\nx\n@b\nx\ny", id), "story edited")
  local after = entry(id)
  C.Entries({})
  T.ok(after.min == 4 and after.max == 5 and after.branching == true, "the new length shows at once")
  T.eq(table.concat(calls.PathRange, ","), id, "only the edited story is computed, once")

  -- Progress is the teller's place, not a figure of the story.
  local realPos = ns.Player.PositionOf
  local pos = { pos = 1 }
  ns.Player.PositionOf = function() return pos end
  T.eq(entry(id).position, pos, "position")
  pos = { pos = 2 }
  T.eq(entry(id).position, pos, "a new position without a new story")
  ns.Player.PositionOf = realPos

  local e1 = entry(id)
  e1.min, e1.max, e1.sources, e1.branching, e1.title = 99, 99, 99, false, "x"
  local e2 = entry(id)
  T.ok(e2.min == 4 and e2.max == 5 and e2.sources == 0 and e2.branching and e2.title == "Counted",
    "an entry changed by a caller does not change the next one")

  local held = setmetatable({ ns.Library[other] }, { __mode = "v" })
  T.ok(held[1] ~= nil, "story is there")
  Own.Delete(other)
  collectgarbage()
  collectgarbage()
  T.eq(held[1], nil, "a deleted story is not kept in memory")
  Own.Delete(id)
  S.PathRange, S.Stats = real.PathRange, real.Stats
end
