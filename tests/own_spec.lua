local _, ns = ...

LMTYAS_DB = nil
LMTYAS_CharDB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local O, S = ns.Own, ns.Story

local function listHas(id)
  for _, e in ipairs(O.List()) do
    if e.id == id then return e end
  end
  return nil
end
local function has(list, needle)
  for _, e in ipairs(list) do if e:find(needle, 1, true) then return true end end
  return false
end

-- Fresh DB
T.eq(type(ns.DB.stories), "table", "stories table exists")
T.ok(ns.DB.stories == LMTYAS_DB.stories, "stories attached to LMTYAS_DB")
T.eq(LMTYAS_DB.storySeq, 0, "storySeq starts at 0")

-- Save
local changed = {}
ns.Events:On("LIBRARY_CHANGED", function(id) changed[#changed + 1] = id or "nil" end)
local ok, id = O.Save("Fox Tale", "Hello\n/bow")
T.eq(ok, true, "first save ok")
T.eq(id, "u:1", "first id")
local rec = LMTYAS_DB.stories["u:1"]
T.eq(rec.title, "Fox Tale", "record title")
T.eq(rec.source, "Hello\n/bow", "record source")
T.eq(type(rec.created), "number", "record created")
T.eq(type(rec.modified), "number", "record modified")
T.eq(rec.id, "u:1", "record id")
T.ok(ns.Library["u:1"] ~= nil, "registered in library")
T.eq(ns.Library["u:1"].meta.own, true, "meta.own")
T.eq(changed[#changed], "u:1", "LIBRARY_CHANGED fired with id")
T.eq(O.Get("u:1"), rec, "Get returns record")
T.eq(O.Get("b:starter"), nil, "Get refuses bundled id")

-- Second save, replace
local _, id2 = O.Save("Other", "Hi")
T.eq(id2, "u:2", "second id")
local created = rec.created
local oldMod = rec.modified
local ok3, id3 = O.Save("Fox Tale Two", "Changed\n/bow", "u:1")
T.eq(ok3, true, "replace ok")
T.eq(id3, "u:1", "replace keeps id")
T.eq(LMTYAS_DB.stories["u:1"].created, created, "replace keeps created")
T.eq(LMTYAS_DB.stories["u:1"].title, "Fox Tale Two", "replace updates title")
T.eq(LMTYAS_DB.stories["u:1"].source, "Changed\n/bow", "replace updates source")
T.ok(LMTYAS_DB.stories["u:1"].modified > oldMod, "replace bumps modified")
T.eq(ns.Library["u:1"].title, "Fox Tale Two", "library story updated")
O.Save("Fox Tale", "Hello\n/bow", "u:1")

-- Title rules
local f1, e1 = O.Save("", "Hi")
T.eq(f1, false, "empty title refused")
T.ok(has(e1, "title"), "empty title message")
T.eq((O.Save("   ", "Hi")), false, "blank title refused")
T.eq((O.Save(string.rep("t", S.TITLE_MAX + 1), "Hi")), false, "long title refused")
local _, pid = O.Save("Pi|pe", "Hi")
T.eq(LMTYAS_DB.stories[pid].title, "Pipe", "pipe stripped from title")
O.Delete(pid)

-- Parse errors store nothing
local before = LMTYAS_DB.storySeq
local f2, e2 = O.Save("Bad", "/dance")
T.eq(f2, false, "parse error refused")
T.ok(type(e2) == "table" and #e2 > 0, "errors list returned")
T.ok(has(e2, "/dance"), "error mentions the problem")
T.eq(LMTYAS_DB.storySeq, before, "failed save does not consume an id")

-- Delete
T.eq(O.Delete("b:starter"), false, "cannot delete bundled")
T.ok(ns.Library["b:starter"] ~= nil, "bundled still there")
T.eq(O.Delete("u:2"), true, "delete own")
T.eq(LMTYAS_DB.stories["u:2"], nil, "record removed")
T.eq(ns.Library["u:2"], nil, "library entry removed")
T.eq(O.Delete("u:2"), false, "second delete false")

-- FindByTitle / UniqueTitle
T.eq(O.FindByTitle("  fox tale "), "u:1", "FindByTitle case-insensitive trimmed")
T.eq(O.FindByTitle("nothing"), nil, "FindByTitle none")
T.eq(O.UniqueTitle("Fox Tale"), "Fox Tale (2)", "UniqueTitle (2)")
O.Save("Fox Tale (2)", "Hi")
T.eq(O.UniqueTitle("Fox Tale"), "Fox Tale (3)", "UniqueTitle (3)")
T.eq(O.UniqueTitle("Brand New"), "Brand New", "UniqueTitle free title unchanged")
T.ok(#O.UniqueTitle(string.rep("x", S.TITLE_MAX)) <= S.TITLE_MAX, "UniqueTitle fits cap")

-- List order
do
  local l = O.List()
  T.ok(#l >= 2, "list has entries")
  for i = 2, #l do T.ok(l[i - 1].modified >= l[i].modified, "list sorted by modified desc") end
end

-- Reload: resume returns to an own story
do
  local fp = S.GraphFingerprint(ns.Library["u:1"])
  LMTYAS_CharDB = { resume = { storyId = "u:1", fp = fp, index = 2, kind = "anim", token = "BOW" } }
  ns.Library["u:1"] = nil
  ns.DB:Init()
  T.ok(ns.Library["u:1"] ~= nil, "own story re-registered at login")
  T.eq(ns.Player:State().storyId, "u:1", "resume lands on own story")
end

-- Caps
do
  local saved = O.MAX_STORIES
  O.MAX_STORIES = 3
  local n = 0
  for _ in pairs(LMTYAS_DB.stories) do n = n + 1 end
  O.MAX_STORIES = n
  local f, e = O.Save("Over", "Hi")
  T.eq(f, false, "max stories refused")
  T.ok(has(e, "You have"), "max stories message")
  local rf = O.Save("Fox Tale", "Replaced\n/bow", "u:1")
  T.eq(rf, true, "replace allowed at the cap")
  O.MAX_STORIES = saved
end

-- Garbage shapes
do
  LMTYAS_DB.stories = "x"
  ns.DB:Init()
  T.eq(type(ns.DB.stories), "table", "garbage stories replaced")
  T.ok(LMTYAS_DB.stories == ns.DB.stories, "replacement attached")

  LMTYAS_DB.stories = {
    ["u:5"] = "notatable",
    ["u:6"] = { id = "u:7", title = "Mismatch", source = "Hi", created = 1, modified = 1 },
    ["u:8"] = { id = "u:8", title = "NumSource", source = 42, created = 1, modified = 1 },
    ["u:9"] = { id = "u:9", title = "Huge", source = string.rep("a", S.MAX_SOURCE_BYTES + 1), created = 1, modified = 1 },
    ["foo"] = { id = "foo", title = "BadKey", source = "Hi", created = 1, modified = 1 },
    ["u:10"] = { id = "u:10", title = "Broken", source = "/dance", created = 1, modified = 2 },
    ["u:11"] = { id = "u:11", title = "Fine", source = "Hello\n/bow", created = 1, modified = 3 },
  }
  LMTYAS_DB.storySeq = "nope"
  ns.DB:Init()
  T.eq(LMTYAS_DB.storySeq, 0, "bad storySeq reset")
  T.eq(ns.Library["u:5"], nil, "non-table record skipped")
  T.eq(ns.Library["u:6"], nil, "mismatched id skipped")
  T.eq(ns.Library["u:8"], nil, "non-string source skipped")
  T.eq(ns.Library["u:9"], nil, "oversized source skipped")
  T.eq(ns.Library["foo"], nil, "bad key skipped")
  T.ok(ns.Library["u:11"] ~= nil, "good record registered")
  T.eq(ns.Library["u:10"], nil, "broken record not registered")
  T.ok(LMTYAS_DB.stories["u:10"] ~= nil, "broken record kept in saved data")
  local e = listHas("u:10")
  T.ok(e ~= nil and e.broken ~= nil, "broken record listed with message")
  T.eq(listHas("u:5"), nil, "garbage not listed")
  T.ok(listHas("u:11") ~= nil and listHas("u:11").broken == nil, "good record listed without broken")

  -- id allocation skips existing ids
  LMTYAS_DB.storySeq = 9
  local _, nid = O.Save("Next", "Hi")
  T.eq(nid, "u:12", "allocation skips ids already taken")
  LMTYAS_DB.storySeq = -4
  ns.DB:Init()
  T.eq(LMTYAS_DB.storySeq, 0, "negative storySeq reset")
end

return T.failures()
