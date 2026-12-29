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
scroll:SetPoint("TOPLEFT", frame, "TOPLEFT", 6, -Style.BAR_H - 38)
scroll:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -24, 8)
local list = CreateFrame("Frame", nil, scroll)
local LIST_W = WIDTH - 30
list:SetSize(LIST_W, 1)
scroll:SetScrollChild(list)

-- Narrows the list to what has these words.
local layout
local search = CreateFrame("EditBox", nil, frame, "SearchBoxTemplate")
Help.searchBox = search
search:SetHeight(22)
search:SetPoint("TOPLEFT", frame, "TOPLEFT", 14, -Style.BAR_H - 10)
search:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -14, -Style.BAR_H - 10)
search:SetAutoFocus(false)
Style.Input(search)
Style.SearchHint(search, Copy.helpSearch)
search:HookScript("OnTextChanged", function()
  if not frame:IsShown() then return end
  layout()
  scroll:SetVerticalScroll(0)
end)

local function label(owner, font, color)
  local fs = owner:CreateFontString(nil, "OVERLAY", font)
  fs:SetWidth(LIST_W - PAD * 2)
  fs:SetJustifyH("LEFT")
  fs:SetWordWrap(true)
  if color then ns.Util.SetColor(fs, color) end
  return fs
end

local nothing = label(list, "GameFontHighlightSmall", Style.MUTED_COLOR)
nothing:SetPoint("TOPLEFT", list, "TOPLEFT", PAD, -9)
nothing:SetText(Copy.helpNoMatch)

-- One entry of help: a button that writes it, and under it what it does. A grid has many buttons.
Help.rows, Help.anims, Help.races = {}, {}, {}
local parts, raceMore = {}, nil -- parts: top to bottom

local function writeButton(owner, text, what, token)
  local b = CreateFrame("Button", nil, owner)
  Style.Button(b, "normal")
  b:SetHeight(20)
  b:SetText(text)
  b:SetScript("OnClick", function() Import:Write(what, token) end)
  return b
end

