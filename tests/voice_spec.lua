local _, ns = ...

LMTYAS_DB = nil
LMTYAS_CharDB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local V, S, P = ns.Voice, ns.Story, ns.Player
local state = WowStub.state

-- ===== Resolve =====
local line = { kind = "say", text = "base", variants = { Dwarf = "d", Alliance = "a", Horde = "h" } }
T.eq(V.Resolve(line, { race = "Dwarf", faction = "Alliance" }), "d", "race variant wins")
T.eq(V.Resolve(line, { race = "Human", faction = "Alliance" }), "a", "faction variant")
T.eq(V.Resolve(line, { race = "Orc", faction = "Horde" }), "h", "horde variant")
T.eq(V.Resolve(line, { race = "Gnome" }), "base", "no faction falls back to base")
T.eq(V.Resolve(line, nil), "base", "nil ctx is base")
T.eq(V.Resolve(line, {}), "base", "neutral ctx is base")
T.eq(V.Resolve({ kind = "say", text = "base", variants = 5 }, { race = "Dwarf" }), "base", "non-table variants")
T.eq(V.Resolve({ kind = "say", text = "plain" }, { race = "Dwarf" }), "plain", "no variants")

-- ===== Keys =====
T.ok(V.IsVariantKey("Tauren") and V.IsVariantKey("Horde") and V.IsVariantKey("Alliance"), "variant keys")
T.ok(not V.IsVariantKey("Murloc") and not V.IsVariantKey("Neutral") and not V.IsVariantKey(7), "bad variant keys")
T.eq(V.RACE_NAMES.NightElf, "Night Elf", "night elf name")
T.eq(V.RACE_NAMES.Scourge, "Undead", "undead name")

-- ===== Context =====
state.race, state.raceName, state.faction = "Tauren", "Tauren", "Horde"
LMTYAS_CharDB.tellAs = "auto"
local c = V.Context()
T.eq(c.mode, "auto", "auto mode")
T.eq(c.race, "Tauren", "auto race")
T.eq(c.faction, "Horde", "auto faction")
T.eq(c.label, "Tauren", "auto label")
LMTYAS_CharDB.tellAs = "Dwarf"
c = V.Context()
T.eq(c.race, "Dwarf", "race mode race")
T.eq(c.faction, "Alliance", "race mode faction")
T.eq(c.label, "Dwarf", "race mode label")
LMTYAS_CharDB.tellAs = "Skyborne"
c = V.Context()
T.eq(c.faction, "Horde", "skyborne takes own faction")
LMTYAS_CharDB.tellAs = "neutral"
c = V.Context()
T.eq(c.race, nil, "neutral no race")
T.eq(c.faction, nil, "neutral no faction")
T.eq(c.label, nil, "neutral no label")
LMTYAS_CharDB.tellAs = "Murloc"
T.eq(V.Context().mode, "auto", "unknown tellAs is auto")
T.eq(V.GetTellAs(), "auto", "GetTellAs falls back")
LMTYAS_CharDB.tellAs = 42
T.eq(V.GetTellAs(), "auto", "numeric tellAs falls back")
LMTYAS_CharDB.tellAs = "auto"
state.race, state.raceName = nil, nil
c = V.Context()
T.eq(c.race, nil, "auto no race")
T.eq(c.faction, "Horde", "auto faction from stub")
state.race, state.raceName, state.faction = nil, nil, nil

