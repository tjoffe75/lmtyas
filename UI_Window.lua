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

local function clampSize(v, default, min, max)
  if not finite(v) then return default end
  if v < min then v = min end
  if finite(max) and max >= min and v > max then v = max end
  return v
end

-- Writes a frame's anchor and size into a store table.
local function saveGeometry(f, store)
  if type(store) ~= "table" then return end
  local point, _, relPoint, x, y = f:GetPoint(1)
  if point then
    store.point, store.relPoint, store.x, store.y = point, relPoint, x, y
  end
  store.w, store.h = f:GetWidth(), f:GetHeight()
end

-- SavedVariables are user-editable: validate everything before it reaches a frame call.
local function restoreGeometry(f, store, d)
  store = type(store) == "table" and store or {}
  local validPos = type(store.point) == "string" and Window.VALID_POINTS[store.point]
    and type(store.relPoint) == "string" and Window.VALID_POINTS[store.relPoint]
    and finite(store.x) and finite(store.y) and math.abs(store.x) < POS_LIMIT and math.abs(store.y) < POS_LIMIT
  local point, relPoint, x, y = d.point, d.point, d.x, d.y
  if validPos then point, relPoint, x, y = store.point, store.relPoint, store.x, store.y end
  local w = clampSize(store.w, d.w, d.minW, UIParent:GetWidth())
  local h = clampSize(store.h, d.h, d.minH, UIParent:GetHeight())
  f:ClearAllPoints()
  f:SetPoint(point, UIParent, relPoint, x, y)
  f:SetSize(w, h)
end

function Window:Save()
  saveGeometry(frame, ns.DB and ns.DB.ui)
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

function Window:Restore()
  local ui = ns.DB and ns.DB.ui
  if not ui then return end
  restoreGeometry(frame, ui, {
    point = DEFAULT_POINT, x = DEFAULT_X, y = DEFAULT_Y,
    w = ns.UI.DEFAULT_W, h = ns.UI.DEFAULT_H, minW = ns.UI.MIN_W, minH = ns.UI.MIN_H,
  })
  if ui.shown == true then ns.UI:Show() end
end

-- Movable, resizable extra window whose geometry lives in the table returned by getStore().
-- getStore is a function so nothing touches SavedVariables at file scope.
-- opts = { defaultW, defaultH, minW, minH }
function Window.Setup(f, getStore, opts)
  local d = {
    point = "CENTER", x = 0, y = 0,
    w = opts.defaultW, h = opts.defaultH, minW = opts.minW, minH = opts.minH,
  }
  f:SetMovable(true)
  f:SetResizable(true)
  f:SetResizeBounds(d.minW, d.minH)
  f:EnableMouse(true)
  f:SetClampedToScreen(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", f.StartMoving)
  f:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    saveGeometry(self, getStore())
  end)
  local g = CreateFrame("Button", nil, f)
  f.grip = g
  g:SetSize(16, 16)
  g:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -4, 4)
  g:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
  g:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
  g:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
  g:SetScript("OnMouseDown", function() f:StartSizing("BOTTOMRIGHT") end)
  g:SetScript("OnMouseUp", function()
    f:StopMovingOrSizing()
    saveGeometry(f, getStore())
  end)
  f:SetSize(d.w, d.h)
  f:SetPoint(d.point, UIParent, d.point, d.x, d.y)
  ns.Events:On("DB_READY", function() restoreGeometry(f, getStore(), d) end)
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