local function slashWords(row)
  local words, out = { { "yell" } }, {}
  for _, token in ipairs(ns.Story.ANIM_TOKENS) do words[#words + 1] = { ns.Story.AnimWord(token), token } end
  table.sort(words, function(a, b) return a[1] < b[1] end)
  for _, w in ipairs(words) do
    local b = writeButton(row, "/" .. w[1], w[2] and "anim" or "yell", w[2])
    if w[2] then Help.anims[w[2]] = b else Help.yellButton = b end
    b.find = b:GetText() .. " " .. (w[2] and Copy.animActions[w[2]] or "")
    out[#out + 1] = b
  end
  return out
end

local function raceNames(row)
  local out = {}
  for _, key in ipairs(ns.Voice.VariantKeys()) do
    local b = writeButton(row, ns.Voice.FormatSuits({ key }), "race", key)
    Help.races[key] = b
    b.find = b:GetText()
    Style.Tooltip(b, b.find, function()
      return (b.lmtyasOn and Copy.tipRaceOnFmt or Copy.tipRaceNewFmt):format(b.find, b.find)
    end)
    out[#out + 1] = b
  end
  return out
end

local heading
for _, entry in ipairs(Copy.writeHelp) do
  if entry.heading then
    heading = entry.heading
    local fs = label(list, "GameFontHighlightSmall", Style.DIM_COLOR)
    fs:SetText(entry.heading)
    parts[#parts + 1] = { heading = fs }
  else
    local row = CreateFrame("Frame", nil, list)
    row:SetWidth(LIST_W)
    row.Text = label(row, "GameFontHighlightSmall", Style.MUTED_COLOR)
    row.Text:SetText(entry.text)
    local part = { row = row, find = heading .. (entry.grid and "" or " " .. entry.code .. " " .. entry.text) }
    if entry.grid then
      row.Text:SetPoint("TOPLEFT", row, "TOPLEFT", PAD, -4)
      part.buttons = entry.what == "anim" and slashWords(row) or raceNames(row)
      if entry.what == "race" then
        Help.raceLine = label(row, "GameFontHighlightSmall")
        Help.raceLine:SetWordWrap(false)
        raceMore = label(row, "GameFontHighlightSmall", Style.MUTED_COLOR)
        raceMore:SetText(Copy.raceMore)
      end
    else
      row.Button = writeButton(row, entry.code, entry.what)
      row.Button:SetPoint("TOPLEFT", row, "TOPLEFT", PAD, -5)
      row.Text:SetPoint("TOPLEFT", row.Button, "BOTTOMLEFT", 0, -3)
    end
    Help.rows[entry.what] = row
    parts[#parts + 1] = part
  end
end

-- Puts the buttons of a grid in rows from y down and returns where they end.
local function flow(row, buttons, y)
  local x = PAD
  for _, b in ipairs(buttons) do
    Style.FitButton(b)
    b:SetWidth(b:GetWidth() - 8)
    if x > PAD and x + b:GetWidth() > LIST_W - 2 then x, y = PAD, y + 23 end
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT", row, "TOPLEFT", x, -y)
    x = x + b:GetWidth() + 3
  end
  return y + 20
end

-- Heights depend on how the client wraps the texts, so the list is laid out when it is shown.
function layout()
  local y = 0
  local q = ns.Util.Trim(search:GetText() or ""):lower()
  local function has(text) return text:lower():find(q, 1, true) ~= nil end
  local above -- the heading of the next row that is shown
  for _, p in ipairs(parts) do
    local row, buttons = p.row, nil
    local shown = row and has(p.find)
    if row and p.buttons then
      buttons = {}
      for _, b in ipairs(p.buttons) do
        local on = shown or has(b.find)
        b:SetShown(on)
        if on then buttons[#buttons + 1] = b end
      end
      shown = #buttons > 0
    end
    if p.heading then
      above = p.heading
      above:Hide()
    else
      row:SetShown(shown)
    end
    if shown then
      if above then
        above:Show()
        above:ClearAllPoints()
        above:SetPoint("TOPLEFT", list, "TOPLEFT", PAD, -(y + 10))
        y = y + 10 + above:GetStringHeight() + 2
        above = nil
      end
      local h
      if p.buttons then
        h = 4 + row.Text:GetStringHeight() + 6
        if row == Help.rows.race then
          Help.raceLine:SetPoint("TOPLEFT", row, "TOPLEFT", PAD, -h)
          h = h + 12 + 6
        end
        h = flow(row, buttons, h) + 6
        if row == Help.rows.race then
          raceMore:SetPoint("TOPLEFT", row, "TOPLEFT", PAD, -h)
          h = h + raceMore:GetStringHeight() + 6
        end
      else
        Style.FitButton(row.Button)
        h = 5 + 20 + 3 + row.Text:GetStringHeight() + 5
      end
      row:SetHeight(h)
      row:ClearAllPoints()
      row:SetPoint("TOPLEFT", list, "TOPLEFT", 0, -y)
      y = y + h
    end
  end
  nothing:SetShown(y == 0)
  list:SetHeight(math.max(y, 30) + 4)
end

-- The race buttons speak of one line, at the cursor or nearest to it: which it is, and who has a
-- version of their own (lit). They can always be clicked.
function Help.UpdateRaces()
  if not frame:IsShown() then return end
  local eb = Import.box:GetEditBox()
  local words, used = ns.Write.RaceLine(Import.box:GetText() or "", eb and eb:GetCursorPosition() or 0)
  local line = Help.raceLine
  local why = not words and Copy.writeRefused[used]
  line:SetText(words and Copy.raceLineFmt:format(ns.Story.Sanitize(words)) or why or Copy.raceNoLine)
  ns.Util.SetColor(line, words and HIGHLIGHT_FONT_COLOR or Style.DIM_COLOR)
  for key, b in pairs(Help.races) do
    b.lmtyasSetOn(words ~= nil and used[key] ~= nil)
  end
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
Style.Button(button, "normal") -- with an outline: once closed, this is the only way back
button:SetHeight(20)
button:SetPoint("RIGHT", parent.CloseButton, "LEFT", -8, 0)
button:SetText(Copy.helpShow)
Style.FitButton(button)
Import.newButton:SetPoint("RIGHT", button, "LEFT", 0, 0)
parent.TitleText:ClearAllPoints() -- placed by Import:Resume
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
  button:SetText(on and Copy.helpHide or Copy.helpShow)
  Style.FitButton(button)
  Help.UpdateRaces()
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
Import.box:GetEditBox():HookScript("OnCursorChanged", Help.UpdateRaces)
