local _, ns = ...

-- Native minimap button (no LibDBIcon/LibDataBroker). It only opens and closes the
-- prompter, opens the options on right-click, and never sends anything.
ns.MinimapButton = { DEFAULT_ANGLE = 225 }
local MB = ns.MinimapButton

if not Minimap then return end

local HIDDEN_MSG = "lmtyas: minimap button hidden. Type /lmtyas minimap to show it again."
local SHOWN_MSG = "lmtyas: minimap button shown."
local RADIUS_PAD = 5

local button = CreateFrame("Button", "LMTYASMinimapButton", Minimap)
MB.button = button
button:SetSize(31, 31)
button:SetFrameStrata("MEDIUM")
button:SetFrameLevel(8)
button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
button:RegisterForDrag("LeftButton")

local background = button:CreateTexture(nil, "BACKGROUND")
background:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
background:SetSize(20, 20)
background:SetPoint("CENTER", button, "CENTER", 0, 1)
local icon = button:CreateTexture(nil, "ARTWORK")
icon:SetTexture("Interface\\Icons\\INV_Misc_Book_09")
icon:SetSize(20, 20)
icon:SetPoint("CENTER", button, "CENTER", 0, 1)
local border = button:CreateTexture(nil, "OVERLAY")
border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
border:SetSize(53, 53)
border:SetPoint("TOPLEFT", button, "TOPLEFT", 0, 0)
button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

function MB.AngleFor(dx, dy)
  return math.deg(math.atan2(dy, dx)) % 360
end

local function validAngle()
  local a = ns.DB and ns.DB.minimap and ns.DB.minimap.angle
  if type(a) == "number" and a == a and math.abs(a) < math.huge then return a end
  return MB.DEFAULT_ANGLE
end

local function place(angle)
  local r = Minimap:GetWidth() / 2 + RADIUS_PAD
  local rad = math.rad(angle)
  button:ClearAllPoints()
  button:SetPoint("CENTER", Minimap, "CENTER", math.cos(rad) * r, math.sin(rad) * r)
end

function MB:UpdatePosition()
  place(validAngle())
end

function MB:SetHidden(hidden)
  if hidden then button:Hide() else button:Show() end
end

local function cursorAngle()
  local cx, cy = Minimap:GetCenter()
  local scale = Minimap:GetEffectiveScale()
  local mx, my = GetCursorPosition()
  return MB.AngleFor(mx / scale - cx, my / scale - cy)
end

button:SetScript("OnDragStart", function()
  button:SetScript("OnUpdate", function() place(cursorAngle()) end)
end)
button:SetScript("OnDragStop", function()
  button:SetScript("OnUpdate", nil)
  local angle = cursorAngle()
  place(angle)
  if ns.DB and ns.DB.minimap then ns.DB.minimap.angle = angle end
end)
button:SetScript("OnClick", function(_, mouseButton)
  if mouseButton == "RightButton" then
    if ns.SettingsUI and ns.SettingsUI.Open then ns.SettingsUI:Open() end
  else
    ns.UI:Toggle()
  end
end)
button:SetScript("OnEnter", function()
  GameTooltip:SetOwner(button, "ANCHOR_LEFT")
  GameTooltip:SetText("Let Me Tell You A Story")
  GameTooltip:AddLine("Left-click to open or close the teleprompter.")
  GameTooltip:AddLine("Right-click to open the options. Drag to move.")
  GameTooltip:Show()
end)
button:SetScript("OnLeave", function() GameTooltip:Hide() end)

ns.Events:On("DB_READY", function()
  MB:SetHidden(ns.DB.minimap.hide == true)
  MB:UpdatePosition()
end)

ns.SlashHandlers.minimap = function()
  local hide = true
  if ns.DB.minimap.hide == true then hide = false end
  ns.DB.minimap.hide = hide
  MB:SetHidden(hide)
  if ns.SettingsUI and ns.SettingsUI.minimap then ns.SettingsUI.minimap:NotifyUpdate() end
  print(hide and HIDDEN_MSG or SHOWN_MSG)
end
