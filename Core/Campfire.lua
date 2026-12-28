local _, ns = ...

-- Knows when the teller rests at a campfire: a campfire effect is on the character and the character
-- stands or sits still (04.7 D-06). It fires CAMPFIRE_REST(place) and knows nothing about the offer.
-- place is { x, y, map } in yards, or nil where the client gives no position.
local Campfire = {}
ns.Campfire = Campfire

-- Spell ids on Forever, see 04.7-RESEARCH.md. Left out on purpose: Campfire Nearby (1283391) reaches
-- about 100 yards, and Camp Benefits (1229741) stays for an hour after leaving.
Campfire.EFFECTS = {
  1229739, 1289723, -- Welcoming Campfire: given for sitting at a fire
  1232234, 7353, 7358, -- Cozy Fire: close to a fire
}
Campfire.SETTLE = 3 -- seconds from the effect to the question

local active, waiting = false, false

-- The client may keep a value secret, and such a value cannot be compared or tested. A missing,
-- failing or secret answer is nil (D-07).
local function ask(fn, ...)
  if type(fn) ~= "function" then return nil end
  local ok, a, b, c, d = pcall(fn, ...)
  if not ok then return nil end
  if issecretvalue and (issecretvalue(a) or issecretvalue(b) or issecretvalue(d)) then return nil end
  return a, b, c, d
end

local function hasEffect()
  local get = C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID
  for _, id in ipairs(Campfire.EFFECTS) do
    if ask(get, id) then return true end
  end
  return false
end

local function place()
  local x, y, _, map = ask(UnitPosition, "player")
  if ns.Util.Finite(x) and ns.Util.Finite(y) then return { x = x, y = y, map = map } end
end

-- One timer at a time. Somebody who walks past is not asked; the next change of effects tries again.
local function onAura()
  if waiting or InCombatLockdown() or not hasEffect() then return end
  waiting = true
  C_Timer.After(Campfire.SETTLE, function()
    waiting = false
    if active and hasEffect() and ask(IsPlayerMoving) == false then
      ns.Events:Fire("CAMPFIRE_REST", place())
    end
  end)
end

-- Its own frame, because ns.RegisterEvent would hear the effects of every unit nearby.
local frame = CreateFrame("Frame")
frame:SetScript("OnEvent", function() ns.SafeCall(onAura) end)

function Campfire.SetActive(on)
  active = on == true
  if active then frame:RegisterUnitEvent("UNIT_AURA", "player") else frame:UnregisterEvent("UNIT_AURA") end
end