-- ===== Suits and options =====
local suits, unknown = V.ParseSuits("human, Night Elf, HORDE, human, Murloc")
T.eq(#suits, 3, "three suits")
T.eq(suits[1], "Human", "suit 1")
T.eq(suits[2], "NightElf", "suit 2")
T.eq(suits[3], "Horde", "suit 3")
T.eq(unknown[1], "Murloc", "unknown suit")
T.eq(V.FormatSuits({ "Human", "Alliance", "NightElf" }), "Human, Alliance, Night Elf", "format suits")
local opts = V.TellAsOptions()
T.eq(opts[1].value, "auto", "first option auto")
T.eq(opts[#opts].value, "neutral", "last option neutral")
T.eq(#opts, #V.RACES + 2, "option count")

-- ===== Validate variants =====
local function fixture(extraLine)
  local lines = {
    { kind = "say", text = "base one", variants = { Dwarf = "dwarf one" } },
    { kind = "say", text = "base two", variants = { Alliance = "ally two" } },
    { kind = "emote", text = "base three", variants = { Horde = "horde three" } },
    { kind = "say", text = "plain four" },
    { kind = "say", text = "plain five" },
  }
  if extraLine then lines[#lines + 1] = extraLine end
  return {
    id = "b:voicefix", schema = 1, rev = 1, title = "Voice fixture", start = "main",
    nodes = {
      main = { lines = lines, choice = { prompt = "Which way?", options = {
        { label = "Left", target = "left" }, { label = "Right", target = "right" } } } },
      left = { lines = { { kind = "say", text = "left base", variants = { Orc = "left orc" } } } },
      right = { lines = { { kind = "say", text = "right one" }, { kind = "say", text = "right two" } } },
    },
  }
end
T.ok(S.Validate(fixture()), "fixture valid")
local function bad(l)
  local s = fixture()
  s.nodes.main.lines[1] = l
  local ok = S.Validate(s)
  return ok
end
T.ok(not bad({ kind = "anim", token = "BOW", variants = { Dwarf = "x" } }), "variants on anim")
T.ok(not bad({ kind = "note", text = "n", variants = { Dwarf = "x" } }), "variants on note")
T.ok(not bad({ kind = "say", text = "b", variants = "x" }), "variants not table")
T.ok(not bad({ kind = "say", text = "b", variants = { Murloc = "x" } }), "unknown key")
T.ok(not bad({ kind = "say", text = "b", variants = { Dwarf = "" } }), "empty variant")
T.ok(not bad({ kind = "say", text = "b", variants = { Dwarf = "a|b" } }), "pipe variant")
T.ok(not bad({ kind = "say", text = "b", variants = { Dwarf = "a\1b" } }), "control variant")
T.ok(not bad({ kind = "say", text = "b", variants = { Dwarf = ("x"):rep(256) } }), "long variant")
T.ok(bad({ kind = "say", text = "b", variants = { Dwarf = ("x"):rep(255) } }), "255 byte variant ok")

-- ===== Row-count invariant and fingerprint =====
local story = fixture()
local function shape(rows)
  local k = {}
  for i, r in ipairs(rows) do k[i] = r.kind end
  return #rows, table.concat(k, ",")
end
local ctxs = { {}, { faction = "Alliance" }, { faction = "Horde" } }
for _, r in ipairs(V.RACES) do ctxs[#ctxs + 1] = { race = r, faction = V.RACE_FACTION[r] } end
for _, picks in ipairs({ {}, { 1 }, { 2 } }) do
  local n0, k0 = shape((S.Walk(story, picks, nil)))
  for i, ctx in ipairs(ctxs) do
    local n, k = shape((S.Walk(story, picks, ctx)))
    T.eq(n, n0, "row count invariant #" .. i .. "/" .. #picks)
    T.eq(k, k0, "row kinds invariant #" .. i .. "/" .. #picks)
  end
end
local plain = fixture()
for _, node in pairs(plain.nodes) do
  for _, l in ipairs(node.lines) do l.variants = nil end
end
T.eq(S.GraphFingerprint(story), S.GraphFingerprint(plain), "fingerprint ignores variants")

-- ===== Player: load, Tell as reload, defer, resume across voices =====
T.ok(S.Register(fixture()), "fixture registered")
local function text(i) return P.State().rows[i].text end

LMTYAS_CharDB = {}
state.race, state.raceName, state.faction = "Dwarf", "Dwarf", "Alliance"
ns.DB:Init()
T.eq(LMTYAS_CharDB.tellAs, "auto", "default tellAs")
P:Load("b:voicefix")
T.eq(text(1), "dwarf one", "dwarf variant shown")
T.eq(text(2), "ally two", "alliance variant shown")
T.eq(V.SetTellAs("Orc"), "reloaded", "reloaded when not mid-story")
T.eq(text(1), "base one", "orc has no variant one")
T.eq(text(2), "base two", "orc faction row two is base for Horde")
T.eq(text(3), "horde three", "horde variant shown")
T.eq(V.SetTellAs("Murloc"), "invalid", "invalid tellAs")
T.eq(LMTYAS_CharDB.tellAs, "Orc", "invalid left value alone")

local r1 = P.Next()
local r2 = P.Next()
T.ok(r1.ok and r2.ok, "two lines sent")
T.ok(P.IsMidStory(), "mid-story")
T.eq(V.SetTellAs("neutral"), "deferred", "deferred mid-story")
T.eq(LMTYAS_CharDB.tellAs, "neutral", "deferred value stored")
T.eq(text(3), "horde three", "visible text unchanged mid-story")
P:Load("b:voicefix")
T.eq(text(3), "base three", "next load uses new voice")

-- Resume across voices
LMTYAS_CharDB.tellAs = "Dwarf"
P:Load("b:voicefix")
for _ = 1, 3 do T.ok(P.Next().ok, "send as dwarf") end
local idx = P.State().index
LMTYAS_CharDB.tellAs = "Orc"
ns.DB:Init()
T.eq(P.State().storyId, "b:voicefix", "resumed fixture")
T.eq(P.State().index, idx, "same row index under another voice")

-- DB init validation
LMTYAS_CharDB = { tellAs = 42 }
ns.DB:Init()
T.eq(LMTYAS_CharDB.tellAs, "auto", "numeric tellAs reset")
LMTYAS_CharDB = { tellAs = "Dwarf" }
ns.DB:Init()
T.eq(LMTYAS_CharDB.tellAs, "Dwarf", "valid tellAs kept")
state.race, state.raceName, state.faction = nil, nil, nil

-- ===== Validate: variant row count must match base (CR-01) =====
do
  local function mk(body, variants)
    return { id = "b:rowcount", schema = 1, rev = 1, title = "Row count", start = "main", nodes = { main = {
      lines = { { kind = "say", text = body, variants = variants } } } } }
  end
  T.ok(S.Validate(mk("Short.", { Dwarf = "Also short." })), "same row count accepted")
  local ok, errs = S.Validate(mk(("word "):rep(70), { Dwarf = "Short variant." }))
  T.ok(ok == false, "short variant of an oversized base rejected")
  T.ok(errs[1] and errs[1]:find("different number of rows", 1, true), "row count error reported")
end

-- The check runs for every base text, whatever it starts with (SC-1).
do
  local function rowErrors(body)
    local _, errs = S.Validate({ id = "b:rowcount", schema = 1, rev = 1, title = "Row count", start = "main", nodes = { main = {
      lines = { { kind = "say", text = body, variants = { Dwarf = "Short variant." } } } } } })
    local n = 0
    for _, e in ipairs(errs or {}) do
      if e:find("different number of rows", 1, true) then n = n + 1 end
    end
    return n, errs
  end
  local missed = {}
  for b = 32, 126 do
    local ch = string.char(b)
    if ch ~= "|" and rowErrors(ch .. ("word "):rep(70)) ~= 1 then missed[#missed + 1] = ch end
  end
  T.eq(table.concat(missed), "", "row count checked for every first character")
  T.eq(rowErrors(("Wolves "):rep(50)), 1, "row count checked for a text full of capital W")
  for _, badByte in ipairs({ "|", "\1", "\31", "\127" }) do
    local n, errs = rowErrors(badByte .. ("word "):rep(70))
    T.eq(n, 0, "no row count error on top of a bad byte")
    T.eq(#errs, 1, "one error for a bad byte")
  end
end
