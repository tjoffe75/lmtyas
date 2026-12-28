-- The campfire effect is pretended here. Which effect the real client gives is only seen in the game.
local offer, library = LMTYASOfferFrame, LMTYASLibraryFrame
C_UnitAuras.GetPlayerAuraBySpellID = function(id)
  if id == ns.Campfire.EFFECTS[1] then return { spellId = id } end
end
local x, moving, combat = 0, false, false
UnitPosition = function() return x, 0, 0, 1 end
IsPlayerMoving = function() return moving end
InCombatLockdown = function() return combat end
local function rest(place)
  x = place or x
  for _, frame in ipairs({ GetFramesRegisteredForEvent("UNIT_AURA") }) do
    local run = frame:GetScript("OnEvent")
    if run and not frame:GetName() then pcall(run, frame, "UNIT_AURA", "player") end
  end
  wait(4)
end
local function pass(seconds) offer:GetScript("OnUpdate")(offer, seconds) end

ns.Lists.AddTonight("b:hogger")
rest(0)
check("the box comes at a fire", offer:IsShown())
pass(19)
check("the box is still there after 19 seconds", offer:IsShown())
pass(2)
check("the box is gone after 21 seconds", not offer:IsShown())
rest(0)
check("the same fire is not asked about again", not offer:IsShown())
rest(500)
check("another fire is asked about", offer:IsShown())
ns.Offer.chooseButton:Click()
check("Choose a story opens the library", library:IsShown() and not offer:IsShown())
rest(1000)
check("no box while a window is open", not offer:IsShown())
library:Hide()
moving = true
rest(1500)
check("no box while walking", not offer:IsShown())
moving, combat = false, true
rest(2000)
check("no box in combat", not offer:IsShown())
combat, ns.DB.ui.showOffer = false, false
ns.Offer.Apply()
rest(2500)
check("no box when the setting is off", not offer:IsShown())
ns.DB.ui.showOffer = true
ns.Offer.Apply()
rest(3000)
check("the box is back when the setting is on", offer:IsShown())
check("nothing was sent", #sent == 0)
