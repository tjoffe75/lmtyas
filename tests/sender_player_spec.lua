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
local lines = ns.Story.LinearLines(ns.Library["b:starter"])
local events, failed = {}, 0
ns.Events:On("CURSOR_CHANGED", function(_, _, cause) events[#events + 1] = cause end)
ns.Events:On("SEND_FAILED", function() failed = failed + 1 end)

-- Full walk (timers forbidden by default)
P:Restart()
for i, line in ipairs(lines) do
  local before = #WowStub.calls
  local r = P:Next()
  local n = #WowStub.calls - before
  T.ok(r.ok, "press ok " .. i)
  T.eq(r.index, i, "result index " .. i)
  if line.kind == "note" then
    T.eq(n, 0, "note zero calls " .. i)
    T.eq(r.sent, false, "note not sent")
  else
    T.eq(n, 1, "one call " .. i)
    local c = WowStub.calls[#WowStub.calls]
    if line.kind == "say" then
      T.eq(c.fn, "SendChatMessage", "say fn")
      T.eq(c.args[1], line.text, "say verbatim")
      T.eq(c.args[2], "SAY", "say type")
      T.eq(select("#", unpack(c.args)), 2, "say no extra args")
    elseif line.kind == "emote" then
      T.eq(c.fn, "SendChatMessage", "emote fn")
      T.eq(c.args[1], line.text, "emote verbatim")
      T.eq(c.args[2], "EMOTE", "emote type")
    elseif line.kind == "anim" then
      T.eq(c.fn, "PerformEmote", "anim fn")
      T.eq(c.args[1], line.token, "anim token")
      T.eq(c.args[2], "none", "anim none")
      T.eq(Snd.ANIM_TARGET_ARG, "none", "ANIM_TARGET_ARG per probe report")
    end
  end
end
T.eq(P:State().finished, true, "finished after walk")
reset()
local rf = P:Next()
T.eq(rf.reason, "finished", "finished reason")
T.eq(#WowStub.calls, 0, "finished no calls")
local nev = #events
P:Restart()
T.eq(events[#events], "restart", "restart cause")
T.eq(#events, nev + 1, "restart fires once")
T.eq(P:State().index, 1, "restart index 1")
T.eq(#WowStub.calls, 0, "restart no calls")

local function firstIndex(kind)
  for i, l in ipairs(lines) do if l.kind == kind then return i end end
end
local function seek(i)
  P:Restart()
  for _ = 1, i - 1 do P:Next() end
  reset()
end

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
T.eq(P:State().index, idx + 1, "anim advances despite false return")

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

-- Note advances with cause "note"
seek(firstIndex("note"))
idx = P:State().index
local rn = P:Next()
T.eq(rn.ok, true, "note ok")
T.eq(rn.sent, false, "note sent false")
T.eq(P:State().index, idx + 1, "note advances")
T.eq(events[#events], "note", "note cause")
T.eq(#WowStub.calls, 0, "note zero calls")

-- Invalid lines
T.eq(Snd.Send({ kind = "anim", token = "CHICKEN" }).reason, "invalid", "invalid token")
T.eq(Snd.Send({ kind = "say", text = "|\1" }).reason, "invalid", "empty after sanitize")

return T.failures()
