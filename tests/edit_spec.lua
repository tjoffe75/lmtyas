local _, ns = ...

LMTYAS_DB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local P = ns.Player
local function idx() return P:State().index end
local function lastCall() return WowStub.calls[#WowStub.calls] end

local edits = 0
ns.Events:On("EDIT_CHANGED", function() edits = edits + 1 end)

-- ===== Overrides =====
-- starter rows: 1 note, 2 emote, 3 say, 4 anim, 5 say, 6 emote, 7 say, 8 note, 9 say ...
local libText = ns.Library["b:starter"].nodes.main.lines[3].text
P:JumpTo(3)
T.eq(P.RowPhase(3), "current", "row 3 current")
local before = #WowStub.calls
local ok = P:SetOverride(3, "Hello there, friends.")
T.ok(ok, "override on say ok")
T.eq(edits, 1, "EDIT_CHANGED once on set")
T.eq(#WowStub.calls, before, "no chat call from SetOverride")
T.eq(P:GetOverride(3), "Hello there, friends.", "GetOverride")
T.eq(P:State().overrides[3], "Hello there, friends.", "State().overrides")
local r = P:Next()
T.ok(r.ok, "send ok")
T.eq(lastCall().fn, "SendChatMessage", "say fn")
T.eq(lastCall().args[1], "Hello there, friends.", "override sent")
T.eq(lastCall().args[2], "SAY", "kind stays say")
T.eq(P:GetOverride(3), nil, "override cleared after send")
T.eq(ns.Library["b:starter"].nodes.main.lines[3].text, libText, "library text unchanged")

-- survives navigation
P:JumpTo(5)
P:SetOverride(5, "A road nobody drew.")
P:Skip()
P:Prev()
T.eq(idx(), 5, "back on 5")
T.eq(P:GetOverride(5), "A road nobody drew.", "override survives nav")
P:Next()
T.eq(lastCall().args[1], "A road nobody drew.", "surviving override sent")

-- Restart / Load clear
P:JumpTo(7)
P:SetOverride(7, "x lantern")
P:Restart()
T.eq(P:GetOverride(7), nil, "restart clears")
P:SetOverride(7, "x lantern")
P:Load("b:starter")
T.eq(P:GetOverride(7), nil, "load clears")

-- emote keeps kind
P:JumpTo(2)
T.eq(P.RowPhase(2), "current", "row 2 current")
T.ok(P:SetOverride(2, "grins at the fire."), "emote override ok")
P:Next()
T.eq(lastCall().args[2], "EMOTE", "emote kind stays")
T.eq(lastCall().args[1], "grins at the fire.", "emote text")

-- not editable
local okA, reasonA = P:SetOverride(4, "x")
T.eq(okA, false, "anim refused")
T.eq(reasonA, "not_editable", "anim reason")
local okN, reasonN = P:SetOverride(1, "x")
T.eq(okN, false, "note refused")
T.eq(reasonN, "not_editable", "note reason")

-- validation
P:JumpTo(3)
local okE, reasonE = P:SetOverride(3, "  |\1  ")
T.eq(okE, false, "empty refused")
T.eq(reasonE, "empty", "empty reason")
local okL, reasonL = P:SetOverride(3, string.rep("a", 256))
T.eq(okL, false, "long refused")
T.eq(reasonL, "too_long", "too_long reason")
T.ok(P:SetOverride(3, "temp"), "set temp")
edits = 0
T.ok(P:SetOverride(3, P.State().rows[3].text), "equal to original ok")
T.eq(P:GetOverride(3), nil, "equal clears override")
T.eq(edits, 1, "EDIT_CHANGED once on equal-clear")
P:SetOverride(3, "temp")
edits = 0
P:ClearOverride(3)
T.eq(edits, 1, "EDIT_CHANGED once on clear")
T.eq(P:GetOverride(3), nil, "cleared")


return T.failures()
