local _, ns = ...

-- The offer at the fire (04.7 plan 01).
LMTYAS_DB = { schema = 1, ui = { showOffer = "yes" } }
LMTYAS_CharDB = nil
WowStub.now = 1000
WowStub.Fire("ADDON_LOADED", "lmtyas")

local Offer, UI, Lib, C, st = ns.Offer, ns.UI, ns.LibraryUI, ns.Copy, WowStub.state
local box = Offer.frame
local WELCOMING, NEARBY, BENEFITS = 1229739, 1283391, 1229741
local calls = #WowStub.calls

local function aura(unit) WowStub.Fire("UNIT_AURA", unit or "player") end
local function wait(s) WowStub.now = WowStub.now + s end
-- One frame of the client: a hidden box gets no OnUpdate.
local function frame(elapsed)
  local fn = box:GetScript("OnUpdate")
  if fn and box:IsVisible() then fn(box, elapsed) end
end
local x = 0
local function newFire() x = x + 1000; st.pos = { x, 0, 0, 1 } end
-- Sits down with an effect and lets the three seconds pass. Returns whether the box shows.
local function rest(id)
  st.auras = { [id or WELCOMING] = "effect" }
  aura()
  WowStub.RunTimers()
  return box:IsShown()
end
local function atNewFire(id)
  box:Hide()
  newFire()
  return rest(id)
end

T.eq(ns.DB.ui.showOffer, true, "a damaged setting counts as on")
T.eq(box:IsShown(), false, "nothing at login")

