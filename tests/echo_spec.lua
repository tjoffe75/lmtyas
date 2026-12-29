local _, ns = ...

LMTYAS_DB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local P = ns.Player
local function idx() return P:State().index end
local function status(i) return P:State().rowStatus[i] end

-- starter rows: 1 note, 2 emote, 3 say, 4 anim, 5 say, 6 emote, 7 say, 8 note, 9 say ...
local rows = P:State().rows
local sayText = rows[3].text

local pendings, failures, unconfirmed, causes = {}, {}, {}, {}
ns.Events:On("SEND_PENDING", function(p) pendings[#pendings + 1] = p end)
ns.Events:On("SEND_FAILED", function(_, r) failures[#failures + 1] = r end)
ns.Events:On("SEND_UNCONFIRMED", function(_, p) unconfirmed[#unconfirmed + 1] = p end)
ns.Events:On("CURSOR_CHANGED", function(_, _, cause) causes[#causes + 1] = cause end)

local function reset()
  pendings, failures, unconfirmed, causes = {}, {}, {}, {}
  WowStub.calls = {}
  WowStub.pendingTimers = {}
  WowStub.timerDelays = {}
  WowStub.state.secret = false
end

-- ===== Part 1: Player bookkeeping =====

-- A say press creates one waiting pending and fires SEND_PENDING once
reset()
P:JumpTo(3)
local r = P:Next()
T.ok(r.ok, "say ok")
T.eq(#pendings, 1, "SEND_PENDING once")
T.eq(pendings[1].state, "waiting", "waiting")
T.eq(pendings[1].idx, 3, "pending idx")
T.eq(P.PendingCount(), 1, "pending count 1")
T.eq(idx(), 4, "cursor advanced immediately")
T.eq(P:ConfirmEcho("say", sayText), true, "exact confirm")
T.eq(P.PendingCount(), 0, "confirmed removed")
P:EchoTimeout(pendings[1].seq)
T.eq(idx(), 4, "timeout after confirm does nothing")
T.eq(#failures + #unconfirmed, 0, "no events after confirm")

-- Anim creates none
reset()
P:JumpTo(4)
r = P:Next()
T.ok(r.ok, "anim ok")
T.eq(#pendings, 0, "anim: no SEND_PENDING")
T.eq(P.PendingCount(), 0, "anim: no pending")

-- Refused press leaves no pending
reset()
P:JumpTo(3)
WowStub.state.blockSends = true
r = P:Next()
WowStub.state.blockSends = false
T.eq(r.ok, false, "blocked press")
T.eq(P.PendingCount(), 0, "refused press: no pending")
T.eq(#pendings, 0, "refused press: no SEND_PENDING")

-- Normalised match
reset()
P:JumpTo(3)
P:SetOverride(3, "Hello there")
P:Next()
T.eq(P:ConfirmEcho("say", "  HELLO   there "), true, "normalised confirm")

-- A drunk character may be heard with slurred words. Other words still confirm nothing.
reset()
P:JumpTo(3)
P:SetOverride(3, "She said the lost ship sails at sunset")
P:Next()
T.eq(P:ConfirmEcho("say", "The sun sets, and the last ship is lost"), false, "other words with the same letters")
T.eq(P:ConfirmEcho("say", "Shhe shaid the losht ship shails at shunshet ...hic!"), true, "slurred confirm")
T.eq(idx(), 4, "and the story moves on")

-- Improvised text and wrong kind confirm nothing
reset()
P:JumpTo(3)
P:Next()
T.eq(P:ConfirmEcho("say", "something improvised"), false, "improvised /say confirms nothing")
T.eq(P:ConfirmEcho("emote", sayText), false, "emote never confirms a say pending")
T.eq(P.PendingCount(), 1, "still pending")
local seq = pendings[1].seq

-- Timeout with no further action: rollback
P:EchoTimeout(seq)
T.eq(idx(), 3, "rolled back to the line")
T.eq(status(3), "failed", "row failed")
T.eq(#failures, 1, "SEND_FAILED once")
T.eq(failures[1].reason, "no_echo", "reason no_echo")
T.eq(failures[1].async, true, "async")
T.eq(pendings[1].state, "rolledBack", "state rolledBack")
T.eq(#WowStub.calls, 1, "rollback made no chat call")

-- Late echo with cursor untouched advances again
reset()
T.eq(P:ConfirmEcho("say", sayText), true, "late echo matched")
T.eq(idx(), 4, "late echo advances")
T.eq(status(3), nil, "late echo clears mark")
T.eq(causes[#causes], "late", "cause late")

-- Late echo after navigation only clears the mark
reset()
P:JumpTo(3)
P:Next()
seq = pendings[1].seq
P:EchoTimeout(seq)
T.eq(idx(), 3, "rolled back again")
P:Skip()
T.eq(idx(), 4, "skipped away")
T.eq(P:ConfirmEcho("say", sayText), true, "late echo after nav matched")
T.eq(idx(), 4, "position kept")
T.eq(status(3), nil, "mark cleared")

-- Edit override survives a rollback
reset()
P:JumpTo(3)
P:SetOverride(3, "My own words")
P:Next()
T.eq(P:GetOverride(3), nil, "override cleared on send")
P:EchoTimeout(pendings[1].seq)
T.eq(P:GetOverride(3), "My own words", "override restored on rollback")
T.eq(idx(), 3, "back on the edited line")

-- Timeout after a second press: kept and unconfirmed
reset()
P:JumpTo(3)
P:Next()
local first = pendings[1]
P:Next() -- row 4 is an anim: second press, no pending of its own
T.eq(#pendings, 1, "anim press adds no pending")
local at = idx()
T.eq(at, 5, "cursor on row 5")
P:EchoTimeout(first.seq)
T.eq(idx(), at, "position kept")
T.eq(status(first.idx), "unconfirmed", "unconfirmed mark")
T.eq(#unconfirmed, 1, "SEND_UNCONFIRMED")
T.eq(first.state, "unconfirmed", "state unconfirmed")
T.eq(P:ConfirmEcho("say", first.text), true, "late echo for unconfirmed")
T.eq(status(first.idx), nil, "unconfirmed cleared")

-- Timeout after navigation: unconfirmed
reset()
P:Restart()
P:JumpTo(3)
P:Next()
local p2 = pendings[1]
P:Prev()
P:EchoTimeout(p2.seq)
T.eq(idx(), 3, "Prev kept")
T.eq(status(3), "unconfirmed", "unconfirmed after nav")

-- Restart and Load clear pending
reset()
P:JumpTo(3)
P:Next()
P:Restart()
T.eq(P.PendingCount(), 0, "Restart clears pending")
P:JumpTo(3)
P:Next()
P:Load(ns.DEFAULT_STORY_ID)
T.eq(P.PendingCount(), 0, "Load clears pending")

-- Cap at 20
reset()
P:Restart()
for _ = 1, 30 do
  P:Restart()
  P:JumpTo(3)
  P:Next()
  P:JumpTo(3)
  P:Next()
end
T.ok(P.PendingCount() <= 20, "pending capped")
P:Restart()
for _ = 1, 12 do
  P:JumpTo(3)
  P:Next()
  P:JumpTo(3)
  P:Next()
end
T.eq(P.PendingCount(), 20, "cap exactly 20")

-- ===== Part 2: end to end (press, echo, timers, UI) =====
local UI, Copy = ns.UI, ns.Copy
local function e2eStart(row)
  P:Restart()
  P:JumpTo(row)
  reset()
  WowStub.printed = {}
end

-- Say press schedules a 3 s timer; echo before RunTimers confirms it
UI:Show()
e2eStart(3)
LMTYAS_SendNext()
T.eq(#WowStub.timerDelays, 1, "one timer after a say press")
T.eq(WowStub.timerDelays[1], 3.0, "timer delay 3.0")
WowStub.Echo("say", sayText)
T.eq(P.PendingCount(), 0, "echo confirmed")
WowStub.RunTimers()
T.eq(idx(), 4, "timer after echo changes nothing")
T.eq(status(3), nil, "no mark")

-- No echo: rollback, red row, status copy
e2eStart(3)
LMTYAS_SendNext()
WowStub.RunTimers()
T.eq(idx(), 3, "rolled back")
T.eq(status(3), "failed", "red row")
T.eq(UI.statusText:GetText(), Copy.errors.no_echo, "status no_echo")
T.eq(UI.statusColor, "error", "status colour error")
T.eq(#WowStub.printed, 0, "window shown: nothing printed")

-- Hidden window: printed once
UI:Hide()
e2eStart(3)
LMTYAS_SendNext()
WowStub.printed = {}
WowStub.RunTimers()
local noEchoPrints = 0
for _, line in ipairs(WowStub.printed) do
  if line == "lmtyas: " .. Copy.errorsFull.no_echo then noEchoPrints = noEchoPrints + 1 end
end
T.eq(noEchoPrints, 1, "hidden: no_echo printed once")
UI:Show()

-- Press twice quickly, echo only the second: first row orange, warning status
e2eStart(3)
LMTYAS_SendNext() -- row 3 say
LMTYAS_SendNext() -- row 4 anim
LMTYAS_SendNext() -- row 5 say
T.eq(#WowStub.timerDelays, 2, "two say timers, none for anim")
WowStub.Echo("say", rows[5].text)
WowStub.RunTimers()
T.eq(status(3), "unconfirmed", "first row unconfirmed")
T.eq(idx(), 6, "position kept")
T.eq(UI.statusText:GetText(), Copy.unconfirmed:format(2), "status unconfirmed")
T.eq(UI.statusColor, "warning", "status colour warning")
T.eq(WowStub.InitRows(UI.list)[3].Tag:GetText(), Copy.tagUnconfirmed, "unconfirmed row tag")

-- Foreign GUID and secret values confirm nothing and raise no error
e2eStart(3)
LMTYAS_SendNext()
local errs = #WowStub.errors
WowStub.Echo("say", sayText, "Player-9999-DEADBEEF")
T.eq(P.PendingCount(), 1, "foreign GUID confirms nothing")
WowStub.state.secret = true
WowStub.Echo("say", sayText)
T.eq(P.PendingCount(), 1, "secret value confirms nothing")
WowStub.state.secret = false
T.eq(#WowStub.errors, errs, "no errors raised")

-- Late echo after rollback advances with the late copy
e2eStart(3)
LMTYAS_SendNext()
WowStub.RunTimers()
T.eq(idx(), 3, "rolled back before late echo")
WowStub.Echo("say", sayText)
T.eq(idx(), 4, "late echo advances")
T.eq(UI.statusText:GetText(), Copy.late:format(2), "late status")

-- Anim presses schedule no timer
e2eStart(4)
LMTYAS_SendNext()
T.eq(#WowStub.timerDelays, 0, "anim: no timer")

-- Timers never send
e2eStart(3)
LMTYAS_SendNext()
local callsNow = #WowStub.calls
WowStub.RunTimers()
T.eq(#WowStub.calls, callsNow, "timer sent nothing")

return T.failures()
