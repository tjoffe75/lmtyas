local _, ns = ...

LMTYAS_DB = nil
LMTYAS_CharDB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local P, S, C = ns.Player, ns.Story, ns.Copy
local function st() return P:State() end
local function rec() return LMTYAS_CharDB.resume end
local function lastPrint() return WowStub.printed[#WowStub.printed] end

-- ===== Missing default story =====
do
  local def = ns.Library[ns.DEFAULT_STORY_ID]
  ns.Library[ns.DEFAULT_STORY_ID] = nil
  LMTYAS_CharDB = {}
  ns.DB:Init()
  T.eq(st().storyId, nil, "no story when default missing")
  T.eq(P:Next().reason, "no_story", "Next refuses with no story")
  ns.Library[ns.DEFAULT_STORY_ID] = def
  LMTYAS_CharDB = {}
  ns.DB:Init()
  T.eq(st().storyId, ns.DEFAULT_STORY_ID, "default restored")
end

-- ===== Fingerprint =====
local linesA = { { kind = "say", text = "Hello" }, { kind = "anim", token = "BOW" } }
local linesA2 = { { kind = "say", text = "Hello" }, { kind = "anim", token = "BOW" } }
local fpA = S.Fingerprint(linesA)
T.eq(type(fpA), "number", "fp number")
T.ok(fpA >= 0 and fpA < 4294967296 and fpA == math.floor(fpA), "fp 32-bit integer")
T.eq(S.Fingerprint(linesA2), fpA, "identical lists equal fp")
T.ok(S.Fingerprint({ { kind = "say", text = "Hellp" }, { kind = "anim", token = "BOW" } }) ~= fpA, "text change")
T.ok(S.Fingerprint({ { kind = "emote", text = "Hello" }, { kind = "anim", token = "BOW" } }) ~= fpA, "kind change")
T.ok(S.Fingerprint({ { kind = "say", text = "Hello" }, { kind = "anim", token = "WAVE" } }) ~= fpA, "token change")

-- ===== DB init =====
T.eq(type(LMTYAS_CharDB), "table", "CharDB created")
T.ok(ns.DB.charDb == LMTYAS_CharDB, "charDb set")
LMTYAS_CharDB = "garbage"
ns.DB:Init()
T.eq(type(LMTYAS_CharDB), "table", "garbage CharDB replaced")
local keep = { x = 1 }
LMTYAS_CharDB = keep
ns.DB:Init()
T.ok(LMTYAS_CharDB == keep, "existing CharDB kept")

-- ===== No resume data =====
LMTYAS_CharDB = {}
ns.DB:Init()
T.eq(st().storyId, ns.DEFAULT_STORY_ID, "default story")
T.eq(st().index, st().firstSendable, "first sendable")
T.eq(rec().index, st().index, "initial record saved")

-- ===== Saved on every move =====
local rows = st().rows
P:JumpTo(5)
T.eq(rec().index, 5, "jump saved")
T.eq(rec().kind, "say", "kind saved")
T.eq(rec().text, rows[5].text, "text saved")
T.eq(rec().storyId, "b:starter", "storyId saved")
T.eq(rec().fp, S.Fingerprint(S.LinearLines(ns.Library["b:starter"])), "fp is of linear lines")
P:Skip()
T.eq(rec().index, 6, "skip saved")
P:Prev()
T.eq(rec().index, 5, "prev saved")
local r = P:Next()
T.ok(r.ok, "sent")
T.eq(rec().index, 6, "sent saved")
P:Restart()
T.eq(rec().index, st().firstSendable, "restart saved")
P:JumpTo(#rows)
local last = st().index
P:Next()
T.ok(st().finished, "finished")
T.eq(rec().index, #rows + 1, "finished saved as #rows+1")
T.eq(rec().kind, nil, "no kind at finished")
T.ok(last <= #rows, "sanity")

-- ===== Rollback persistence =====
P:Restart()
P:JumpTo(3)
local seqs = {}
ns.Events:On("SEND_PENDING", function(p) seqs[#seqs + 1] = p end)
r = P:Next()
T.ok(r.ok, "say sent")
local pend = seqs[#seqs]
T.eq(rec().index, ns.Cursor.NextSendable(3), "after send saved ahead")
P:EchoTimeout(pend.seq)
T.eq(st().index, 3, "rolled back")
T.eq(rec().index, 3, "rollback persisted")
T.eq(rec().text, rows[3].text, "rollback text persisted")
local resumed = P:Resume()
T.ok(resumed, "resume ok")
T.eq(st().index, 3, "resume lands on rolled-back line")

-- Late echo after rollback
P:Restart()
P:JumpTo(3)
P:Next()
pend = seqs[#seqs]
P:EchoTimeout(pend.seq)
T.eq(st().index, 3, "rolled back again")
T.eq(P:ConfirmEcho("say", pend.text), true, "late echo")
T.eq(rec().index, ns.Cursor.NextSendable(3), "late echo persisted")

-- ===== Resume: same =====
local notices, causes = {}, {}
ns.Events:On("RESUME_NOTICE", function(n, pos) notices[#notices + 1] = { n, pos } end)
ns.Events:On("CURSOR_CHANGED", function(_, res, cause) if cause == "resume" then causes[#causes + 1] = res end end)

local function resumeWith(record)
  notices, causes = {}, {}
  LMTYAS_CharDB.resume = record
  WowStub.printed = {}
  P:Resume()
  return causes[#causes]
end

local fpS = S.Fingerprint(S.LinearLines(ns.Library["b:starter"]))
local res = resumeWith({ storyId = "b:starter", fp = fpS, index = 5, kind = "say", text = rows[5].text })
T.eq(res.notice, "same", "same notice")
T.eq(st().index, 5, "same index")
T.eq(#notices, 0, "no RESUME_NOTICE for same")

-- Overrides and pending do not survive
P:SetOverride(5, "edited")
P:Next()
resumeWith({ storyId = "b:starter", fp = fpS, index = 5, kind = "say", text = rows[5].text })
T.eq(P:GetOverride(5), nil, "override cleared")
T.eq(P:PendingCount(), 0, "pending cleared")

-- ===== Resume: updated / changed =====
local function reg(lines)
  T.ok(S.Register({ id = "t:resume", schema = 1, rev = 1, title = "T", start = "main", nodes = { main = { lines = lines } } }), "register")
end
local v1 = {
  { kind = "say", text = "alpha" }, { kind = "say", text = "bravo" },
  { kind = "say", text = "charlie" }, { kind = "say", text = "delta" },
}
reg(v1)
P:Load("t:resume")
P:JumpTo(3)
local saved = rec()
T.eq(saved.storyId, "t:resume", "custom story saved")
local snapshot = { storyId = saved.storyId, fp = saved.fp, index = saved.index, kind = saved.kind, text = saved.text }
reg({ { kind = "say", text = "zero" }, { kind = "say", text = "alpha" }, { kind = "say", text = "charlie" }, { kind = "say", text = "delta" } })
res = resumeWith(snapshot)
T.eq(res.notice, "updated", "updated notice")
T.eq(st().index, 3, "remapped index")
T.eq(notices[1][1], "updated", "RESUME_NOTICE updated")
T.eq(lastPrint(), "lmtyas: " .. C.resumeUpdated:format(3), "updated chat print")

reg({ { kind = "say", text = "one" }, { kind = "say", text = "two" } })
res = resumeWith(snapshot)
T.eq(res.notice, "changed", "changed notice")
T.eq(st().index, st().firstSendable, "changed -> start")
T.eq(lastPrint(), "lmtyas: " .. C.resumeChanged, "changed chat print")

-- ===== Invalid data =====
local base = { storyId = "b:starter", fp = fpS, index = 5, kind = "say", text = rows[5].text }
local function bad(field, value, label)
  local rcd = {}
  for k, v in pairs(base) do rcd[k] = v end
  rcd[field] = value
  local ok = pcall(function() res = resumeWith(rcd) end)
  T.ok(ok, label .. " no error")
  T.eq(res.notice, "none", label .. " notice none")
  T.eq(st().storyId, "b:starter", label .. " default story")
  T.eq(st().index, st().firstSendable, label .. " at start")
end
bad("storyId", "nope", "unknown story")
bad("index", "5", "string index")
bad("index", 0, "zero index")
bad("index", 1.5, "fractional index")
bad("kind", "whisper", "bad kind")
bad("fp", "x", "string fp")
res = resumeWith("garbage")
T.eq(res.notice, "none", "garbage record")

-- ===== Status strings in the UI =====
ns.UI:Show()
local function statusAfter(record)
  resumeWith(record)
  return ns.UI.statusText:GetText()
end
T.eq(statusAfter(base), C.resumed:format(st().pos), "status same")
local pos5 = st().pos
T.eq(pos5 > 0, true, "pos")
reg(v1)
P:Load("t:resume")
saved = rec()
snapshot = { storyId = saved.storyId, fp = saved.fp, index = 3, kind = "say", text = "charlie" }
reg({ { kind = "say", text = "zero" }, { kind = "say", text = "alpha" }, { kind = "say", text = "charlie" } })
T.eq(statusAfter(snapshot), C.resumeUpdated:format(st().pos), "status updated")
reg({ { kind = "say", text = "x" } })
T.eq(statusAfter(snapshot), C.resumeChanged, "status changed")
T.eq(statusAfter("garbage"), C.ready, "status none")

return T.failures()
