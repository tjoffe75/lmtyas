local _, ns = ...
local Copy = ns.Copy
local Style = ns.Style
local Import = ns.Import

-- Help beside the writing window: everything a story can hold, one line each. A click puts it in the
-- text (Core/Write.lua). Only the text box changes; nothing here ever sends chat.
local Help = {}
ns.WriteHelp = Help

local WIDTH, GAP, PAD = 270, 10, 8
local parent = Import.frame

local frame = CreateFrame("Frame", "LMTYASWriteHelpFrame", parent)
Help.frame = frame
frame:SetWidth(WIDTH)
Style.Window(frame, Copy.helpLabel)
frame:EnableMouse(true) -- it may lie over the preview
frame:Hide()

local scroll = Style.ScrollFrame(frame)
scroll:SetPoint("TOPLEFT", frame, "TOPLEFT", 6, -Style.BAR_H - 4)
scroll:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -24, 8)
local list = CreateFrame("Frame", nil, scroll)
local LIST_W = WIDTH - 30
list:SetSize(LIST_W, 1)
scroll:SetScrollChild(list)

local function label(owner, font, color)
  local fs = owner:CreateFontString(nil, "OVERLAY", font)
  fs:SetWidth(LIST_W - PAD * 2)
  fs:SetJustifyH("LEFT")
  fs:SetWordWrap(true)
  if color then ns.Util.SetColor(fs, color) end
  return fs
end

-- One line of help: what to write in gold, what it does under it.
Help.rows, Help.anims = {}, {}
local parts = {} -- top to bottom
for _, entry in ipairs(Copy.writeHelp) do
  if entry.heading then
    local fs = label(list, "GameFontHighlightSmall", Style.DIM_COLOR)
    fs:SetText(entry.heading)
    parts[#parts + 1] = { heading = fs }
  else
    local anim = entry.what == "anim"
    local row = CreateFrame(anim and "Frame" or "Button", nil, list)
    row:SetWidth(LIST_W)
    row.Code = label(row, "GameFontNormal")
    row.Code:SetPoint("TOPLEFT", row, "TOPLEFT", PAD, -5)
    row.Code:SetText(entry.code)
    row.Text = label(row, "GameFontHighlightSmall", Style.MUTED_COLOR)
    row.Text:SetPoint("TOPLEFT", row.Code, "BOTTOMLEFT", 0, -2)
    row.Text:SetText(entry.text)
    local part = { row = row }
    if anim then
      for _, token in ipairs(ns.Story.ANIM_TOKENS) do
        local b = CreateFrame("Button", nil, row)
        Style.Button(b, "normal")
        b:SetHeight(20)
        b:SetText("/" .. ns.Story.AnimWord(token))
        b:SetScript("OnClick", function() Import:Write("anim", token) end)
        Help.anims[token] = b
      end
      part.anims = true
    else
      local glow = Style.Glow(row)
      glow:Hide()
      row:SetScript("OnEnter", function() glow:Show() end)
      row:SetScript("OnLeave", function() glow:Hide() end)
      row:SetScript("OnClick", function() Import:Write(entry.what) end)
    end
    Help.rows[entry.what] = row
    parts[#parts + 1] = part
  end
end

-- Heights depend on how the client wraps the texts, so the list is laid out when it is shown.
local function layout()
  local y = 0
  for _, p in ipairs(parts) do
    if p.heading then
      p.heading:ClearAllPoints()
      p.heading:SetPoint("TOPLEFT", list, "TOPLEFT", PAD, -(y + 9))
      y = y + 9 + p.heading:GetStringHeight() + 2
    else
      local h = 5 + p.row.Code:GetStringHeight() + 2 + p.row.Text:GetStringHeight() + 6
      if p.anims then
        local x = PAD
        for _, token in ipairs(ns.Story.ANIM_TOKENS) do
          local b = Help.anims[token]
          Style.FitButton(b)
          b:SetWidth(b:GetWidth() - 8)
          if x > PAD and x + b:GetWidth() > LIST_W - 2 then x, h = PAD, h + 23 end
          b:ClearAllPoints()
          b:SetPoint("TOPLEFT", p.row, "TOPLEFT", x, -h)
          x = x + b:GetWidth() + 3
        end
        h = h + 26
      end
      p.row:SetHeight(h)
      p.row:ClearAllPoints()
      p.row:SetPoint("TOPLEFT", list, "TOPLEFT", 0, -y)
      y = y + h
    end
  end
  list:SetHeight(y + 4)
end

-- To the right of the window, or to the left, where there is room. With none it lies over the preview.
function Help.Dock()
  local left, right, screen = parent:GetLeft(), parent:GetRight(), UIParent:GetRight()
  local need = WIDTH + GAP
  frame:ClearAllPoints()
  if type(right) ~= "number" or type(screen) ~= "number" or right + need <= screen then
    frame:SetPoint("TOPLEFT", parent, "TOPRIGHT", GAP, 0)
    frame:SetPoint("BOTTOMLEFT", parent, "BOTTOMRIGHT", GAP, 0)
  elseif type(left) == "number" and left - need >= 0 then
    frame:SetPoint("TOPRIGHT", parent, "TOPLEFT", -GAP, 0)
    frame:SetPoint("BOTTOMRIGHT", parent, "BOTTOMLEFT", -GAP, 0)
  else
    frame:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -6, -Style.BAR_H - 6)
    frame:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -6, 60)
  end
  frame:SetFrameLevel(parent:GetFrameLevel() + 50)
end

-- Open until the teller closes it, and then closed until it is opened again.
local function store()
  local ui = ns.DB and ns.DB.ui
  if not ui then return {} end
  if type(ui.import) ~= "table" then ui.import = {} end
  return ui.import
end

local button = CreateFrame("Button", nil, parent)
Help.button = button
Style.Button(button, "secondary")
button:SetHeight(20)
button:SetPoint("RIGHT", parent.CloseButton, "LEFT", -4, 0)
button:SetText(Copy.helpLabel)
Style.FitButton(button)
Style.Tooltip(button, function() return Copy.helpLabel end, function() return Copy.tipHelpBody end)

-- A pasted backup is only read, so there is nothing to write and no help.
function Help.Update()
  local one = Import.plan == nil
  button:SetShown(one)
  local on = one and store().helpClosed ~= true
  if on then
    Help.Dock()
    layout()
  end
  frame:SetShown(on)
end

function Help.SetOpen(open)
  store().helpClosed = not open or nil
  Help.Update()
end

button:SetScript("OnClick", function() Help.SetOpen(not frame:IsShown()) end)
frame.CloseButton:SetScript("OnClick", function() Help.SetOpen(false) end)

local function redock()
  if frame:IsShown() then Help.Dock() end
end
parent:HookScript("OnShow", Help.Update)
parent:HookScript("OnDragStop", redock)
parent.grip:HookScript("OnMouseUp", redock)
