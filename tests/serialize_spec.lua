local _, ns = ...

LMTYAS_DB = nil
LMTYAS_CharDB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local P, S, V = ns.Parse, ns.Story, ns.Voice

local function rowsOf(story, picks, ctx)
  local rows = S.Walk(story, picks, ctx)
  local out = {}
  for i, r in ipairs(rows) do
    out[i] = r.kind .. "\t" .. tostring(r.text or r.token)
  end
  return table.concat(out, "\n")
end

local function rebuild(story, ctx)
  local src = P.Serialize(story, ctx)
  local res = P.Run(src)
  return res, src
end

local function bgEq(a, b)
  if (a == nil) ~= (b == nil) then return false end
  if a == nil then return true end
  if #a ~= #b then return false end
  for i = 1, #a do
    if a[i].heading ~= b[i].heading or a[i].text ~= b[i].text then return false end
  end
  return true
end

-- Contexts: base, factions, every race
local ctxs = { { name = "base", ctx = nil }, { name = "Alliance", ctx = { faction = "Alliance" } },
  { name = "Horde", ctx = { faction = "Horde" } } }
for _, t in ipairs(V.RACES) do
  ctxs[#ctxs + 1] = { name = t, ctx = { race = t, faction = V.RACE_FACTION[t] } }
end
local picksList = { {}, { 1 }, { 2 }, { 1, 1 }, { 2, 1 } }

-- b:starter basics
do
  local st = ns.Library["b:starter"]
  local res = rebuild(st, nil)
  T.eq(#res.errors, 0, "starter serializes without errors")
  local nodes = res.nodes
  T.eq(#nodes.main.lines, #st.nodes.main.lines, "starter main line count")
  for i, l in ipairs(st.nodes.main.lines) do
    local r = nodes.main.lines[i]
    T.ok(r.kind == l.kind and r.text == l.text and r.token == l.token, "starter main line " .. i)
  end
  T.ok(bgEq(res.background, st.background), "starter background equal")
end

-- Every registered non-own story x every voice
local checked = 0
local ids = {}
for id in pairs(ns.Library) do
  if not ns.Own.IsOwnId(id) then ids[#ids + 1] = id end
end
table.sort(ids)
for _, id in ipairs(ids) do
  local story = ns.Library[id]
  for _, c in ipairs(ctxs) do
    local res, src = rebuild(story, c.ctx)
    local label = id .. " / " .. c.name
    T.eq(#res.errors, 0, label .. ": 0 errors")
    T.ok(#src <= S.MAX_SOURCE_BYTES, label .. ": within source limit")
    local rebuilt = { start = "main", nodes = res.nodes, background = res.background }
    T.ok(bgEq(res.background, story.background), label .. ": background")
    for _, picks in ipairs(picksList) do
      T.eq(rowsOf(rebuilt, picks, nil), rowsOf(story, picks, c.ctx), label .. ": rows picks " .. table.concat(picks, ","))
      checked = checked + 1
    end
  end
end
T.ok(checked > 0, "round trip covered stories")

-- Variant freezing
do
  local fx = {
    id = "t:var", schema = 1, rev = 1, title = "V", start = "main",
    nodes = { main = { lines = {
      { kind = "say", text = "base", variants = { Dwarf = "d", Horde = "h" } },
      { kind = "emote", text = "waves", variants = { Dwarf = "dwaves" } },
    } } },
  }
  local _, a = rebuild(fx, { race = "Dwarf", faction = "Alliance" })
  T.ok(a:find("d\n", 1, true) and a:find("/e dwaves", 1, true), "dwarf variant frozen")
  local _, b = rebuild(fx, { race = "Orc", faction = "Horde" })
  T.ok(b:find("h\n", 1, true) and b:find("/e waves", 1, true), "horde variant frozen")
  local _, c = rebuild(fx, nil)
  T.ok(c:find("base\n", 1, true), "base without ctx")
  for _, s in ipairs({ a, b, c }) do
    T.ok(not s:find("variants") and not s:find("[", 1, true), "no variant syntax in output")
  end
end

-- Adversarial fixture
do
  local says = { "/slash", "*star*", "*open", "#hash", "@at", "?ask", "->arrow", "say: inner", "SAY: upper", "-dash" }
  local lines = {}
  for _, t in ipairs(says) do lines[#lines + 1] = { kind = "say", text = t } end
  lines[#lines + 1] = { kind = "emote", text = ",smiles" }
  lines[#lines + 1] = { kind = "emote", text = "*odd*" }
  lines[#lines + 1] = { kind = "note", text = "a note" }
  lines[#lines + 1] = { kind = "anim", token = "BOW" }
  local fx = {
    id = "t:adv", schema = 1, rev = 1, title = "Adv", start = "main",
    nodes = {
      main = { lines = lines, choice = { prompt = "Pick?", options = {
        { label = "Again", target = "main" }, { label = "Chain", target = "a" } } } },
      a = { lines = { { kind = "say", text = "in a" } }, next = "b" },
      b = { lines = { { kind = "say", text = "in b" } }, next = "c" },
      c = { lines = { { kind = "say", text = "in c" } } },
    },
  }
  local res, src = rebuild(fx, nil)
  T.eq(#res.errors, 0, "adversarial parses")
  local got = res.nodes.main.lines
  for i, l in ipairs(lines) do
    T.ok(got[i] and got[i].kind == l.kind and got[i].text == l.text and got[i].token == l.token, "adversarial line " .. i)
  end
  local rebuilt = { start = "main", nodes = res.nodes }
  for _, p in ipairs({ {}, { 1 }, { 2 }, { 1, 2 }, { 2 } }) do
    T.eq(rowsOf(rebuilt, p), rowsOf(fx, p), "adversarial walk " .. table.concat(p, ","))
  end
  T.ok(src:sub(1, 1) ~= "@", "main has no header")
  local a1 = src:find("@a\n", 1, true)
  local b1 = src:find("@b\n", 1, true)
  local c1 = src:find("@c\n", 1, true)
  T.ok(a1 and b1 and c1 and a1 < b1 and b1 < c1, "sections in sorted order")

  local only = { id = "t:only", schema = 1, rev = 1, title = "O", start = "main", nodes = {
    main = { lines = {}, choice = { prompt = "Go?", options = {
      { label = "x", target = "e" }, { label = "y", target = "e" } } } },
    e = { lines = { { kind = "say", text = "end" } } } } }
  local r2 = rebuild(only, nil)
  T.eq(#r2.errors, 0, "empty main with choice parses")

  local bg = { id = "t:bg", schema = 1, rev = 1, title = "B", start = "main",
    nodes = { main = { lines = { { kind = "say", text = "x" } } } },
    background = { { heading = "Sources", text = "one\ntwo" }, { heading = "More", text = "three" } } }
  local r3, s3 = rebuild(bg, nil)
  T.ok(bgEq(r3.background, bg.background), "background round trip")
  T.ok(s3:find("@background", 1, true) ~= nil and s3:find("@background", 1, true) > s3:find("x", 1, true), "background last")
end

return T.failures()
