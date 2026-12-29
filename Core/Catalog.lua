local _, ns = ...

-- Library catalog: pure entry building, search, filters, grouping, suits and Pick for me.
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

-- Everything a story can be found by: its words, and what its page says about it.
local function searchText(story)
  local out = {}
  local function add(v)
    if type(v) == "string" then
      out[#out + 1] = v
    elseif type(v) == "table" then
      for _, x in ipairs(v) do add(x) end
    end
  end
  for _, node in pairs(type(story.nodes) == "table" and story.nodes or {}) do
    for _, line in ipairs(type(node.lines) == "table" and node.lines or {}) do add(line.text) end
    if type(node.choice) == "table" then
      add(node.choice.prompt)
      for _, o in ipairs(node.choice.options or {}) do add(o.label) end
    end
  end
  return table.concat(out, " "):lower()
end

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
    starter = m.starter == true,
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

-- Marks the entries with the teller's own lists. Hidden stories are left out unless withHidden.
local function marked(entries, withHidden)
  local out = {}
  for _, e in ipairs(entries) do
    e.hidden = ns.Lists.IsHidden(e.id)
    e.favourite = ns.Lists.IsFavourite(e.id)
    local place, item = ns.Lists.PlaceInTonight(e.id)
    e.tonight, e.told = place, item ~= nil and item.told == true
    if withHidden or not e.hidden then out[#out + 1] = e end
  end
  return out
end

-- Own stories in Own.List order (broken ones included), then every other library id.
function Catalog.Entries(ctx, withHidden)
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
  -- Shipped stories that failed validation stay visible as "needs fixing" rows.
  for _, f in ipairs(ns.Story.loadFailures or {}) do
    if not ns.Library[f.id] and not ownIds[f.id] then
      out[#out + 1] = {
        id = f.id, title = clean(f.id), own = false, broken = clean(f.errors and f.errors[1] or "?"),
        zones = {}, tags = {}, suits = {}, explicitSuits = false, sources = 0,
      }
    end
  end
  return marked(out, withHidden)
end

local function hasValue(list, v)
  for _, x in ipairs(list) do
    if x == v then return true end
  end
  return false
end

-- Explicit suits must name the teller's race or faction; no explicit suits suits everyone.
function Catalog.Suits(entry, ctx)
  if not entry.explicitSuits then return true end
  ctx = ctx or {}
  return (ctx.race ~= nil and hasValue(entry.suits, ctx.race))
    or (ctx.faction ~= nil and hasValue(entry.suits, ctx.faction))
end

local trim = ns.Util.Trim

local LONG_WORD = 4 -- shorter words are in almost every story, so they are not looked for in its lines

-- Every word must be found: in the title, tags, places, mood, side, author or summary, or in the lines.
local function matchesWords(e, words)
  if #words == 0 then return true end
  local about = table.concat({ e.title or "", table.concat(e.tags or {}, " "), table.concat(e.zones or {}, " "),
    e.tone or "", e.faction or "", e.author or "", e.summary or "" }, " "):lower()
  local story, text = ns.Library[e.id], nil
  for _, word in ipairs(words) do
    if not about:find(word, 1, true) then
      if #word < LONG_WORD or type(story) ~= "table" or e.broken then return false end
      if not text then
        local f = figuresOf(story)
        f.text = f.text or searchText(story)
        text = f.text
      end
      if not text:find(word, 1, true) then return false end
    end
  end
  return true
end

local function matchesChoice(want, value)
  if want == nil then return true end
  if want == Catalog.UNSPECIFIED then return value == nil end
  return value == want
end

function Catalog.Filter(entries, state, ctx)
  state = state or {}
  local words = {}
  for word in trim(tostring(state.q or "")):sub(1, QUERY_MAX):lower():gmatch("%S+") do words[#words + 1] = word end
  local out = {}
  for _, e in ipairs(entries) do
    local ok = matchesWords(e, words)
    if ok and state.zone ~= nil then
      if state.zone == Catalog.UNSPECIFIED then
        ok = #(e.zones or {}) == 0
      else
        ok = hasValue(e.zones or {}, state.zone)
      end
    end
    if ok then ok = matchesChoice(state.tone, e.tone) end
    if ok then ok = matchesChoice(state.faction, e.faction) end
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

local function zoneKey(name)
  return trim(tostring(name or "")):lower()
end

-- Any of a story's zones counts, not only the first.
function Catalog.InZone(entry, zone)
  local want = zoneKey(zone)
  if want == "" then return false end
  for _, z in ipairs(entry.zones or {}) do
    if zoneKey(z) == want then return true end
  end
  return false
end

-- The Library's tabs, in order. test(entry, ctx) says which stories a tab holds.
Catalog.TABS = {
  { key = "all", test = function() return true end },
  { key = "nearby", test = function(e, ctx) return Catalog.InZone(e, ctx.zone) end },
  { key = "tonight", test = function(e) return e.tonight ~= nil end },
  { key = "favourites", test = function(e) return e.favourite == true end },
  { key = "own", test = function(e) return e.own == true end },
}

function Catalog.InTab(entries, key, ctx)
  local out = {}
  for _, tab in ipairs(Catalog.TABS) do
    if tab.key == key then
      for _, e in ipairs(entries) do
        if tab.test(e, ctx or {}) then out[#out + 1] = e end
      end
    end
  end
  return out
end

-- Orders the stories of a tab in groups. Tonight keeps the teller's order whatever groupBy says.
-- Without groupBy there is one group with no header: by title, or newest first for own stories.
-- Every entry appears exactly once.
function Catalog.Group(entries, groupBy, tab)
  if tab ~= "tonight" then
    if groupBy == "zone" then
      return bucketGroups(entries, function(e) return e.zone1 end, sortedOrder, function(k) return k end, "zone:")
    elseif groupBy == "tone" then
      return bucketGroups(entries, function(e) return e.tone end, fixedOrder(ns.Story.TONES), capitalise, "tone:")
    elseif groupBy == "faction" then
      return bucketGroups(entries, function(e) return e.faction end, fixedOrder(ns.Story.FACTIONS),
        function(k) return k end, "faction:")
    end
  end
  local items = {}
  for i, e in ipairs(entries) do items[i] = e end
  if tab == "tonight" then
    table.sort(items, function(a, b) return a.tonight < b.tonight end)
  elseif tab ~= "own" then
    table.sort(items, byTitle)
  end
  return { { items = items } }
end

-- Can Pick for me choose it?
function Catalog.Pickable(entry)
  return not entry.broken and not entry.hidden
end

-- A random entry id, avoiding an immediate repeat when there is a choice.
function Catalog.Pick(entries, lastId, rng)
  rng = rng or math.random
  local candidates = {}
  for _, e in ipairs(entries) do
    if Catalog.Pickable(e) then candidates[#candidates + 1] = e end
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

-- The minutes of the longest way through, for a row: "7 min".
function Catalog.MinutesText(entry)
  local lines = entry.max or (entry.stats and entry.stats.sendable)
  return lines and ns.Copy.minutesFmt:format(Catalog.Minutes(lines)) or ""
end

-- Minutes and lines, or with ranges when the story branches.
function Catalog.LengthText(entry)
  local Copy = ns.Copy
  local lo, hi = entry.min, entry.max
  if not lo and entry.stats then lo, hi = entry.stats.sendable, entry.stats.sendable end
  if not lo then return "" end
  if lo == hi then return Copy.lengthFmt:format(Catalog.Minutes(lo), lo) end
  local a, b = Catalog.Minutes(lo), Catalog.Minutes(hi)
  return Copy.lengthRangeFmt:format(a == b and tostring(a) or a .. "-" .. b, lo, hi)
end
