local _, ns = ...

-- Windows that can be moved and resized, and that keep their place. Positions are saved here, per
-- account; the client would also save them, per character, and the two could disagree.
ns.Window = {}
local Window = ns.Window

Window.VALID_POINTS = {
  CENTER = true, TOP = true, BOTTOM = true, LEFT = true, RIGHT = true,
  TOPLEFT = true, TOPRIGHT = true, BOTTOMLEFT = true, BOTTOMRIGHT = true,
}

local POS_LIMIT = 10000

local finite = ns.Util.Finite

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

-- Makes a window movable and resizable, with its geometry in the table returned by getStore().
-- getStore is a function so nothing touches SavedVariables at file scope.
-- opts = { defaultW, defaultH, minW, minH, y, group }. y: how far above the middle it starts.
-- group: frames that share this place and size. WINDOW_MOVED (frame, resized) fires after a move.
function Window.Setup(f, getStore, opts)
  local d = {
    point = "CENTER", x = 0, y = opts.y or 0,
    w = opts.defaultW, h = opts.defaultH, minW = opts.minW, minH = opts.minH,
  }
  local function stop(resized)
    f:StopMovingOrSizing()
    saveGeometry(f, getStore())
    for _, other in pairs(opts.group or {}) do
      if other ~= f then restoreGeometry(other, getStore(), d) end
    end
    ns.Events:Fire("WINDOW_MOVED", f, resized)
  end
  ns.Style.Movable(f, function() stop(false) end)
  f:SetResizable(true)
  f:SetResizeBounds(d.minW, d.minH)
  local g = CreateFrame("Button", nil, f)
  f.grip = g
  g:SetSize(16, 16)
  g:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -4, 4)
  ns.Style.Grip(g)
  g:SetScript("OnMouseDown", function() f:StartSizing("BOTTOMRIGHT") end)
  g:SetScript("OnMouseUp", function() stop(true) end)
  f:SetSize(d.w, d.h)
  f:ClearAllPoints()
  f:SetPoint(d.point, UIParent, d.point, d.x, d.y)
  ns.Events:On("DB_READY", function() restoreGeometry(f, getStore(), d) end)
end

-- The prompter: its own place, and whether it was open.
local frame = ns.UI.frame
local loggingOut = false

Window.Setup(frame, function() return ns.DB.ui end, {
  defaultW = ns.UI.DEFAULT_W, defaultH = ns.UI.DEFAULT_H, minW = ns.UI.MIN_W, minH = ns.UI.MIN_H, y = 120,
})

ns.Events:On("WINDOW_MOVED", function(moved, resized)
  if moved == frame and resized then ns.UI:Relayout() end
end)

-- A teardown hide never overwrites what is remembered.
local function remember(shown)
  if not loggingOut and ns.DB.ui then ns.DB.ui.shown = shown end
end
frame:HookScript("OnShow", function() remember(true) end)
frame:HookScript("OnHide", function() remember(false) end)
ns.RegisterEvent("PLAYER_LOGOUT", function() loggingOut = true end)

ns.Events:On("DB_READY", function()
  if ns.DB.ui.shown == true then ns.UI:Show() end
end)
