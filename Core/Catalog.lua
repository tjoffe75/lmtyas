local _, ns = ...

-- Library catalog: pure entry building, search, filters, grouping, suits and Pick for me (D-12, D-14..D-17).
-- No frames, no SavedVariables and no chat: UI/Library.lua renders what this returns.
local Catalog = {}
ns.Catalog = Catalog

Catalog.UNSPECIFIED = "__unspecified"
local QUERY_MAX = 60
local SECONDS_PER_LINE = 13 -- A4: average pace of a told line

local function clean(s)
  return ns.Story.Sanitize(tostring(s or ""))
end

local function cleanList(list)
  local out = {}
  if type(list) ~= "table" then return out end
  for _, v in ipairs(list) do
    local s = clean(v)
    if s ~= "" then out[#out + 1] = s end
  end
  return out
end

local function titleKey(e)
  return (e.title or ""):lower()
end

local function byTitle(a, b)
  if titleKey(a) ~= titleKey(b) then return titleKey(a) < titleKey(b) end
  return a.id < b.id
end

local function sourcesCount(story)
  local n = 0
  if type(story.background) ~= "table" then return 0 end
  for _, section in ipairs(story.background) do
    if type(section) == "table" and section.heading == "Sources" and type(section.text) == "string" then
      for line in section.text:gmatch("[^\n]+") do
        if line:find("https://", 1, true) then n = n + 1 end
      end
    end
  end
  return n
end

-- Figures that follow from the story alone. Walking every path is slow, and the Library builds its
-- entries at each key press, so they are kept per story table. Saving a story makes a new table, and
-- the weak keys let the old one go. Shared by all entries of a story: read stats, never change it.
local figures = setmetatable({}, { __mode = "k" })

local function figuresOf(story)
  local f = figures[story]
  if not f then
    f = { stats = ns.Story.Stats(story), sources = sourcesCount(story) }
    f.min, f.max = ns.Story.PathRange(story)
    figures[story] = f
  end
  return f
end

function Catalog.Entry(id, story, _)
  local f = figuresOf(story)
  local m = type(story.meta) == "table" and story.meta or {}
  local zones = cleanList(m.zones)
  local suits = cleanList(m.suits)
  local e = {
    id = id,
    title = clean(story.title),
    own = ns.Own ~= nil and ns.Own.IsOwnId(id) or false,
    zones = zones,
    zone1 = zones[1],
    tone = type(m.tone) == "string" and m.tone ~= "" and clean(m.tone) or nil,
    faction = type(m.faction) == "string" and m.faction ~= "" and clean(m.faction) or nil,
    tags = cleanList(m.tags),
    suits = suits,
    explicitSuits = #suits > 0,
    author = type(m.author) == "string" and m.author ~= "" and clean(m.author) or nil,
    summary = type(m.summary) == "string" and m.summary ~= "" and clean(m.summary) or nil,
    sources = f.sources,
    stats = f.stats,
    min = f.min,
    max = f.max,
    branching = f.stats.branching,
  }
  e.position = ns.Player and ns.Player:PositionOf(id) or nil
  return e
end

-- Own stories in Own.List order (broken ones included), then every other library id.
function Catalog.Entries(ctx)
  local out, ownIds = {}, {}
  for _, o in ipairs(ns.Own.List()) do
    ownIds[o.id] = true
    local story = ns.Library[o.id]
    if story and not o.broken then
      out[#out + 1] = Catalog.Entry(o.id, story, ctx)
    else
      out[#out + 1] = {
        id = o.id, title = clean(o.title), own = true, broken = clean(o.broken or "?"),
        zones = {}, tags = {}, suits = {}, explicitSuits = false, sources = 0,
      }
    end
  end
  local ids = {}
  for id in pairs(ns.Library) do
    if not ownIds[id] then ids[#ids + 1] = id end
  end
  table.sort(ids)
  for _, id in ipairs(ids) do out[#out + 1] = Catalog.Entry(id, ns.Library[id], ctx) end
  -- Shipped stories that failed validation stay visible as "needs fixing" rows (WR-01).
  for _, f in ipairs(ns.Story.loadFailures or {}) do
    if not ns.Library[f.id] and not ownIds[f.id] then
      out[#out + 1] = {
        id = f.id, title = clean(f.id), own = false, broken = clean(f.errors and f.errors[1] or "?"),
        zones = {}, tags = {}, suits = {}, explicitSuits = false, sources = 0,
      }
    end
  end
  for _, e in ipairs(out) do
    e.favourite = ns.Lists.IsFavourite(e.id)
    local place, item = ns.Lists.PlaceInTonight(e.id)
    e.tonight, e.told = place, item ~= nil and item.told == true
  end
  return out
end

local function hasValue(list, v)
  for _, x in ipairs(list) do
    if x == v then return true end
  end
  return false
end

-- Explicit suits must name the teller's race or faction; no explicit suits suits everyone (D-16).
function Catalog.Suits(entry, ctx)
  if not entry.explicitSuits then return true end
  ctx = ctx or {}
  return (ctx.race ~= nil and hasValue(entry.suits, ctx.race))
    or (ctx.faction ~= nil and hasValue(entry.suits, ctx.faction))
end

function Catalog.ExplicitMatch(entry, ctx)
  if not entry.explicitSuits then return false end
  return Catalog.Suits(entry, ctx)
end

local trim = ns.Util.Trim

local function matchesChoice(want, value)
  if want == nil then return true end
  if want == Catalog.UNSPECIFIED then return value == nil end
  return value == want
end

function Catalog.Filter(entries, state, ctx)
  state = state or {}
  local q = trim(tostring(state.q or "")):sub(1, QUERY_MAX):lower()
  local out = {}
  for _, e in ipairs(entries) do
    local ok = true
    if q ~= "" then
      local hay = ((e.title or "") .. " " .. table.concat(e.tags or {}, " ")):lower()
      ok = hay:find(q, 1, true) ~= nil
    end
    if ok and state.zone ~= nil then
      if state.zone == Catalog.UNSPECIFIED then
        ok = #(e.zones or {}) == 0
      else
        ok = hasValue(e.zones or {}, state.zone)
      end
    end
    if ok then ok = matchesChoice(state.tone, e.tone) end
    if ok then ok = matchesChoice(state.faction, e.faction) end
    if ok and state.fav then ok = e.favourite == true end
    if ok and state.mine then ok = Catalog.Suits(e, ctx) end
    if ok then out[#out + 1] = e end
  end
  return out
end

function Catalog.Zones(entries)
  local seen, out = {}, {}
  for _, e in ipairs(entries) do
    for _, z in ipairs(e.zones or {}) do
      if not seen[z] then
        seen[z] = true
        out[#out + 1] = z
      end
    end
  end
  table.sort(out, function(a, b)
    if a:lower() ~= b:lower() then return a:lower() < b:lower() end
    return a < b
  end)
  return out
end

local capitalise = ns.Util.Capitalise

-- Buckets entries by a single-valued key, ordered by `order`, with Unspecified last.
local function bucketGroups(entries, keyOf, order, headerOf, prefix)
  local Copy = ns.Copy
  local buckets, unspecified = {}, {}
  for _, e in ipairs(entries) do
    local k = keyOf(e)
    if k == nil then
      unspecified[#unspecified + 1] = e
    else
      buckets[k] = buckets[k] or {}
      table.insert(buckets[k], e)
    end
  end
  local groups = {}
  for _, k in ipairs(order(buckets)) do
    table.sort(buckets[k], byTitle)
    groups[#groups + 1] = { header = headerOf(k), key = prefix .. k, items = buckets[k] }
  end
  if #unspecified > 0 then
    table.sort(unspecified, byTitle)
    groups[#groups + 1] = { header = Copy.unspecified, key = prefix .. Catalog.UNSPECIFIED, items = unspecified }
  end
  return groups
end

local function fixedOrder(list)
  return function(buckets)
    local out = {}
    for _, k in ipairs(list) do
      if buckets[k] then out[#out + 1] = k end
    end
    -- Values outside the fixed list (hand-edited data) still appear, sorted.
    local extra = {}
    local known = {}
    for _, k in ipairs(list) do known[k] = true end
    for k in pairs(buckets) do
      if not known[k] then extra[#extra + 1] = k end
    end
    table.sort(extra)
    for _, k in ipairs(extra) do out[#out + 1] = k end
    return out
  end
end

local function sortedOrder(buckets)
  local out = {}
  for k in pairs(buckets) do out[#out + 1] = k end
  table.sort(out, function(a, b)
    if a:lower() ~= b:lower() then return a:lower() < b:lower() end
    return a < b
  end)
  return out
end

-- Splits entries in those that pass the test and the rest, both in the order they had.
local function split(entries, test)
  local yes, no = {}, {}
  for _, e in ipairs(entries) do
    if test(e) then yes[#yes + 1] = e else no[#no + 1] = e end
  end
  return yes, no
end

local function zoneKey(name)
  return trim(tostring(name or "")):lower()
end

-- Any of a story's zones counts, not only the first (04.6 D-12, D-15).
function Catalog.InZone(entry, zone)
  local want = zoneKey(zone)
  if want == "" then return false end
  for _, z in ipairs(entry.zones or {}) do
    if zoneKey(z) == want then return true end
  end
  return false
end

-- Groups filtered entries: first Tonight in the teller's order, then the stories for the zone the teller is in (ctx.zone), then the
-- For-you group (explicit suits match), then the rest. A story in one group is not repeated in a
-- later one, so every entry appears exactly once (D-15, D-16).
function Catalog.Group(entries, groupBy, ctx)
  local Copy = ns.Copy
  ctx = ctx or {}
  local groups = {}
  local rest = entries
  local tonight
  tonight, rest = split(rest, function(e) return e.tonight ~= nil end)
  if #tonight > 0 then
    table.sort(tonight, function(a, b) return a.tonight < b.tonight end)
    groups[1] = { header = Copy.tonight, key = "tonight", items = tonight }
  end
  local here
  here, rest = split(rest, function(e) return Catalog.InZone(e, ctx.zone) end)
  if #here > 0 then
    table.sort(here, byTitle)
    groups[#groups + 1] = { header = Copy.hereFmt:format(clean(ctx.zone)), key = "here", items = here }
  end
  if ctx.race or ctx.faction then
    local mine
    mine, rest = split(rest, function(e) return Catalog.ExplicitMatch(e, ctx) end)
    if #mine > 0 then
      table.sort(mine, byTitle)
      groups[#groups + 1] = {
        header = Copy.forYouFmt:format(clean(ctx.label or ctx.faction or ctx.race)),
        key = "foryou", items = mine,
      }
    end
  end

  local body
  if groupBy == "zone" then
    body = bucketGroups(rest, function(e) return e.zone1 end, sortedOrder, function(k) return k end, "zone:")
  elseif groupBy == "tone" then
    body = bucketGroups(rest, function(e) return e.tone end, fixedOrder(ns.Story.TONES), capitalise, "tone:")
  elseif groupBy == "faction" then
    body = bucketGroups(rest, function(e) return e.faction end, fixedOrder(ns.Story.FACTIONS),
      function(k) return k end, "faction:")
  else
    local own, bundled = {}, {}
    for _, e in ipairs(rest) do
      if e.own then own[#own + 1] = e else bundled[#bundled + 1] = e end
    end
    table.sort(bundled, byTitle)
    body = {
      { header = Copy.groupOwn, key = "own", items = own, hint = #own == 0 and Copy.emptyOwn or nil },
      { header = Copy.groupBundled, key = "bundled", items = bundled },
    }
  end
  for _, g in ipairs(body) do groups[#groups + 1] = g end
  return groups
end

-- A random non-broken entry id, avoiding an immediate repeat when there is a choice (D-17).
function Catalog.Pick(entries, lastId, rng)
  rng = rng or math.random
  local candidates = {}
  for _, e in ipairs(entries) do
    if not e.broken then candidates[#candidates + 1] = e end
  end
  if #candidates > 1 then
    local kept = {}
    for _, e in ipairs(candidates) do
      if e.id ~= lastId then kept[#kept + 1] = e end
    end
    candidates = kept
  end
  if #candidates == 0 then return nil end
  return candidates[rng(#candidates)].id
end

function Catalog.Minutes(lines)
  return math.max(1, math.floor(lines * SECONDS_PER_LINE / 60 + 0.5))
end

function Catalog.LengthText(entry)
  local Copy = ns.Copy
  local lo, hi = entry.min, entry.max
  if not lo and entry.stats then lo, hi = entry.stats.sendable, entry.stats.sendable end
  if not lo then return "" end
  if lo == hi then return Copy.lengthFmt:format(lo, Catalog.Minutes(lo)) end
  return Copy.lengthRangeFmt:format(lo, hi, Catalog.Minutes(lo), Catalog.Minutes(hi))
end
