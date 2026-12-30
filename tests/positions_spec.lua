local _, ns = ...

LMTYAS_DB = nil
LMTYAS_CharDB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local P = ns.Player
local function st() return P:State() end
local function pos() return LMTYAS_CharDB.positions end

local notices = {}
ns.Events:On("CURSOR_CHANGED", function(_, result, cause)
  if result and result.notice then notices[#notices + 1] = cause .. ":" .. result.notice end
end)

-- DB init
T.eq(type(LMTYAS_CharDB.positions), "table", "positions table created")
LMTYAS_CharDB = { positions = "garbage" }
ns.DB:Init()
T.eq(type(LMTYAS_CharDB.positions), "table", "garbage positions replaced")
LMTYAS_CharDB = nil
ns.DB:Init()

local ok1, own1 = ns.Own.Save("Fox Tale", "f1\nf2\nf3\nf4")
local ok2, own2 = ns.Own.Save("Drowned Bell", "d1\n? Which?\n-> Alpha @a\n-> Beta @b\n@a\na1\na2\n@b\nb1\nb2")
T.ok(ok1 and ok2, "own stories saved")
T.eq(own1, "u:1", "first own id")

-- Round trip between stories
P:Load("b:starter")
P:Next(); P:Next(); P:Next()
local starterIndex, starterPos = st().index, st().pos
T.eq(starterPos, 4, "cursor on line 4 after three lines")
T.ok(P:Load(own1, { resume = true }), "load own with resume")
T.eq(st().storyId, own1, "own loaded")
T.eq(st().pos, 1, "untouched own story starts at line 1")
T.ok(pos()["b:starter"] ~= nil and pos()[own1] ~= nil, "both ids have positions")
notices = {}
T.ok(P:Load("b:starter", { resume = true }), "back to starter")
T.eq(st().index, starterIndex, "same row of starter")
T.eq(st().pos, starterPos, "same pos of starter")
T.eq(notices[#notices], "load:same", "notice same")

-- Load without opts starts fresh
P:Load("b:starter")
T.eq(st().index, st().firstSendable, "fresh start without opts")
T.eq(st().pos, 1, "fresh pos 1")

-- PositionOf
P:Load("b:starter")
P:Next(); P:Next(); P:Next()
T.eq(P:PositionOf("b:starter").pos, 3, "PositionOf after three sends")
T.eq(P:PositionOf(own1).pos, 0, "PositionOf is 0 for a story at line 1")
T.eq(P:PositionOf("u:99"), nil, "PositionOf untouched id")
T.eq(P:PositionOf("b:starter").finished, false, "PositionOf finished flag")

-- Branch picks restored
P:Load(own2)
P:Next()
T.eq(st().choice ~= nil, true, "choice pending")
T.ok(P:Choose(2).ok, "pick 2")
local afterPickIndex = st().index
local line = st().line.text
T.eq(line, "b1", "branch b taken")
P:Load(own1, { resume = true })
P:Load(own2, { resume = true })
T.eq(st().index, afterPickIndex, "branch index restored")
T.eq(st().line.text, "b1", "branch line restored")
T.eq(st().picks[1], 2, "pick restored")

-- Finished story restarts
P:Load(own1)
for _ = 1, 4 do P:Next() end
T.eq(st().finished, true, "story finished")
T.eq(P:PositionOf(own1).finished, true, "PositionOf finished")
T.eq(P:PositionOf(own1).pos, 4, "PositionOf finished pos is the total")
P:Load("b:starter", { resume = true })
P:Load(own1, { resume = true })
T.eq(st().finished, false, "finished story is not resumed at the end")
T.eq(st().index, st().firstSendable, "finished story restarts")

-- Invalid records are ignored
P:Load(own1)
P:Next(); P:Next()
P:Load("b:starter")
pos()[own1].storyId = "u:2"
P:Load(own1, { resume = true })
T.eq(st().index, st().firstSendable, "mismatched storyId ignored")
pos()[own2] = { storyId = own2, fp = 1, index = 2, picks = { 99 } }
P:Load(own2, { resume = true })
T.eq(st().index, st().firstSendable, "bad picks ignored")
pos()[own2] = "junk"
T.eq(P:PositionOf(own2), nil, "junk record has no position")
T.ok(P:Load(own2, { resume = true }), "junk record does not error")

-- Replacing the loaded story keeps the line
P:Load(own1)
P:Next(); P:Next()
T.eq(st().line.text, "f3", "on f3")
local okr = ns.Own.Save("Fox Tale", "f0\nf1\nf2\nf3\nf4", own1)
T.ok(okr, "replaced")
T.eq(st().storyId, own1, "still loaded")
T.eq(st().line.text, "f3", "cursor stays on the same line text")
T.ok(notices[#notices] == "resume:updated" or notices[#notices] == "resume:same", "reload notice")
ns.Own.Save("Fox Tale", "x1\nx2", own1)
T.eq(st().index, st().firstSendable, "restarts when the line is gone")
T.eq(notices[#notices], "resume:changed", "changed notice")

-- Deleting the loaded story falls back to the starter
T.eq(st().storyId, own1, "own loaded before delete")
T.ok(pos()[own1] ~= nil, "position exists before delete")
T.ok(ns.Own.Delete(own1), "deleted")
T.eq(st().storyId, "b:starter", "fell back to starter")
T.eq(pos()[own1], nil, "position removed with the story")
T.eq(LMTYAS_CharDB.resume.storyId, "b:starter", "resume points at the starter")

-- Deleting a story that is not loaded removes only its position
P:Load(own2)
P:Load("b:starter")
T.ok(pos()[own2] ~= nil, "own2 position kept")
ns.Own.Delete(own2)
T.eq(pos()[own2], nil, "other story's position dropped")
T.eq(st().storyId, "b:starter", "starter stays loaded")

-- DB_READY prunes unknown ids but keeps own stories
local _, own3 = ns.Own.Save("Keeper", "k1\nk2\nk3")
P:Load(own3)
P:Next()
LMTYAS_CharDB.positions["u:404"] = { storyId = "u:404", fp = 1, index = 1 }
LMTYAS_CharDB.positions[5] = {}
ns.DB:Init()
T.eq(pos()["u:404"], nil, "unknown id pruned")
T.eq(pos()[5], nil, "non-string key pruned")
T.ok(pos()[own3] ~= nil, "own story position kept across DB_READY")
T.eq(st().storyId, own3, "resumed into own story")

-- Eviction
local cdb = LMTYAS_CharDB
cdb.positions = {}
for i = 1, ns.Cursor.MAX_POSITIONS do
  cdb.positions["old" .. i] = { t = i }
end
cdb.positions["nodate"] = { t = "x" }
P:Load("b:starter")
local n = 0
for _ in pairs(cdb.positions) do n = n + 1 end
T.eq(n, ns.Cursor.MAX_POSITIONS, "positions capped")
T.eq(cdb.positions["nodate"], nil, "entry without a time evicted first")
T.ok(cdb.positions["b:starter"] ~= nil, "newest kept")
T.eq(cdb.positions["old1"], nil, "then the oldest dated entry")
T.ok(cdb.positions["old3"] ~= nil, "newer dated entries kept")

-- ===== A story that cannot be read keeps its place =====
do
  local GOOD, BROKEN = "l1\nl2\nl3\nl4\nl5\nl6\nl7", "/moonwalk"
  LMTYAS_DB, LMTYAS_CharDB = nil, nil
  ns.DB:Init()
  local _, id = ns.Own.Save("Long Road", GOOD)
  local function breakStory() LMTYAS_DB.stories[id].source = BROKEN end
  local function tellToFive()
    P:Load(id)
    for _ = 1, 4 do P:Next() end
    T.eq(st().line.text, "l5", "on line 5")
  end

  tellToFive()
  breakStory()
  for login = 1, 2 do
    ns.DB:Init()
    T.ok(ns.Own.broken[id] ~= nil, "unreadable at login " .. login)
    T.eq(st().storyId, "b:starter", "starter in its place, login " .. login)
    T.eq(st().pos, 1, "starter from its first line, login " .. login)
    T.ok(pos()[id] ~= nil and pos()[id].text == "l5", "position kept, login " .. login)
    T.eq(LMTYAS_CharDB.resume.storyId, id, "resume record kept, login " .. login)
  end

  -- repaired in the file: the next login continues
  LMTYAS_DB.stories[id].source = GOOD
  ns.DB:Init()
  T.eq(st().storyId, id, "resumed after a repair by hand")
  T.eq(st().line.text, "l5", "on the same line after a repair by hand")

  -- repaired in the Import window: Tell continues
  breakStory()
  ns.DB:Init()
  T.ok(ns.Own.Save("Long Road", GOOD, id), "repaired in the addon")
  T.eq(st().storyId, "b:starter", "the repair does not switch story")
  P:Load(id, { resume = true })
  T.eq(st().line.text, "l5", "Tell continues on the same line")

  -- repaired with other text: starts over, never an error
  breakStory()
  ns.DB:Init()
  T.ok(ns.Own.Save("Long Road", "x1\nx2", id), "repaired with other text")
  notices = {}
  T.ok(P:Load(id, { resume = true }), "loads")
  T.eq(notices[#notices], "load:changed", "changed notice")
  T.eq(st().line.text, "x1", "from the first line")

  -- telling something else makes that the resume record; the broken story still keeps its place
  T.ok(ns.Own.Save("Long Road", GOOD, id), "good text again")
  tellToFive()
  breakStory()
  ns.DB:Init()
  P:Next()
  T.eq(LMTYAS_CharDB.resume.storyId, "b:starter", "the told story is resumed next time")
  ns.DB:Init()
  T.eq(st().storyId, "b:starter", "starter resumed")
  T.eq(st().pos, 2, "starter on its second line")
  T.ok(pos()[id] ~= nil, "broken story keeps its place all the same")

  -- a record with a wrong shape is skipped by Own but is still there
  LMTYAS_DB.stories[id].title = 5
  ns.DB:Init()
  T.ok(pos()[id] ~= nil, "position kept for a skipped record")
  LMTYAS_DB.stories[id].title = "Long Road"
  ns.DB:Init()

  -- deleting it removes the position, also while it is broken
  T.ok(ns.Own.broken[id] ~= nil, "still broken")
  T.ok(ns.Own.Delete(id), "deleted while broken")
  T.eq(pos()[id], nil, "position gone with the story")

  -- deleted outside the game: removed at login
  local _, id2 = ns.Own.Save("Short Road", GOOD)
  P:Load(id2)
  P:Next()
  LMTYAS_DB.stories[id2] = nil
  ns.DB:Init()
  T.eq(pos()[id2], nil, "position of a story that is gone is pruned")
  T.eq(LMTYAS_CharDB.resume.storyId, "b:starter", "resume record replaced when the story is gone")

  -- a shipped story that failed to register
  local failures = ns.Story.loadFailures
  ns.Story.loadFailures = { { id = "b:tale", errors = { "x" } } }
  pos()["b:tale"] = { storyId = "b:tale", fp = 1, index = 2, t = 1 }
  LMTYAS_CharDB.resume = { storyId = "b:tale", fp = 1, index = 2 }
  ns.DB:Init()
  T.ok(pos()["b:tale"] ~= nil, "position of a shipped story kept")
  T.eq(LMTYAS_CharDB.resume.storyId, "b:tale", "resume record of a shipped story kept")
  ns.Story.loadFailures = failures
  ns.DB:Init()
  T.eq(pos()["b:tale"], nil, "pruned when the story is unknown")
end
