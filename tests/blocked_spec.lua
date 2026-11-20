local _, ns = ...
local Snd = ns.Sender

LMTYAS_DB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local function reset() WowStub.calls = {} end
local say = { kind = "say", text = "Hi" }

-- Blocked during the call: not sent, nothing recorded
reset()
WowStub.state.blockSends = true
local r = Snd.Send(say)
T.eq(r.ok, false, "blocked: not ok")
T.eq(r.sent, false, "blocked: not sent")
T.eq(r.reason, "blocked", "blocked: reason")
T.eq(#WowStub.calls, 0, "blocked: no call recorded")
WowStub.state.blockSends = false

-- A blocked event outside a send, or for another addon, is ignored
WowStub.Fire("ADDON_ACTION_BLOCKED", "lmtyas", "UNKNOWN()")
r = Snd.Send(say)
T.eq(r.ok, true, "stray blocked event ignored")
local origSend = C_ChatInfo.SendChatMessage
C_ChatInfo.SendChatMessage = function(...)
  WowStub.Fire("ADDON_ACTION_BLOCKED", "OtherAddon", "X()")
  return origSend(...)
end
r = Snd.Send(say)
T.eq(r.ok, true, "other addon blocked during send ignored")
C_ChatInfo.SendChatMessage = origSend

-- Lockdown API missing / throwing / true
local origLock = C_ChatInfo.InChatMessagingLockdown
C_ChatInfo.InChatMessagingLockdown = nil
r = Snd.Send(say)
T.eq(r.ok, true, "lockdown API missing: proceeds")
C_ChatInfo.InChatMessagingLockdown = function() error("boom") end
r = Snd.Send(say)
T.eq(r.ok, true, "lockdown API throws: proceeds")
C_ChatInfo.InChatMessagingLockdown = function() return true end
r = Snd.Send(say)
T.eq(r.reason, "lockdown", "lockdown true")
C_ChatInfo.InChatMessagingLockdown = origLock

-- Restricted
WowStub.state.restricted = true
r = Snd.Send(say)
T.eq(r.ok, false, "restricted: not ok")
T.eq(r.reason, "restricted", "restricted: reason")
WowStub.state.restricted = false
local origRA, origEnum = C_RestrictedActions, Enum
C_RestrictedActions = nil
r = Snd.Send(say)
T.eq(r.ok, true, "C_RestrictedActions missing: proceeds")
C_RestrictedActions = origRA
Enum = nil
r = Snd.Send(say)
T.eq(r.ok, true, "Enum missing: proceeds")
Enum = origEnum

-- Throwing send
C_ChatInfo.SendChatMessage = function() error("nope") end
r = Snd.Send(say)
T.eq(r.reason, "error", "throw: reason")
T.ok(r.detail ~= nil, "throw: detail")
C_ChatInfo.SendChatMessage = origSend

-- Anim path: PerformEmote false return is still success
reset()
r = Snd.Send({ kind = "anim", token = "WAVE" })
T.ok(r.ok or r.reason == "invalid", "anim path unchanged")

-- Listener isolation
local ran = 0
ns.Events:On("TEST_ISO", function() error("listener one") end)
ns.Events:On("TEST_ISO", function() ran = ran + 1 end)
ns.Events:Fire("TEST_ISO")
T.eq(ran, 1, "second Events listener still ran")
T.eq(#WowStub.errors, 1, "Events error reported once")
WowStub.errors = {}

local ran2 = 0
ns.RegisterEvent("TEST_WOW_ISO", function() error("handler one") end)
ns.RegisterEvent("TEST_WOW_ISO", function() ran2 = ran2 + 1 end)
WowStub.Fire("TEST_WOW_ISO")
T.eq(ran2, 1, "second WoW handler still ran")
T.eq(#WowStub.errors, 1, "WoW event error reported once")
WowStub.errors = {}

return T.failures()
