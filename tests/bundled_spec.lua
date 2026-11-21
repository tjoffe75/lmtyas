local _, ns = ...

LMTYAS_DB = nil
LMTYAS_CharDB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local S = ns.Story
local Voice = ns.Voice

-- Offline review rules for bundled lore stories (D-07, D-09, D-10, CONT-01..03).
-- A bundled lore story has an id starting with "b:" and is not the starter.

local HEADINGS = { "Names", "Places", "Facts", "If asked...", "Sources" }
local WIKI = "https://warcraft.wiki.gg/wiki/"
local MIN_LINES, MAX_LINES = 15, 40
local TITLE_MAX = 52

local function trimmed(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end

local function sendableOf(line)
  return line.kind == "say" or line.kind == "emote"
end

local function checkLore(story)
  local problems = {}
  local function bad(msg) problems[#problems + 1] = msg end

  local ok, verrs = S.Validate(story)
  if not ok then
    for _, e in ipairs(verrs) do bad("validate: " .. e) end
  end
  if type(story.nodes) ~= "table" or type(story.nodes[story.start]) ~= "table" then
    return problems
  end

  -- Shape
  if story.start ~= "main" then bad("start must be 'main'") end
  if type(story.title) ~= "string" or #story.title > TITLE_MAX then
    bad("title over " .. TITLE_MAX .. " bytes")
  end
  for name in pairs(story.nodes) do
    if type(name) == "string" and name ~= name:lower() then
      bad("node name has uppercase: " .. name)
    end
  end

  -- Length per telling (CONT-01)
  local lo, hi = S.PathRange(story)
  if lo < MIN_LINES then bad("shortest telling has " .. lo .. " sendable lines (min " .. MIN_LINES .. ")") end
  if hi > MAX_LINES then bad("longest telling has " .. hi .. " sendable lines (max " .. MAX_LINES .. ")") end

  -- Lines: byte limits, variants, "@" in choices
  local anyVariant = false
  for _, name in ipairs(S.SortedNodeNames(story)) do
    local node = story.nodes[name]
    for i, line in ipairs(node.lines) do
      local where = name .. " line " .. i
      if sendableOf(line) then
        if #line.text > S.MAX_BYTES then bad(where .. ": text over " .. S.MAX_BYTES .. " bytes") end
        if type(line.variants) == "table" then
          for key, v in pairs(line.variants) do
            anyVariant = true
            if type(v) ~= "string" or #v > S.MAX_BYTES then
              bad(where .. ": variant '" .. tostring(key) .. "' over " .. S.MAX_BYTES .. " bytes")
            end
          end
        end
      end
    end
    if type(node.choice) == "table" then
      if type(node.choice.prompt) == "string" and node.choice.prompt:find("@", 1, true) then
        bad(name .. ": choice prompt contains '@'")
      end
      for k, opt in ipairs(node.choice.options or {}) do
        if type(opt.label) == "string" and opt.label:find("@", 1, true) then
          bad(name .. ": choice label " .. k .. " contains '@'")
        end
      end
    end
  end
  if not anyVariant then bad("no line has a race or faction variant") end

  -- Metadata (CONT-02, CONT-03)
  local meta = story.meta
  if type(meta) ~= "table" then
    bad("missing meta")
  else
    if meta.author ~= "tjoffe75" then bad("meta.author must be tjoffe75") end
    if not (meta.tone and S.TONE_SET[meta.tone]) then bad("meta.tone not in Story.TONES") end
    if type(meta.zones) ~= "table" or #meta.zones == 0 then bad("meta.zones missing") end
    if not (meta.faction and S.FACTION_SET[meta.faction]) then bad("meta.faction missing or invalid") end
    if type(meta.summary) ~= "string" or meta.summary == "" then bad("meta.summary missing") end
  end

  -- Background sheet
  local bg = story.background
  if type(bg) ~= "table" or #bg == 0 then
    bad("missing background")
  else
    local order = {}
    for i, sec in ipairs(bg) do
      order[i] = sec.heading
      local text = type(sec.text) == "string" and sec.text or ""
      for ln in (text .. "\n"):gmatch("(.-)\n") do
        if ln == "" or ln ~= trimmed(ln) then
          bad("background '" .. tostring(sec.heading) .. "' has a blank or untrimmed line")
        elseif ln:sub(1, 1) == "@" or ln:sub(1, 2) == "##" then
          bad("background '" .. tostring(sec.heading) .. "' has a line starting with '@' or '##'")
        end
      end
      if sec.heading == "Sources" and not text:find(WIKI, 1, true) then
        bad("Sources has no " .. WIKI .. " URL")
      end
    end
    if table.concat(order, "|") ~= table.concat(HEADINGS, "|") then
      bad("background headings must be exactly Names, Places, Facts, If asked..., Sources in order")
    end
  end

  -- Row count and kinds must not depend on voice (variants never change shape)
  local contexts = { {}, { faction = "Alliance" }, { faction = "Horde" } }
  for _, t in ipairs(Voice.RACES) do
    contexts[#contexts + 1] = { race = t, faction = Voice.RACE_FACTION[t] }
  end
  local pickSets = { {}, { 1 }, { 2 }, { 3 }, { 1, 1 }, { 1, 2 }, { 2, 1 }, { 2, 2 } }
  local mismatch = false
  for _, picks in ipairs(pickSets) do
    local baseRows
    for _, ctx in ipairs(contexts) do
      local rows = S.Walk(story, picks, ctx)
      local sig = {}
      for i, r in ipairs(rows) do sig[i] = r.kind end
      sig = #rows .. ":" .. table.concat(sig, ",")
      if baseRows == nil then
        baseRows = sig
      elseif sig ~= baseRows then
        mismatch = true
      end
    end
  end
  if mismatch then bad("row count or kinds differ between voice contexts") end

  return problems
end

-- ===== Fixtures =====
local function deepCopy(v)
  if type(v) ~= "table" then return v end
  local out = {}
  for k, x in pairs(v) do out[k] = deepCopy(x) end
  return out
end

local function makeGood(count)
  local lines = {}
  for i = 1, count do
    lines[i] = { kind = "say", text = "Line number " .. i .. " of the tale." }
  end
  lines[2].variants = { Dwarf = "A dwarf hears line two.", Horde = "The horde hears line two." }
  lines[3].variants = { Human = "A human hears line three." }
  return {
    id = "x:fixture", schema = 1, rev = 1, title = "Fixture Tale", start = "main",
    meta = {
      author = "tjoffe75", tone = "eerie", zones = { "Duskwood" }, faction = "Alliance",
      summary = "A short fixture tale.",
    },
    background = {
      { heading = "Names", text = "Someone\nSomeone else" },
      { heading = "Places", text = "Somewhere" },
      { heading = "Facts", text = "A fact" },
      { heading = "If asked...", text = "A question? An answer." },
      { heading = "Sources", text = "The page - " .. WIKI .. "Fixture" },
    },
    nodes = { main = { lines = lines } },
  }
end

local function withChange(fn, count)
  local s = makeGood(count or 24)
  fn(s)
  return s
end

local function describe(p) return table.concat(p, "; ") end

local good = makeGood(24)
local gp = checkLore(good)
T.eq(#gp, 0, "good fixture has no problems: " .. describe(gp))

local function expectProblem(label, story)
  local p = checkLore(story)
  T.ok(#p >= 1, "rule fires: " .. label)
end

expectProblem("14 lines", makeGood(14))
expectProblem("41 lines", makeGood(41))
expectProblem("no background", withChange(function(s) s.background = nil end))
expectProblem("headings out of order", withChange(function(s)
  s.background[1], s.background[2] = s.background[2], s.background[1]
end))
expectProblem("missing Sources heading", withChange(function(s) s.background[5] = nil end))
expectProblem("Sources without wiki URL", withChange(function(s)
  s.background[5].text = "Just my own memory"
end))
expectProblem("wrong author", withChange(function(s) s.meta.author = "someone" end))
expectProblem("bad tone", withChange(function(s) s.meta.tone = "spooky" end))
expectProblem("no zones", withChange(function(s) s.meta.zones = nil end))
expectProblem("no faction", withChange(function(s) s.meta.faction = nil end))
expectProblem("no summary", withChange(function(s) s.meta.summary = nil end))
expectProblem("no variant lines", withChange(function(s)
  for _, l in ipairs(s.nodes.main.lines) do l.variants = nil end
end))
expectProblem("say over 255 bytes", withChange(function(s)
  s.nodes.main.lines[5].text = ("x"):rep(256)
end))
expectProblem("variant over 255 bytes", withChange(function(s)
  s.nodes.main.lines[2].variants.Dwarf = ("y"):rep(256)
end))
expectProblem("background line starting with @", withChange(function(s)
  s.background[1].text = "Fine\n@bad"
end))
expectProblem("background line starting with ##", withChange(function(s)
  s.background[2].text = "## bad"
end))
expectProblem("blank background line", withChange(function(s)
  s.background[3].text = "One\n\nTwo"
end))
expectProblem("untrimmed background line", withChange(function(s)
  s.background[3].text = "One \nTwo"
end))
expectProblem("uppercase node name", withChange(function(s)
  s.nodes.Side = { lines = { { kind = "say", text = "Side." } } }
  s.nodes.main.next = "Side"
end))

local function withChoice(label, prompt)
  return withChange(function(s)
    s.nodes.a = { lines = { { kind = "say", text = "Path a." } } }
    s.nodes.b = { lines = { { kind = "say", text = "Path b." } } }
    s.nodes.main.choice = { prompt = prompt, options = { { label = label, target = "a" }, { label = "Other", target = "b" } } }
  end)
end
T.eq(#checkLore(withChoice("Go left", "Which way?")), 0, "choice fixture is clean")
expectProblem("@ in choice label", withChoice("Go @left", "Which way?"))
expectProblem("@ in choice prompt", withChoice("Go left", "Which @way?"))
expectProblem("title over 52 bytes", withChange(function(s) s.title = ("T"):rep(53) end))
expectProblem("start not main", withChange(function(s)
  s.nodes.begin = s.nodes.main
  s.nodes.main = nil
  s.start = "begin"
end))

-- Row count differs between contexts: an oversized variant splits into two rows in one voice only
expectProblem("row count differs between contexts", withChange(function(s)
  s.nodes.main.lines[2].text = "Short."
  s.nodes.main.lines[2].variants.Dwarf = ("word "):rep(60):sub(1, 254) .. "."
  s.nodes.main.lines[2].variants.Human = nil
  s.nodes.main.lines[2].variants.Horde = ("word "):rep(70)
end))
-- The checker deep-copies must not mutate the good fixture
T.eq(#checkLore(deepCopy(good)), 0, "deep copy of good fixture stays clean")

-- ===== Shipped lore stories =====
local ids = {}
for id, story in pairs(ns.Library) do
  if id:sub(1, 2) == "b:" and not (story.meta and story.meta.starter) then
    ids[#ids + 1] = id
  end
end
table.sort(ids)
for _, id in ipairs(ids) do
  local p = checkLore(ns.Library[id])
  T.eq(#p, 0, id .. ": " .. describe(p))
end

-- Content plans raise this to 2, 5, then 8 as stories land.
local EXPECTED_LORE = 8
T.ok(#ids >= EXPECTED_LORE, "lore story count " .. #ids .. " >= " .. EXPECTED_LORE)
if EXPECTED_LORE >= 2 then
  local branching = false
  for _, id in ipairs(ids) do
    for _, node in pairs(ns.Library[id].nodes) do
      if node.choice then branching = true end
    end
  end
  T.ok(branching, "at least one lore story has a choice (CONT-04)")
end

-- ===== Every shipped story registers (WR-01) =====
T.eq(#S.loadFailures, 0, "no shipped story failed to register")
local shipped = 0
for id in pairs(ns.Library) do
  if id:sub(1, 2) == "b:" then shipped = shipped + 1 end
end
T.eq(shipped, 9, "starter plus 8 lore stories registered")

-- A failing story is recorded and surfaced as a broken Library row
T.ok(S.Register({ id = "b:broken", title = "Broken" }) == false, "invalid story refused")
T.eq(#S.loadFailures, 1, "failure recorded")
local brokenRow
for _, e in ipairs(ns.Catalog.Entries({})) do
  if e.id == "b:broken" then brokenRow = e end
end
T.ok(brokenRow ~= nil and brokenRow.broken ~= nil, "broken story listed as needs fixing")
S.loadFailures = {}

return T.failures()
