local _, ns = ...
local Copy = ns.Copy

-- Shows stories as text with everything selected, ready for Ctrl+C (04.7 D-18, D-20). An addon
-- cannot reach the clipboard itself. The text can be selected but not changed.
local CopyText = {}
ns.CopyText = CopyText

CopyText.W, CopyText.H = 520, 380

local PAD, TOP, BUTTON_H, GAP = 16, -ns.Style.BAR_H - 10, 24, 8
local SCROLLBAR_W = 20

local frame = CreateFrame("Frame", "LMTYASCopyTextFrame", UIParent)
CopyText.frame = frame
frame:Hide()
ns.Style.Window(frame, Copy.copyAsText)
frame:SetFrameStrata("DIALOG")
frame:SetSize(CopyText.W, CopyText.H)
frame:SetPoint("CENTER")
frame:SetMovable(true)
frame:SetDontSavePosition(true)
frame:SetClampedToScreen(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart", frame.StartMoving)
frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
tinsert(UISpecialFrames, "LMTYASCopyTextFrame")

CopyText.help = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
CopyText.help:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD, TOP)
CopyText.help:SetPoint("RIGHT", frame, "RIGHT", -PAD, 0)
CopyText.help:SetJustifyH("LEFT")
CopyText.help:SetWordWrap(true)

local box = CreateFrame("Frame", nil, frame, "ScrollingEditBoxTemplate")
CopyText.box = box
box:SetPoint("TOPLEFT", CopyText.help, "BOTTOMLEFT", 0, -GAP)
box:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -(PAD + SCROLLBAR_W), PAD + BUTTON_H + GAP)
ns.Style.TextBox(box)
local bar = CreateFrame("EventFrame", nil, frame, "MinimalScrollBar")
bar:SetPoint("TOPLEFT", box, "TOPRIGHT", 4, 0)
bar:SetPoint("BOTTOMLEFT", box, "BOTTOMRIGHT", 4, 0)
ns.Style.ScrollThumb(bar)
if ScrollUtil and ScrollUtil.RegisterScrollBoxWithScrollBar and box:GetScrollBox() then
  ScrollUtil.RegisterScrollBoxWithScrollBar(box:GetScrollBox(), bar)
end

local function button(text, onClick)
  local b = CreateFrame("Button", nil, frame)
  ns.Style.Button(b, "normal")
  b:SetHeight(BUTTON_H)
  b:SetText(text)
  ns.Style.FitButton(b, 100)
  b:SetScript("OnClick", onClick)
  return b
end

local parts, part = {}, 1
local held = "" -- the text as the box gives it back

function CopyText:SelectAll()
  self.box:SetFocus()
  self.box:GetEditBox():HighlightText()
end

local function fill()
  box:SetText(parts[part] or "") -- also puts the top in view
  held = box:GetText()
end

-- Typing, cutting and Enter are undone. The client does not mark every one of them as typed, so
-- the text itself is compared.
box:RegisterCallback("OnTextChanged", function()
  if box:GetText() ~= held then
    fill()
    CopyText:SelectAll()
  end
end, CopyText)
box:RegisterCallback("OnEscapePressed", function() frame:Hide() end, CopyText)

local function showPart()
  fill()
  CopyText.partText:SetText(#parts > 1 and Copy.copyPartFmt:format(part, #parts) or "")
  CopyText.nextButton:SetShown(#parts > 1)
  CopyText:SelectAll()
end

CopyText.selectButton = button(Copy.copySelectAll, function() CopyText:SelectAll() end)
CopyText.selectButton:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", PAD, PAD)
CopyText.nextButton = button(Copy.copyNextPart, function()
  part = part % #parts + 1
  showPart()
end)
CopyText.nextButton:SetPoint("LEFT", CopyText.selectButton, "RIGHT", GAP, 0)
CopyText.partText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
CopyText.partText:SetPoint("LEFT", CopyText.nextButton, "RIGHT", GAP, 0)
CopyText.closeButton = button(Copy.closeLabel, function() frame:Hide() end)
CopyText.closeButton:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -PAD, PAD)

-- A backup can be big: a closed window keeps nothing.
frame:HookScript("OnHide", function()
  if frame:IsShown() then return end -- only a parent was hidden (Alt-Z, loading screen)
  parts, part = {}, 1
  fill()
end)

local function open(title, help, texts)
  frame.TitleText:SetText(title)
  CopyText.help:SetText(help)
  parts, part = texts, 1
  frame:Show()
  frame:Raise() -- it may be open already
  showPart()
end

function CopyText:ShowStory(id)
  local record = ns.Own.Get(id)
  if record then open(Copy.copyAsText, Copy.copyHelpOne, { ns.Share.Text(record) }) end
end

function CopyText:ShowAll()
  local records = {}
  for _, entry in ipairs(ns.Own.List()) do records[#records + 1] = ns.Own.Get(entry.id) end
  if #records > 0 then open(Copy.copyAll, Copy.copyHelpAll, ns.Share.Parts(records)) end
end