-- effects
for _, id in ipairs({ WELCOMING, 1289723, 1232234, 7353, 7358 }) do T.eq(atNewFire(id), true, "effect " .. id) end
for _, id in ipairs({ NEARBY, BENEFITS }) do T.eq(atNewFire(id), false, "not " .. id) end
box:Hide() newFire()
st.auras = { [WELCOMING] = "x" }
aura("target")
T.eq(#WowStub.pendingTimers, 0, "other units are not heard")
aura() aura()
T.eq(#WowStub.pendingTimers, 1, "one timer at a time")
T.eq(WowStub.timerDelays[1], 3, "three seconds")
T.eq(box:IsShown(), false, "not at once")
st.moving = true
WowStub.RunTimers()
T.eq(box:IsShown(), false, "walking past")
st.moving = false
T.eq(rest(), true, "tried again when sitting")
box:Hide() newFire() aura()
st.auras = {}
WowStub.RunTimers()
T.eq(box:IsShown(), false, "left before the three seconds")

-- once per fire
T.eq(atNewFire(), true, "a new fire")
box:Hide()
T.eq(rest(), false, "not twice at the same fire")
st.pos = { x + 39, 0, 0, 1 }
T.eq(rest(), false, "39 yards away is the same fire")
st.pos = { x + 41, 0, 0, 1 }
T.eq(rest(), true, "41 yards away is another")
box:Hide()
st.pos = { x, 0, 0, 2 }
T.eq(rest(), true, "the same numbers on another map")
box:Hide()
wait(1801)
st.pos = nil
T.eq(rest(), true, "without a position")
box:Hide()
wait(1799)
T.eq(rest(), false, "within 30 minutes")
wait(2)
T.eq(rest(), true, "after 30 minutes")
wait(1801)

-- when not to ask; the place is not used up
box:Hide() newFire()
st.inCombat = true
T.eq(rest(), false, "not in combat")
st.inCombat = false
st.auras = { [WELCOMING] = "x" } aura()
st.inCombat = true
WowStub.RunTimers()
T.eq(box:IsShown(), false, "combat came during the three seconds")
st.inCombat = false
for name, w in pairs({ prompter = UI.frame, library = Lib.frame, import = ns.Import.frame or LMTYASImportFrame, welcome = ns.Welcome.frame }) do
  w:Show()
  T.eq(rest(), false, "not beside the " .. name)
  w:Hide()
end
LMTYASSheetFrame:Show()
T.eq(rest(), true, "a sheet inside the closed prompter does not count")
LMTYASSheetFrame:Hide()

local _, id = ns.Own.Save("Fire", "one\ntwo\nthree")
ns.Player:Load(id)
LMTYAS_SendNext()
UI:Hide()
T.eq(#WowStub.calls, calls + 1, "a line was told")
calls = #WowStub.calls
wait(599)
T.eq(atNewFire(), false, "within ten minutes after a line")
wait(2)
T.eq(rest(), true, "half told long ago does not stop it")

-- going away
T.ok(box:GetScript("OnUpdate") ~= nil, "counts while shown")
frame(19.9)
T.eq(box:IsShown(), true, "after 19.9 seconds")
T.eq(box._alpha, 1, "not fading yet")
box.IsMouseOver = function() return true end
frame(60)
T.eq(box:IsShown(), true, "waits under the mouse")
box.IsMouseOver = function() return false end
frame(0.4)
T.ok(box._alpha < 1, "fades")
box.IsMouseOver = function() return true end
frame(1)
T.eq(box._alpha, 1, "clear again under the mouse")
box.IsMouseOver = function() return false end
frame(0.6)
T.eq(box:IsShown(), false, "gone")
T.eq(box:GetScript("OnUpdate"), nil, "nothing runs")
T.eq(#WowStub.pendingTimers, 0, "no timer left")
T.eq(atNewFire(), true, "shown again")
T.eq(box._alpha, 1, "fully visible")
WowStub.Click(Offer.notNowButton)
T.eq(box:IsShown(), false, "Not now")
T.eq(rest(), false, "Not now holds for this fire")
atNewFire()
WowStub.Fire("PLAYER_REGEN_DISABLED")
T.eq(box:IsShown(), false, "combat closes it")
for name, w in pairs({ prompter = UI.frame, library = Lib.frame, import = LMTYASImportFrame, welcome = ns.Welcome.frame }) do
  T.eq(atNewFire(), true, "shown before the " .. name)
  w:Show()
  T.eq(box:IsShown(), false, "closes for the " .. name)
  w:Hide()
end

-- no keys
for _, name in ipairs(UISpecialFrames) do T.ok(name ~= "LMTYASOfferFrame", "Escape does not reach it") end
for _, s in ipairs({ "OnKeyDown", "OnKeyUp", "OnChar" }) do T.eq(box:GetScript(s), nil, s) end

-- Tonight
atNewFire()
T.eq(Offer.question:GetText(), "The fire is warm. Will you tell a story?", "question")
T.eq(Offer.tonight:IsShown(), false, "no line without Tonight")
local low = box:GetHeight()
Lib.state.zone = "Nowhere"
WowStub.Click(Offer.chooseButton)
T.eq(box:IsShown(), false, "the box closes")
T.eq(Lib.frame:IsShown(), true, "the Library opens")
T.eq(Lib.state.zone, "Nowhere", "as usual: filters stay")
Lib.frame:Hide()
ns.Lists.AddTonight("b:hogger")
ns.Lists.AddTonight("b:defias")
atNewFire()
T.eq(Offer.tonight:IsShown(), true, "a line with Tonight")
T.eq(Offer.tonight:GetText(), C.offerTonightFmt:format(ns.Library["b:hogger"].title), "the first one left")
T.ok(box:GetHeight() > low, "the box is higher")
local loaded = ns.Player:State().storyId
WowStub.Click(Offer.chooseButton)
T.eq(Lib.selectedId, "b:hogger", "it is selected, past a filter that hid it")
T.eq(Lib.elements[Lib.list._scrollTo.index].id, "b:hogger", "and in view")
T.eq(ns.Player:State().storyId, loaded, "nothing is loaded")
T.eq(UI:IsShown(), false, "the prompter stays closed")
Lib.frame:Hide()
LMTYAS_CharDB.tonight = { { id = "b:hogger", told = true } }
atNewFire()
T.eq(Offer.tonight:IsShown(), false, "all told: no line")

-- setting
local setting
for _, s in ipairs(WowStub.settings.addons) do if s.variable == "LMTYAS_OFFER" then setting = s end end
T.eq(setting.default, true, "on from the start")
T.eq(setting.name, "Offer a story at a campfire", "label")
setting:SetValue(false)
T.eq(box:IsShown(), false, "off closes the box")
newFire() aura()
T.eq(#WowStub.pendingTimers, 0, "off: nobody listens")
setting:SetValue(true)
newFire() aura()
setting:SetValue(false)
WowStub.RunTimers()
T.eq(box:IsShown(), false, "off during the three seconds")
setting:SetValue(true)
T.eq(atNewFire(), true, "on again")

-- hidden, missing and failing client functions: no box and no error (D-07)
local auras, position, moving = C_UnitAuras, UnitPosition, IsPlayerMoving
local function fails() error("restricted") end
st.secret = true
T.eq(atNewFire(), false, "secret values")
st.secret = false
C_UnitAuras = { GetPlayerAuraBySpellID = fails }
T.eq(atNewFire(), false, "failing effects")
C_UnitAuras = nil
T.eq(atNewFire(), false, "no effects at all")
C_UnitAuras, IsPlayerMoving = auras, fails
T.eq(atNewFire(), false, "failing movement")
IsPlayerMoving, UnitPosition = moving, fails
wait(1801)
T.eq(rest(), true, "a failing position is no position")
UnitPosition = position

T.eq(#WowStub.calls, calls, "nothing was sent")
T.eq(#WowStub.errors, 0, "no errors: " .. tostring(WowStub.errors[1]))

return T.failures()
