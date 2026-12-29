local _, ns = ...
local P, Snd = ns.Player, ns.Sender

-- Before DB_READY there is no story
local r0 = P:Next()
T.eq(r0.reason, "no_story", "no story before DB_READY")
T.eq(#WowStub.calls, 0, "no calls without story")

LMTYAS_DB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")
T.eq(P:State().storyId, "b:starter", "default story loaded")

local function reset() WowStub.calls = {} end
local rows = P:State().rows
local events, failed = {}, 0
ns.Events:On("CURSOR_CHANGED", function(_, _, cause) events[#events + 1] = cause end)
ns.Events:On("SEND_FAILED", function() failed = failed + 1 end)

-- Initial cursor: starter opens with a note, so the cursor rests on row 2 (leadStart 1)
local s0 = P:State()
T.eq(rows[1].kind, "note", "starter opens with a note")
T.eq(s0.index, 2, "index on first sendable")
T.eq(s0.firstSendable, 2, "firstSendable")
T.eq(s0.leadStart, 1, "leadStart covers opening note")
T.eq(s0.pos, 1, "pos 1")
T.eq(s0.total, #rows, "total")
T.ok(s0.sendableTotal > 0 and s0.sendableTotal < s0.total, "sendableTotal")
T.eq(P.RowPhase(1), "lead", "opening note is lead")
T.eq(P.RowPhase(2), "current", "row 2 current")
T.eq(P.RowPhase(3), "upcoming", "row 3 upcoming")

-- Full walk: exactly sendableTotal presses, one call each
P:Restart()
local presses = 0
while not P:State().finished do
  local st = P:State()
  local row = rows[st.index]
  T.ok(row.kind ~= "note", "cursor never rests on a note")
  local before = #WowStub.calls
  local r = P:Next()
  presses = presses + 1
  T.ok(r.ok, "press ok " .. presses)
  T.eq(#WowStub.calls - before, 1, "one call " .. presses)
  T.eq(r.pos, presses, "result pos " .. presses)
  T.eq(r.index, st.index, "result index " .. presses)
  local c = WowStub.calls[#WowStub.calls]
  if row.kind == "say" then
    T.eq(c.fn, "SendChatMessage", "say fn")
    T.eq(c.args[1], row.text, "say verbatim")
    T.eq(c.args[2], "SAY", "say type")
    T.eq(select("#", unpack(c.args)), 2, "say no extra args")
  elseif row.kind == "emote" then
    T.eq(c.fn, "SendChatMessage", "emote fn")
    T.eq(c.args[1], row.text, "emote verbatim")
    T.eq(c.args[2], "EMOTE", "emote type")
  elseif row.kind == "anim" then
    T.eq(c.fn, "PerformEmote", "anim fn")
    T.eq(c.args[1], row.token, "anim token")
    T.eq(c.args[2], "none", "anim none")
    T.eq(Snd.ANIM_TARGET_ARG, "none", "ANIM_TARGET_ARG per probe report")
  end
  if st.index == 7 then
    -- cursor now on row 9 after sending row 7; the note at row 8 is the lead
    T.eq(P:State().index, 9, "cursor on row 9")
    for i = 1, 7 do T.eq(P.RowPhase(i), "passed", "passed " .. i) end
    T.eq(P.RowPhase(8), "lead", "note before cursor is lead")
  end
end
T.eq(presses, P:State().sendableTotal, "presses == sendableTotal")
T.eq(P:State().pos, P:State().sendableTotal, "pos at end")
T.eq(P:State().finished, true, "finished after walk")
reset()
local rf = P:Next()
T.eq(rf.reason, "finished", "finished reason")
T.eq(#WowStub.calls, 0, "finished no calls")
local nev = #events
P:Restart()
T.eq(events[#events], "restart", "restart cause")
T.eq(#events, nev + 1, "restart fires once")
T.eq(P:State().index, P:State().firstSendable, "restart index first sendable")
T.eq(#WowStub.calls, 0, "restart no calls")

local function firstIndex(kind)
  for i, l in ipairs(rows) do if l.kind == kind then return i end end
end
local function seek(i)
  P:Restart()
  while P:State().index < i and not P:State().finished do P:Next() end
  reset()
end

-- NextSendable / PrevSendable
T.eq(P.NextSendable(0), 2, "NextSendable(0)")
T.eq(P.NextSendable(7), 9, "NextSendable skips note")
T.eq(P.NextSendable(#rows), #rows + 1, "NextSendable end")
T.eq(P.PrevSendable(9), 7, "PrevSendable skips note")
T.eq(P.PrevSendable(2), nil, "PrevSendable none")

-- Anim omit variant
Snd.ANIM_TARGET_ARG = "omit"
seek(firstIndex("anim"))
P:Next()
T.eq(select("#", unpack(WowStub.calls[1].args)), 1, "omit sends one arg")
Snd.ANIM_TARGET_ARG = "none"

-- Lockdown
seek(firstIndex("say"))
local idx = P:State().index
WowStub.state.lockdown = true
local fb = failed
local rl = P:Next()
WowStub.state.lockdown = false
T.eq(rl.ok, false, "lockdown not ok")
T.eq(rl.reason, "lockdown", "lockdown reason")
T.eq(#WowStub.calls, 0, "lockdown no calls")
T.eq(P:State().index, idx, "lockdown index unchanged")
T.eq(failed, fb + 1, "SEND_FAILED fired")

-- Throwing send
-- luacheck: push ignore 122
local orig = C_ChatInfo.SendChatMessage
C_ChatInfo.SendChatMessage = function() error("boom") end
local re = P:Next()
C_ChatInfo.SendChatMessage = orig
-- luacheck: pop
T.eq(re.ok, false, "error not ok")
T.eq(re.reason, "error", "error reason")
T.ok(tostring(re.detail):find("boom", 1, true) ~= nil, "error detail")
T.eq(P:State().index, idx, "error index unchanged")

-- PerformEmote returns false on success on Forever (probe): that is not a failure signal
seek(firstIndex("anim"))
idx = P:State().index
local rj = P:Next()
T.eq(rj.ok, true, "anim ok despite false return")
T.eq(P:State().index, P.NextSendable(idx), "anim advances despite false return")

-- Throwing PerformEmote is a failure
seek(firstIndex("anim"))
idx = P:State().index
-- luacheck: push ignore 122
local origPE = C_ChatInfo.PerformEmote
C_ChatInfo.PerformEmote = function() error("boom") end
local rp = P:Next()
C_ChatInfo.PerformEmote = origPE
-- luacheck: pop
T.eq(rp.ok, false, "anim throw not ok")
T.eq(rp.reason, "error", "anim throw reason")
T.eq(P:State().index, idx, "anim throw index unchanged")

-- Notes are passed: the press that sends row 7 lands on row 9 and sends nothing for the note
seek(7)
T.eq(P:State().index, 7, "seek row 7")
local rn = P:Next()
T.eq(rn.ok, true, "press before note ok")
T.eq(#WowStub.calls, 1, "exactly one call, none for the note")
T.eq(P:State().index, 9, "note passed")
T.eq(events[#events], "sent", "cause sent")

-- Timers are bookkeeping only: running them never sends anything
do
  local callsBefore = #WowStub.calls
  WowStub.RunTimers()
  T.eq(#WowStub.calls, callsBefore, "RunTimers makes zero chat calls")
end

-- Invalid lines (a note never reaches the Sender)
T.eq(Snd.Send({ kind = "note", text = "n" }).reason, "invalid", "note invalid in Sender")
T.eq(Snd.Send({ kind = "anim", token = "MOONWALK" }).reason, "invalid", "invalid token")
T.eq(Snd.Send({ kind = "say", text = "|\1" }).reason, "invalid", "empty after sanitize")

return T.failures()
