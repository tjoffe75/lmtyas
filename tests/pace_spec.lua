local _, ns = ...

-- The reading line above Send (04.6 plan 02).
LMTYAS_DB = { schema = 1, ui = { showPace = 5 } }
LMTYAS_CharDB = nil
WowStub.now = 500
WowStub.Fire("ADDON_LOADED", "lmtyas")

local P, UI, Pace = ns.Player, ns.UI, ns.Pace
local track = Pace.track
local function at(s) WowStub.now = s end
local function running() return track:GetScript("OnUpdate") ~= nil end
-- One frame of the client: a hidden frame gets no OnUpdate.
local function frame()
  if track:IsShown() and UI.frame:IsShown() and running() then track:GetScript("OnUpdate")(track) end
end
local function near(a, b, label) T.ok(math.abs(a - b) < 0.001, label .. ": " .. tostring(a)) end

T.eq(ns.DB.ui.showPace, true, "a damaged setting counts as on")

-- time
near(Pace.Seconds(("x"):rep(34)), 3.5, "34 letters")
near(Pace.Seconds("hi"), 2.5, "shortest")
near(Pace.Seconds(""), 2.5, "no text")
near(Pace.Seconds(("x"):rep(255)), 12, "longest")
near(Pace.Seconds(("\195\165"):rep(34)), 3.5, "a letter of two bytes counts once")

local _, id = ns.Own.Save("Pace", ("a"):rep(34) .. "\n" .. ("b"):rep(68) .. "\n/bow\nend")
UI:Show()
P:Load(id)
T.eq(Pace.part, 0, "empty before the first line")
T.eq(running(), false, "and nothing runs")

-- filling
LMTYAS_SendNext()
T.eq(running(), true, "starts with a send")
at(501.75) frame()
near(Pace.part, 0.5, "half way")
near(Pace.fill:GetWidth(), track:GetWidth() / 2, "half as wide")
WowStub.Echo("say", ("a"):rep(34))
near(Pace.part, 0.5, "the echo changes nothing")

-- pressing early: one press, one line, and the line starts over
local calls = #WowStub.calls
LMTYAS_SendNext()
T.eq(#WowStub.calls, calls + 1, "a press in the middle sends exactly one line")
near(Pace.part, 0, "starts over")
at(501.75 + 5.5) frame()
T.eq(Pace.part, 1, "full")
T.eq(running(), false, "full: nothing runs")
T.ok(Pace.fill:IsShown(), "and it stays")
T.eq(Pace.fill._tex.r, 0.941, "lighter")
T.eq(#WowStub.calls, calls + 1, "full sends nothing")
WowStub.Echo("say", ("b"):rep(68))

-- animation, then back
LMTYAS_SendNext()
at(WowStub.now + 1.25) frame()
near(Pace.part, 0.5, "animation: the shortest time")

local function filling(label)
  P:Load(id)
  WowStub.pendingTimers = {}
  LMTYAS_SendNext()
  at(WowStub.now + 1) frame()
  T.ok(Pace.part > 0, label .. ": filling")
end
for _, c in ipairs({
  { "Back", function() P:Prev() end }, { "Skip", function() P:Skip() end }, { "Restart", function() P:Restart() end },
  { "jump", function() P:JumpTo(4) end }, { "load", function() P:Load(ns.DEFAULT_STORY_ID) end },
  { "rehearse", function() P.StartRehearsal() end },
  { "a dropped line", function() WowStub.RunTimers() end },
}) do
  filling(c[1])
  c[2]()
  T.eq(Pace.part, 0, c[1] .. " clears it")
  T.eq(running(), false, c[1] .. ": nothing runs")
end
P.StopRehearsal()

-- a refused press keeps the line before it
filling("refused")
local part = Pace.part
WowStub.state.blockSends = true
LMTYAS_SendNext()
WowStub.state.blockSends = false
T.eq(Pace.part, part, "a refused press starts nothing and clears nothing")

-- edited text
P:Load(id)
P:SetOverride(1, ("c"):rep(170))
LMTYAS_SendNext()
at(WowStub.now + 5.75) frame()
near(Pace.part, 0.5, "the edited text counts")

-- picking an option
local _, fork = ns.Own.Save("Fork", "d1\n? Which?\n-> Alpha @a\n-> Beta @b\n@a\na1\n@b\nb1")
P:Load(fork)
LMTYAS_SendNext()
at(WowStub.now + 1) frame()
part = Pace.part
LMTYAS_Choose(1)
T.eq(Pace.part, part, "picking an option keeps it")

-- rehearsal
P:Load(id)
P.StartRehearsal()
calls = #WowStub.calls
LMTYAS_SendNext()
at(WowStub.now + 1.75) frame()
near(Pace.part, 0.5, "works in rehearsal")
T.eq(#WowStub.calls, calls, "and sends nothing")
P.StopRehearsal()
T.eq(Pace.part, 0, "ending the rehearsal clears it")

-- hidden and shown again: where the clock says
LMTYAS_SendNext()
UI:Hide()
at(WowStub.now + 1.75) frame()
UI:Show() frame()
near(Pace.part, 0.5, "goes on after hiding")

-- setting
local setting
for _, s in ipairs(WowStub.settings.addons) do if s.variable == "LMTYAS_PACE" then setting = s end end
T.eq(setting.default, true, "on from the start")
T.eq(setting.name, "Show reading time", "label")
setting:SetValue(false)
T.eq(track:IsShown(), false, "off: hidden")
LMTYAS_SendNext()
T.eq(track:IsShown(), false, "off: a send does not bring it back")
setting:SetValue(true)
T.eq(track:IsShown(), true, "on again")
T.eq(#WowStub.errors, 0, "no errors")

return T.failures()
