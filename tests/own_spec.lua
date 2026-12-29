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
local f2, e2 = O.Save("Bad", "/moonwalk")
T.eq(f2, false, "parse error refused")
T.ok(type(e2) == "table" and #e2 > 0, "errors list returned")
T.ok(has(e2, "/moonwalk"), "error mentions the problem")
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
    ["u:10"] = { id = "u:10", title = "Broken", source = "/moonwalk", created = 1, modified = 2 },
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

-- ===== Metadata (D-13) and Duplicate (D-21, D-23) =====
do
  -- old record without meta
  LMTYAS_DB.stories = { ["u:1"] = { id = "u:1", title = "Old", source = "Hi", created = 1, modified = 1 } }
  LMTYAS_DB.storySeq = 1
  ns.DB:Init()
  local m = ns.Library["u:1"].meta
  T.eq(m.own, true, "old record own flag")
  T.ok(m.zones == nil and m.tone == nil and m.faction == nil and m.tags == nil and m.suits == nil, "old record has no metadata")

  local okm, mid = O.Save("Fox", "Hello", nil, { zones = { "Elwynn Forest" }, tone = "humorous", faction = "Alliance", suits = { "Human" }, tags = { "fox" } })
  T.eq(okm, true, "save with meta")
  local rm = LMTYAS_DB.stories[mid].meta
  T.eq(rm.zones[1], "Elwynn Forest", "record zones")
  T.eq(rm.tone, "humorous", "record tone")
  T.eq(rm.faction, "Alliance", "record faction")
  T.eq(rm.suits[1], "Human", "record suits")
  T.eq(rm.tags[1], "fox", "record tags")
  local lm = ns.Library[mid].meta
  T.ok(lm.own == true and lm.tone == "humorous" and lm.faction == "Alliance" and lm.zones[1] == "Elwynn Forest", "library meta has own plus fields")

  -- replace
  O.Save("Fox", "Hello 2", mid, { tone = "eerie" })
  T.eq(LMTYAS_DB.stories[mid].meta.tone, "eerie", "replace sets meta")
  T.eq(LMTYAS_DB.stories[mid].meta.zones, nil, "replace drops old fields")
  O.Save("Fox", "Hello 3", mid)
  T.eq(LMTYAS_DB.stories[mid].meta, nil, "replace without meta clears")
  T.eq(ns.Library[mid].meta.tone, nil, "library meta cleared")

  -- tampered meta
  LMTYAS_DB.stories = { ["u:3"] = { id = "u:3", title = "Tamper", source = "Hi", created = 1, modified = 1,
    meta = { tone = "spooky", zones = 5, tags = { "a|b", "ok" }, faction = {} } } }
  ns.DB:Init()
  local tm = ns.Library["u:3"] and ns.Library["u:3"].meta
  T.ok(tm ~= nil, "tampered record still loads")
  T.ok(tm and tm.tone == nil and tm.zones == nil and tm.faction == nil, "tampered fields dropped")
  T.ok(tm and tm.tags and #tm.tags == 1 and tm.tags[1] == "ok", "valid tag kept")
  LMTYAS_DB.stories = { ["u:4"] = { id = "u:4", title = "T2", source = "Hi", created = 1, modified = 1, meta = 7 } }
  ns.DB:Init()
  T.ok(ns.Library["u:4"] ~= nil, "non-table meta loads")

  -- Duplicate
  LMTYAS_DB.stories = {}
  LMTYAS_DB.storySeq = 0
  ns.DB:Init()
  local origStory, origTitle = ns.Library["b:starter"], ns.Library["b:starter"].title
  local okd, nid2 = O.Duplicate("b:starter", nil)
  T.eq(okd, true, "duplicate starter")
  T.eq(LMTYAS_DB.stories[nid2].title, origTitle .. " (copy)", "copy title")
  T.eq(ns.Parse.Run(LMTYAS_DB.stories[nid2].source).errors[1], nil, "copy source parses")
  local a = S.Walk(ns.Library[nid2], {})
  local b = S.Walk(origStory, {})
  T.eq(#a, #b, "copy row count equal")
  local same = true
  for i = 1, #a do if a[i].kind ~= b[i].kind or a[i].text ~= b[i].text then same = false end end
  T.ok(same, "copy rows equal")
  T.eq(LMTYAS_DB.stories[nid2].meta.summary, origStory.meta.summary, "a copy keeps what the story is about")
  T.eq(ns.Library[nid2].meta.summary, origStory.meta.summary, "the Library says what the copy is about")
  T.eq(LMTYAS_DB.stories[nid2].meta.author, nil, "but is not signed by its author")
  local _, nid3 = O.Duplicate("b:starter", nil)
  T.eq(LMTYAS_DB.stories[nid3].title, origTitle .. " (copy) (2)", "second copy suffix")

  -- fixture with meta and variants
  S.Register({ id = "t:fx", schema = 1, rev = 1, title = "Fixture", start = "main",
    meta = { zones = { "Westfall" }, tone = "tragic", faction = "Neutral", suits = { "Dwarf" }, tags = { "mill" } },
    background = { { heading = "Sources", text = "Original work." } },
    nodes = { main = { lines = { { kind = "say", text = "base", variants = { Dwarf = "dwarf text" } } } } } })
  local okf, fid = O.Duplicate("t:fx", { race = "Dwarf", faction = "Alliance" })
  T.eq(okf, true, "duplicate fixture")
  T.eq(ns.Library[fid].nodes.main.lines[1].text, "dwarf text", "copied lines carry dwarf text")
  local fm = LMTYAS_DB.stories[fid].meta
  T.ok(fm.zones[1] == "Westfall" and fm.tone == "tragic" and fm.faction == "Neutral" and fm.suits[1] == "Dwarf" and fm.tags[1] == "mill", "fixture meta copied")
  T.ok(LMTYAS_DB.stories[fid].source:find("@background", 1, true) ~= nil, "source has @background")
  T.ok(LMTYAS_DB.stories[fid].source:find("Original work.", 1, true) ~= nil, "source has Sources text")
  ns.Library["t:fx"] = nil

  -- rejects
  local okr, rmsg = O.Duplicate(fid, nil)
  T.ok(okr == false and type(rmsg[1]) == "string", "own id rejected")
  okr = O.Duplicate("b:nope", nil)
  T.eq(okr, false, "unknown id rejected")
  okr = O.Duplicate(42, nil)
  T.eq(okr, false, "non-string rejected")
  T.ok(ns.Library["b:starter"] == origStory and origStory.title == origTitle, "bundled story untouched")

  -- cap
  for i = 1, O.MAX_STORIES do
    LMTYAS_DB.stories["u:" .. (500 + i)] = { id = "u:" .. (500 + i), title = "S" .. i, source = "Hi", created = 1, modified = 1 }
  end
  local okc, cmsg = O.Duplicate("b:starter", nil)
  T.eq(okc, false, "duplicate refused at cap")
  T.ok(cmsg[1]:find("delete one first", 1, true) ~= nil, "cap message")
end

-- A long title is shortened between letters, never inside one.
do
  for i = 501, 520 do ns.Own.Delete("u:" .. i) end -- the block above filled the store
  local title = "a" .. ("\195\165"):rep(29)
  T.ok(ns.Own.Save(title, "x"), "long title saved")
  T.eq(ns.Own.UniqueTitle(title), "a" .. ("\195\165"):rep(27) .. " (2)", "no half letter before the number")
end

return T.failures()
