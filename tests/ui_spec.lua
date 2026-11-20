local _, ns = ...

LMTYAS_DB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local rows = ns.Player:State().rows
local SN = ns.Player:State().sendableTotal

-- Entry point: window hidden, full walk, one chat call per sendable press, notes cost no press
ns.UI:Hide()
WowStub.printed = {}
for i = 1, SN do
  local before = #WowStub.calls
  local r = LMTYAS_SendNext()
  T.ok(r.ok, "hidden press ok " .. i)
  T.eq(#WowStub.calls - before, 1, "one call per press " .. i)
  T.eq(WowStub.printed[#WowStub.printed - (ns.Player:State().finished and 1 or 0)],
    ("lmtyas: sent line %d/%d."):format(i, SN), "hidden print " .. i)
end
WowStub.printed = {}
LMTYAS_SendNext()
T.eq(WowStub.printed[1], "lmtyas: " .. ns.Copy.finished, "hidden finished print")
ns.Player:Restart()

-- Shown window: no print
ns.UI:Show()
WowStub.printed = {}
LMTYAS_SendNext()
T.eq(#WowStub.printed, 0, "no print while shown")
ns.UI:Hide()
ns.Player:Restart()

-- Failure copy while hidden (the cursor always rests on a sendable row)
WowStub.printed = {}
WowStub.state.lockdown = true
LMTYAS_SendNext()
WowStub.state.lockdown = false
T.eq(WowStub.printed[1], "lmtyas: " .. ns.Copy.errors.lockdown, "hidden lockdown print")

-- Bindings.xml: parsed text checks
local f = io.open("Bindings.xml", "rb")
if f then
  local x = f:read("*a"); f:close()
  T.ok(x:find('name="LMTYAS_SEND_NEXT"', 1, true) ~= nil, "binding present")
  T.ok(x:find("default=", 1, true) == nil, "no default key")
  T.ok(x:find("runOnUp", 1, true) == nil, "no runOnUp")
end

-- Shown window walked through to the finished state never errors
ns.UI:Show()
ns.Player:Restart()
for _ = 1, SN do WowStub.Click("LMTYASSendButton") end
T.eq(ns.Player:State().finished, true, "shown walk reaches finished")
T.eq(#rows > 0, true, "rows exist")

return T.failures()
