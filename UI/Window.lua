local _, ns = ...

-- One window at a time: the pages of the main window and the prompter stand in the same place, and
-- opening one closes the other. Each keeps its own size, since the prompter is small so that the
-- teller sees the fire. The place is the middle of the upper edge, which they share whatever their
-- size. It is saved here, per account; the client would also save it, per character, and the two
-- could disagree.
ns.Window = {}
local Window = ns.Window

Window.current = nil -- the frame that was opened last, also after it is closed
local frames = {}

Window.VALID_POINTS = {
  CENTER = true, TOP = true, BOTTOM = true, LEFT = true, RIGHT = true,
  TOPLEFT = true, TOPRIGHT = true, BOTTOMLEFT = true, BOTTOMRIGHT = true,
}

local POS_LIMIT = 10000
local DEFAULT_PLACE = { relPoint = "CENTER", x = 0, y = 335 }

local finite = ns.Util.Finite

local function clampSize(v, default, min, max)
  if not finite(v) then return default end
  if v < min then v = min end
  if finite(max) and max >= min and v > max then v = max end
  return v
end

-- The same place, told from the middle of the upper edge of a frame of size w x h.
local function fromTop(point, x, y, w, h)
  if point:find("LEFT") then x = x + w / 2 elseif point:find("RIGHT") then x = x - w / 2 end
  if point:find("BOTTOM") then y = y + h elseif not point:find("TOP") then y = y + h / 2 end
  return x, y
end

-- SavedVariables are user-editable: validate everything before it reaches a frame call.
local function validPlace(p)
  return type(p.point) == "string" and Window.VALID_POINTS[p.point]
    and type(p.relPoint) == "string" and Window.VALID_POINTS[p.relPoint]
    and finite(p.x) and finite(p.y) and math.abs(p.x) < POS_LIMIT and math.abs(p.y) < POS_LIMIT
end

local function savePlace(point, relPoint, x, y, w, h)
  local ui = ns.DB.ui
  ui.point, ui.relPoint = "TOP", relPoint
  ui.x, ui.y = fromTop(point, x, y, w, h)
end

local function restore(f)
  local d, size = f.lmtyasSize, f.lmtyasSize.store()
  local place = validPlace(ns.DB.ui) and ns.DB.ui or DEFAULT_PLACE
  f:ClearAllPoints()
  f:SetPoint("TOP", UIParent, place.relPoint, place.x, place.y)
  f:SetSize(clampSize(size.w, d.w, d.minW, UIParent:GetWidth()), clampSize(size.h, d.h, d.minH, UIParent:GetHeight()))
end

local function stop(f)
  f:StopMovingOrSizing()
  local size = f.lmtyasSize.store()
  size.w, size.h = f:GetWidth(), f:GetHeight()
  local point, _, relPoint, x, y = f:GetPoint(1)
  if point then savePlace(point, relPoint, x, y, size.w, size.h) end
  for _, other in ipairs(frames) do restore(other) end
  ns.Events:Fire("WINDOW_MOVED", f)
end

-- Until beta12 the prompter and the pages each had a place, from any corner. The prompter's is where
-- the window is now.
ns.Events:On("DB_READY", function()
  local ui = ns.DB.ui
  local old = type(ui.library) == "table" and ui.library or {}
  old.point, old.relPoint, old.x, old.y = nil, nil, nil, nil
  if not validPlace(ui) or ui.point == "TOP" then return end
  local UI = ns.UI
  savePlace(ui.point, ui.relPoint, ui.x, ui.y,
    clampSize(ui.w, UI.DEFAULT_W, UI.MIN_W, UIParent:GetWidth()), clampSize(ui.h, UI.DEFAULT_H, UI.MIN_H, UIParent:GetHeight()))
end)

-- Adds a frame to the window: movable, resizable, and shown alone. size = { w, h, minW, minH, store },
-- where store() returns the table that keeps w and h; a function, so that nothing touches
-- SavedVariables at file scope. WINDOW_MOVED (frame) fires after a move or a new size.
function Window.Setup(f, size)
  frames[#frames + 1] = f
  f.lmtyasSize = size
  ns.Style.Movable(f, stop)
  f:SetResizable(true)
  f:SetResizeBounds(size.minW, size.minH)
  local g = CreateFrame("Button", nil, f)
  f.grip = g
  g:SetSize(16, 16)
  g:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -4, 4)
  ns.Style.Grip(g)
  g:SetScript("OnMouseDown", function() f:StartSizing("BOTTOMRIGHT") end)
  g:SetScript("OnMouseUp", function() stop(f) end)
  f:SetSize(size.w, size.h)
  f:ClearAllPoints()
  f:SetPoint("TOP", UIParent, DEFAULT_PLACE.relPoint, DEFAULT_PLACE.x, DEFAULT_PLACE.y)
  f:HookScript("OnShow", function()
    Window.current = f
    for _, other in ipairs(frames) do
      if other ~= f then other:Hide() end
    end
  end)
  ns.Events:On("DB_READY", function() restore(f) end)
end

-- The prompter, and whether it was open.
local frame = ns.UI.frame
local loggingOut = false

Window.Setup(frame, {
  w = ns.UI.DEFAULT_W, h = ns.UI.DEFAULT_H, minW = ns.UI.MIN_W, minH = ns.UI.MIN_H,
  store = function() return ns.DB.ui end,
})

-- A teardown hide never overwrites what is remembered.
local function remember(shown)
  if not loggingOut and ns.DB.ui then ns.DB.ui.shown = shown end
end
frame:HookScript("OnShow", function() remember(true) end)
frame:HookScript("OnHide", function() remember(false) end)
ns.RegisterEvent("PLAYER_LOGOUT", function() loggingOut = true end)

-- Escape closes the frames that are named in UISpecialFrames. The teller can take the prompter out.
function Window.ApplyEscape()
  for i = #UISpecialFrames, 1, -1 do
    if UISpecialFrames[i] == "LMTYASMainFrame" then table.remove(UISpecialFrames, i) end
  end
  if ns.DB.ui.escapeCloses then tinsert(UISpecialFrames, "LMTYASMainFrame") end
end
ns.Events:On("DB_READY", function()
  if type(ns.DB.ui.escapeCloses) ~= "boolean" then ns.DB.ui.escapeCloses = true end
  Window.ApplyEscape()
end)

ns.Events:On("DB_READY", function()
  if ns.DB.ui.shown == true then ns.UI:Show() end
end)
