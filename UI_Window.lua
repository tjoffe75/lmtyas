local _, ns = ...

-- Resizable, restorable prompter window (D-06, D-20, PROMPT-05).
ns.Window = {}
local Window = ns.Window

Window.VALID_POINTS = {
  CENTER = true, TOP = true, BOTTOM = true, LEFT = true, RIGHT = true,
  TOPLEFT = true, TOPRIGHT = true, BOTTOMLEFT = true, BOTTOMRIGHT = true,
}

local DEFAULT_POINT, DEFAULT_X, DEFAULT_Y = "CENTER", 0, 120
local POS_LIMIT = 10000

local frame = ns.UI.frame
local loggingOut = false

frame:SetResizable(true)
frame:SetResizeBounds(ns.UI.MIN_W, ns.UI.MIN_H)

local function finite(v)
  return type(v) == "number" and v == v and math.abs(v) < math.huge
end

-- Resize grip in the bottom-right corner.
local grip = CreateFrame("Button", nil, frame)
Window.grip = grip
grip:SetSize(16, 16)
grip:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -4, 4)
grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")

function Window:Save()
  local ui = ns.DB and ns.DB.ui
  if not ui then return end
  local point, _, relPoint, x, y = frame:GetPoint(1)
  if point then
    ui.point, ui.relPoint, ui.x, ui.y = point, relPoint, x, y
  end
  ui.w, ui.h = frame:GetWidth(), frame:GetHeight()
end

grip:SetScript("OnMouseDown", function()
  frame:StartSizing("BOTTOMRIGHT")
end)
grip:SetScript("OnMouseUp", function()
  frame:StopMovingOrSizing()
  Window:Save()
  ns.UI:Relayout()
end)

frame:SetScript("OnDragStop", function(self)
  self:StopMovingOrSizing()
  Window:Save()
end)

local function clampSize(v, default, min, max)
  if not finite(v) then return default end
  if v < min then v = min end
  if finite(max) and max >= min and v > max then v = max end
  return v
end

-- SavedVariables are user-editable: validate everything before it reaches a frame call.
function Window:Restore()
  local ui = ns.DB and ns.DB.ui
  if not ui then return end
  local validPos = type(ui.point) == "string" and self.VALID_POINTS[ui.point]
    and type(ui.relPoint) == "string" and self.VALID_POINTS[ui.relPoint]
    and finite(ui.x) and finite(ui.y) and math.abs(ui.x) < POS_LIMIT and math.abs(ui.y) < POS_LIMIT
  local point, relPoint, x, y = DEFAULT_POINT, DEFAULT_POINT, DEFAULT_X, DEFAULT_Y
  if validPos then point, relPoint, x, y = ui.point, ui.relPoint, ui.x, ui.y end
  local w = clampSize(ui.w, ns.UI.DEFAULT_W, ns.UI.MIN_W, UIParent:GetWidth())
  local h = clampSize(ui.h, ns.UI.DEFAULT_H, ns.UI.MIN_H, UIParent:GetHeight())
  frame:ClearAllPoints()
  frame:SetPoint(point, UIParent, relPoint, x, y)
  frame:SetSize(w, h)
  if ui.shown == true then ns.UI:Show() end
end

-- Remember whether the window is open, but never let a teardown hide overwrite it.
frame:HookScript("OnShow", function()
  if not loggingOut and ns.DB and ns.DB.ui then ns.DB.ui.shown = true end
end)
frame:HookScript("OnHide", function()
  if not loggingOut and ns.DB and ns.DB.ui then ns.DB.ui.shown = false end
end)
ns.RegisterEvent("PLAYER_LOGOUT", function() loggingOut = true end)

ns.Events:On("DB_READY", function() Window:Restore() end)
