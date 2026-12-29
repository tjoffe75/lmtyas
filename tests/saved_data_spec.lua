local _, ns = ...

-- Saved data from another version (SC-3): newer data is never written to, older data is
-- upgraded on a copy.
LMTYAS_DB = nil
LMTYAS_CharDB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local DB, P = ns.DB, ns.Player

local function copy(v)
  if type(v) ~= "table" then return v end
  local out = {}
  for k, x in pairs(v) do out[copy(k)] = copy(x) end
  return out
end

local function same(a, b)
  if type(a) ~= "table" or type(b) ~= "table" then return a == b end
  for k, v in pairs(a) do if not same(v, b[k]) then return false end end
  for k in pairs(b) do if a[k] == nil then return false end end
  return true
end

local function login(db, char)
  ns.UI:Hide()
  LMTYAS_DB, LMTYAS_CharDB = db, char
  WowStub.printed, WowStub.errors = {}, {}
  DB:Init()
end

local function story(id, source)
  return { id = id, title = "Tale " .. id, source = source, created = 1, modified = 1, meta = { tone = "spooky", tags = { "a|b", "ok" } } }
end

local function newerAccount()
  return {
    schema = 2, storySeq = 7, seenWelcome = "later", future = { deep = { 1, 2 } },
    ui = { textSize = 14, w = 500, h = 400, point = "CENTER", relPoint = "CENTER", x = 1, y = 2 },
    minimap = { angle = 10 },
    stories = { ["u:1"] = story("u:1", "Hello\nWorld"), ["u:2"] = story("u:2", "One\nTwo") },
  }
end

local function newerChar()
  return { schema = 2, tellAs = 9, positions = { ["u:404"] = { x = 1 }, [5] = {} }, resume = "later", future = { 1 } }
end

-- Everything a session can write.
local function useEverything()
  T.eq(ns.Own.Save("New one", "Hi\nthere"), true, "a new story works in this session")
  T.ok(ns.Own.Save("Changed", "Other\ntext", "u:1"), "a change works in this session")
  T.ok(ns.Own.Delete("u:2"), "a delete works in this session")
  ns.UI:Show()
  ns.UI.frame._scripts.OnDragStop(ns.UI.frame)
  DB.ui.textSize = 20
  ns.LibraryUI.frame._scripts.OnDragStop(ns.LibraryUI.frame)
  ns.Import.frame._scripts.OnDragStop(ns.Import.frame)
  ns.SlashHandlers.minimap()
  P:Load("b:starter")
  P.Next()
  ns.Voice.SetTellAs("Dwarf")
  WowStub.Fire("PLAYER_ENTERING_WORLD", true, false)
  ns.UI:Hide()
end

