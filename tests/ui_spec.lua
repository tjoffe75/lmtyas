local _, ns = ...

LMTYAS_DB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local lines = ns.Story.LinearLines(ns.Library["b:starter"])
local N = #lines

-- Entry point: window hidden, full walk, at most one chat call per press
ns.UI:Hide()
WowStub.printed = {}
for i, line in ipairs(lines) do
  local before = #WowStub.calls
  local r = LMTYAS_SendNext()
  T.ok(r.ok, "hidden press ok " .. i)
  T.ok(#WowStub.calls - before <= 1, "at most one call per press " .. i)
  T.eq(WowStub.printed[#WowStub.printed - (ns.Player:State().finished and 1 or 0)],
    ("lmtyas: sent line %d/%d."):format(i, N), "hidden print " .. i)
  if line.kind == "note" then T.eq(#WowStub.calls - before, 0, "note sends nothing " .. i) end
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

-- Failure copy while hidden (stand on a say line; notes never hit lockdown)
for i, l in ipairs(lines) do
  if l.kind == "say" then
    for _ = 1, i - 1 do ns.Player:Next() end
    break
  end
end
WowStub.printed = {}
WowStub.state.lockdown = true
LMTYAS_SendNext()
WowStub.state.lockdown = false
T.eq(WowStub.printed[1], "lmtyas: " .. ns.Copy.errors.lockdown, "hidden lockdown print")

-- Target warning (optional, off per probe report)
ns.Sender.ANIM_TARGET_WARNING = true
WowStub.state.targetExists = true
ns.Player:Restart()
for i, l in ipairs(lines) do
  if l.kind == "anim" then
    for _ = 1, i - 1 do ns.Player:Next() end
    break
  end
end
WowStub.printed = {}
WowStub.calls = {}
LMTYAS_SendNext()
T.eq(WowStub.printed[2], "lmtyas: " .. ns.Copy.targetWarning, "hidden target warning")
T.eq(#WowStub.calls, 1, "emote still sent with target warning")
ns.Sender.ANIM_TARGET_WARNING = false
WowStub.state.targetExists = false

-- Bindings.xml: parsed text checks
local f = io.open("Bindings.xml", "rb")
if f then
  local x = f:read("*a"); f:close()
  T.ok(x:find('name="LMTYAS_SEND_NEXT"', 1, true) ~= nil, "binding present")
  T.ok(x:find("default=", 1, true) == nil, "no default key")
  T.ok(x:find("runOnUp", 1, true) == nil, "no runOnUp")
end

return T.failures()
