local _, ns = ...

LMTYAS_DB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local P = ns.Player
local function idx() return P:State().index end
local function gen() return P:State().navGen end

local fired = {}
ns.Events:On("CURSOR_CHANGED", function(_, _, cause) fired[#fired + 1] = cause end)

-- ===== Prev / Skip =====
T.eq(idx(), 2, "load lands on first sendable")
local calls0 = #WowStub.calls

local g = gen()
local r = P:Skip()
T.ok(r.ok, "skip ok")
T.eq(idx(), 3, "skip -> 3")
T.eq(fired[#fired], "skip", "skip cause")
T.eq(gen(), g + 1, "skip bumps navGen")

r = P:Prev()
T.ok(r.ok, "prev ok")
T.eq(idx(), 2, "prev -> 2")
T.eq(fired[#fired], "prev", "prev cause")
T.eq(gen(), g + 2, "prev bumps navGen")

local nfired = #fired
r = P:Prev()
T.eq(r.ok, false, "prev at start refused")
T.eq(r.reason, "at_start", "prev at_start reason")
T.eq(idx(), 2, "prev at start keeps index")
T.eq(#fired, nfired, "refused prev fires nothing")
T.eq(gen(), g + 2, "refused prev keeps navGen")

-- Notes are passed over
P:JumpTo(7)
T.eq(idx(), 7, "jump 7")
P:Skip()
T.eq(idx(), 9, "skip passes note at 8")
P:Prev()
T.eq(idx(), 7, "prev passes note at 8")

-- Finished handling
P:JumpTo(12)
T.eq(idx(), 12, "jump 12")
r = P:Skip()
T.ok(r.ok, "skip from last ok")
T.eq(P:State().finished, true, "finished after skip")
nfired = #fired
g = gen()
r = P:Skip()
T.eq(r.ok, false, "skip when finished refused")
T.eq(r.reason, "finished", "finished reason")
T.eq(#fired, nfired, "refused skip fires nothing")
T.eq(gen(), g, "refused skip keeps navGen")
r = P:Prev()
T.ok(r.ok, "prev from finished ok")
T.eq(idx(), 12, "prev from finished -> last sendable")

-- JumpTo
P:JumpTo(8)
T.eq(idx(), 9, "jump on note -> next sendable")
P:JumpTo(99)
T.eq(idx(), 12, "jump clamps high")
P:JumpTo(-5)
T.eq(idx(), 2, "jump clamps low then resolves note")
T.eq(fired[#fired], "jump", "jump cause")

-- Nothing sent by any navigation
T.eq(#WowStub.calls, calls0, "navigation never sends")

-- Load and Restart bump navGen
g = gen()
P:Restart()
T.eq(gen(), g + 1, "restart bumps navGen")
g = gen()
P:Load(ns.DEFAULT_STORY_ID)
T.eq(gen(), g + 1, "load bumps navGen")

-- ===== IsMidStory / LMTYAS_Restart =====
T.eq(P:IsMidStory(), false, "not mid-story at line 1")
WowStub.popups = {}
P:JumpTo(5)
T.eq(P:IsMidStory(), true, "mid-story at 5")
LMTYAS_Restart()
T.eq(#WowStub.popups, 1, "restart mid-story shows popup")
T.eq(WowStub.popups[1], "LMTYAS_RESTART", "popup name")
T.eq(idx(), 5, "popup does not move cursor")
StaticPopupDialogs["LMTYAS_RESTART"].OnAccept()
T.eq(idx(), 2, "accept restarts")

WowStub.popups = {}
LMTYAS_Restart()
T.eq(#WowStub.popups, 0, "restart at line 1 is immediate")
P:JumpTo(99)
P:Skip()
T.eq(P:State().finished, true, "finished")
LMTYAS_Restart()
T.eq(#WowStub.popups, 0, "restart when finished is immediate")
T.eq(idx(), 2, "restarted from finished")

-- ===== Hidden-window globals =====
ns.UI:Hide()
WowStub.printed = {}
local before = #WowStub.calls
LMTYAS_Skip()
T.eq(WowStub.printed[1], ("lmtyas: now at line %d/%d."):format(2, P:State().sendableTotal), "hidden skip print")
LMTYAS_Prev()
T.eq(WowStub.printed[2], ("lmtyas: now at line %d/%d."):format(1, P:State().sendableTotal), "hidden prev print")
LMTYAS_Prev()
T.eq(WowStub.printed[3], "lmtyas: " .. ns.Copy.errors.at_start, "hidden prev refused print")
T.eq(#WowStub.calls, before, "hidden nav sends nothing")

ns.UI:Show()
WowStub.printed = {}
LMTYAS_Skip()
LMTYAS_Prev()
T.eq(#WowStub.printed, 0, "shown nav prints nothing")
ns.UI:Hide()

-- ===== Bindings.xml =====
local bf = io.open("Bindings.xml", "rb")
T.ok(bf ~= nil, "Bindings.xml readable")
if bf then
  local x = bf:read("*a"); bf:close()
  local _, nb = x:gsub("<Binding ", "")
  local _, nc = x:gsub('category="BINDING_HEADER_LMTYAS"', "")
  T.eq(nc, nb, "every binding has category")
  for _, n in ipairs({ "LMTYAS_TOGGLE", "LMTYAS_SEND_NEXT", "LMTYAS_PREV", "LMTYAS_SKIP", "LMTYAS_RESTART" }) do
    T.ok(x:find('name="' .. n .. '"', 1, true) ~= nil, "binding " .. n)
  end
  T.ok(x:find("default=", 1, true) == nil, "no default key")
  T.ok(x:find("runOnUp", 1, true) == nil, "no runOnUp")
end
T.eq(BINDING_NAME_LMTYAS_PREV, "Previous line", "prev name")
T.eq(BINDING_NAME_LMTYAS_SKIP, "Skip line", "skip name")
T.eq(BINDING_NAME_LMTYAS_RESTART, "Restart story", "restart name")

return T.failures()