-- ===== Newer data stays as it was =====
do
  local db, char = newerAccount(), newerChar()
  local db0, char0 = copy(db), copy(char)
  login(db, char)
  T.ok(ns.Library["u:1"] ~= nil, "readable stories are listed")
  T.eq(DB.sessionOnly, true, "marked as session only")
  T.eq(#WowStub.printed, 1, "one message for both tables")
  T.eq(WowStub.printed[1], "lmtyas: saved data is from a newer version of lmtyas. It is left unchanged, and changes you make now are not saved.", "message")
  useEverything()
  T.ok(LMTYAS_DB == db and LMTYAS_CharDB == char, "the saved tables are still the saved ones")
  T.ok(same(db, db0), "account data unchanged")
  T.ok(same(char, char0), "character data unchanged")

  -- the comparison itself must be able to fail
  local changed = copy(db0)
  changed.stories["u:1"].meta.tags[1] = "x"
  T.eq(same(changed, db0), false, "the comparison sees nested changes")
end

-- ===== Only one of the two is newer =====
do
  local char = newerChar()
  local char0 = copy(char)
  login({ schema = 1, seenWelcome = true }, char)
  T.eq(DB.sessionOnly, false, "account data is saved as usual")
  T.eq(#WowStub.printed, 1, "one message")
  T.eq(WowStub.printed[1], "lmtyas: this character's reading positions are from a newer version of lmtyas. They are left unchanged, and changes to them are not saved.", "character message")
  local ok, id = ns.Own.Save("Kept", "Hi")
  P:Load("b:starter")
  P.Next()
  T.ok(ok and LMTYAS_DB.stories[id] ~= nil, "story saved")
  T.ok(same(char, char0), "newer character data unchanged")

  local db = newerAccount()
  local db0 = copy(db)
  login(db, {})
  P:Load("b:starter")
  P.Next()
  T.eq(LMTYAS_CharDB.resume.storyId, "b:starter", "character data is saved as usual")
  T.ok(same(db, db0), "newer account data unchanged")
end

-- ===== The number =====
do
  local positions = { ["b:starter"] = { storyId = "b:starter", fp = 1, index = 2, t = 1 } }
  login({ schema = 1 }, { positions = positions })
  T.eq(LMTYAS_CharDB.schema, 1, "character data gets a number")
  T.ok(LMTYAS_CharDB.positions == positions and positions["b:starter"] ~= nil, "positions kept")
  T.eq(#WowStub.printed, 0, "silent")
  for _, bad in ipairs({ "x", 0, -3, 0 / 0 }) do
    login({ schema = bad, extra = 1 }, { schema = bad, extra = 1 })
    T.eq(LMTYAS_DB.schema, 1, "bad account number replaced")
    T.eq(LMTYAS_CharDB.schema, 1, "bad character number replaced")
    T.ok(LMTYAS_DB.extra == 1 and LMTYAS_CharDB.extra == 1, "data kept")
  end
  login("garbage", 5)
  T.eq(LMTYAS_DB.schema, 1, "garbage account data replaced")
  T.eq(LMTYAS_CharDB.schema, 1, "garbage character data replaced")
end

-- ===== Upgrade =====
do
  local order = {}
  local steps = {
    function(d) order[#order + 1] = 1; d.list[1] = "one" end,
    function(d) order[#order + 1] = 2; d.two = true end,
  }
  local old = { schema = 1, list = { "zero" } }
  old.loop = old
  local new, err = DB.Upgrade(old, 3, steps)
  T.eq(err, nil, "no error")
  T.eq(table.concat(order, ","), "1,2", "steps run in order")
  T.eq(new.schema, 3, "number raised")
  T.ok(new.list[1] == "one" and new.two == true, "steps applied")
  T.ok(old.schema == 1 and old.list[1] == "zero" and old.two == nil, "the original is not touched")
  T.ok(new.loop == new, "a table that holds itself is copied once")
  T.eq(DB.Upgrade({ schema = 1 }, 3, { steps[2] }), nil, "a missing step is an error")

  local schema, stepsWere = DB.SCHEMA, DB.STEPS
  DB.SCHEMA = 3
  DB.STEPS = { account = { function(d) d.one = true end, function(d) d.two = true end }, char = {
    function(d) d.positions = nil end, function() error("boom") end } }
  local db, char = { seenWelcome = true }, { positions = { ["b:starter"] = { t = 1 } }, tellAs = "Orc" }
  local char0 = copy(char)
  login(db, char)
  T.eq(LMTYAS_DB.schema, 3, "account data upgraded")
  T.ok(LMTYAS_DB.one and LMTYAS_DB.two and LMTYAS_DB.seenWelcome, "upgraded account data is the saved one")
  T.eq(DB.sessionOnly, false, "account data is saved")
  T.ok(LMTYAS_CharDB == char and same(char, char0), "failed upgrade: saved table unchanged")
  T.ok(DB.charDb ~= char and DB.charDb.tellAs == "Orc", "failed upgrade: the session runs on a copy")
  T.ok(#WowStub.errors == 1 and WowStub.errors[1]:find("boom", 1, true) ~= nil, "failed upgrade: error reported")
  T.eq(#WowStub.printed, 1, "failed upgrade: one message")
  T.eq(WowStub.printed[1], "lmtyas: saved data could not be updated. It is left unchanged, and changes you make now are not saved.", "failed upgrade: message")
  P.Next()
  T.ok(same(char, char0), "failed upgrade: still unchanged after telling")
  DB.SCHEMA, DB.STEPS = schema, stepsWere
end

-- ===== Reset also clears newer data =====
do
  login(newerAccount(), newerChar())
  StaticPopupDialogs["LMTYAS_RESET"].OnAccept()
  T.eq(LMTYAS_DB, nil, "account data cleared")
  T.eq(LMTYAS_CharDB, nil, "character data cleared")
end

return T.failures()
