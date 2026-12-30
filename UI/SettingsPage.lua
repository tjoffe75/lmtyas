local _, ns = ...
local Copy = ns.Copy
local Style = ns.Style
local S = ns.SettingsUI

-- The Settings page of the main window. It changes the same settings as the game's own options page
-- (UI/Settings.lua), so the two always agree. Every change applies at once. Never sends chat.
local PAD, CONTROL_W, ROW_PAD = 14, 230, 11

local frame = CreateFrame("Frame", "LMTYASSettingsFrame", UIParent)
S.frame = frame
Style.Window(frame, Copy.places.settings, true) -- see-through, so that the opacity shows as it is changed
ns.Main.Page("settings", frame, function() S:Open() end)

local scroll = Style.ScrollFrame(frame)
scroll:SetPoint("TOPLEFT", frame.Head, "BOTTOMLEFT", 1, -1)
scroll:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -24, 20)
local list = CreateFrame("Frame", nil, scroll)
list:SetSize(1, 1)
scroll:SetScrollChild(list)

local rows, refreshers = {}, {}
local layout, sample
S.controls = {} -- key -> what the tests and the simulator press

local function refresh()
  for _, fn in ipairs(refreshers) do fn() end
  layout() -- another text size makes the sample line higher or lower
end
S.RefreshPage = refresh

local function set(key, value)
  local setting = S.settings and S.settings[key]
  if setting then setting:SetValue(value) end
  refresh()
end
local function get(key)
  local setting = S.settings and S.settings[key]
  return setting and setting:GetValue()
end

local function newRow(title, help)
  local row = CreateFrame("Frame", nil, list)
  row.Label = Style.Text(row, Style.fonts.item)
  row.Label:SetPoint("TOPLEFT", row, "TOPLEFT", PAD, -ROW_PAD)
  row.Label:SetText(title)
  row.Help = Style.Text(row, Style.fonts.small, { wrap = true })
  row.Help:SetPoint("TOPLEFT", row.Label, "BOTTOMLEFT", 0, -3)
  row.Help:SetText(help)
  local rule = Style.Rule(row)
  rule:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", PAD, 0)
  rule:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -PAD, 0)
  rows[#rows + 1] = row
  return row
end

local function newButton(row, text, kind)
  return Style.TextButton(row, kind or "normal", text, { minW = 60 })
end

-- One button for each value; the one that is chosen is lit. They stand from the right edge.
local function choice(key, title, help, values)
  local row, before = newRow(title, help), nil
  local buttons = {}
  for i = #values, 1, -1 do
    local value = values[i][1]
    local b = newButton(row, values[i][2])
    if before then
      b:SetPoint("RIGHT", before, "LEFT", -4, 0)
    else
      b:SetPoint("TOPRIGHT", row, "TOPRIGHT", -PAD, -ROW_PAD)
    end
    b:SetScript("OnClick", function() set(key, value) end)
    buttons[value], before = b, b
  end
  refreshers[#refreshers + 1] = function()
    local now = get(key)
    for value, b in pairs(buttons) do b.lmtyasSetOn(value == now) end
  end
  S.controls[key] = buttons
end

local function onOff(key, title, help)
  choice(key, title, help, { { true, Copy.onLabel }, { false, Copy.offLabel } })
end

choice("textSize", Copy.textSizeLabel, Copy.textSizeHelp,
  { { "small", Copy.textSmall }, { "normal", Copy.textNormal }, { "large", Copy.textLarge } })
do -- a line in the size that is chosen, since the prompter is not in view here
  local row = rows[#rows]
  sample = Style.Text(row, Style.fonts.row)
  sample:SetPoint("TOPLEFT", row.Help, "BOTTOMLEFT", 0, -6)
  sample:SetText(Copy.textSizeSample)
end

do -- opacity: minus, the value, plus
  local row = newRow(Copy.opacityLabel, Copy.opacityHelp)
  local low, high = math.floor(Style.MIN_OPACITY * 100 + 0.5), math.floor(Style.MAX_OPACITY * 100 + 0.5)
  local more = Style.GlyphButton(row, "plus")
  more:SetPoint("TOPRIGHT", row, "TOPRIGHT", -PAD, -ROW_PAD - 2)
  local value = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  value:SetWidth(52)
  value:SetJustifyH("CENTER")
  value:SetPoint("RIGHT", more, "LEFT", -2, 0)
  local less = Style.GlyphButton(row, "minus")
  less:SetPoint("RIGHT", value, "LEFT", -2, 0)
  local function step(by)
    set("opacity", math.max(low, math.min(high, (get("opacity") or high) + by)))
  end
  less:SetScript("OnClick", function() step(-5) end)
  more:SetScript("OnClick", function() step(5) end)
  refreshers[#refreshers + 1] = function()
    local now = get("opacity") or high
    value:SetText(now .. "%")
    less:SetEnabled(now > low)
    more:SetEnabled(now < high)
  end
  S.controls.opacity = { less = less, more = more, value = value }
end

do -- Tell as: a menu, since there are many
  local row = newRow(Copy.tellAsLabel, Copy.tellAsHelp)
  local b = Style.MenuButton(row, "normal", false, function(_, root)
    for _, o in ipairs(ns.DB.stories and ns.Voice.TellAsOptions() or {}) do
      root:CreateRadio(o.label, function() return get("tellAs") == o.value end, function() set("tellAs", o.value) end)
    end
  end)
  b:SetHeight(22)
  b:SetPoint("TOPRIGHT", row, "TOPRIGHT", -PAD, -ROW_PAD)
  refreshers[#refreshers + 1] = function()
    local now = get("tellAs")
    for _, o in ipairs(ns.Voice.TellAsOptions()) do
      if o.value == now then b:SetText(o.label) end
    end
    Style.FitButton(b, 60)
  end
  S.controls.tellAs = b
end

onOff("emotes", Copy.emotesLabel, Copy.emotesHelp)
onOff("replies", Copy.repliesLabel, Copy.repliesHelp)
onOff("pace", Copy.paceLabel, Copy.paceHelp)
onOff("offer", Copy.offerLabel, Copy.offerHelp)
onOff("escape", Copy.escapeLabel, Copy.escapeHelp)
onOff("minimap", Copy.minimapLabel, Copy.minimapHelp)

local function action(key, title, help, label, run)
  local row = newRow(title, help)
  local b = newButton(row, label)
  b:SetPoint("TOPRIGHT", row, "TOPRIGHT", -PAD, -ROW_PAD)
  b:SetScript("OnClick", run)
  S.controls[key] = b
end
action("keys", Copy.menuKeys, Copy.keysHelp, Copy.openLabel, function() ns.OpenKeybindings() end)
action("reset", Copy.resetLabel, Copy.resetHelp, Copy.resetShort, function() ns.ResetAll() end)

-- Heights depend on how the texts wrap, so the rows are laid out when they are shown.
function layout()
  local w = frame:GetWidth() - 26
  local y = 4
  for _, row in ipairs(rows) do
    row.Help:SetWidth(math.max(120, w - CONTROL_W - PAD * 2))
    local h = ROW_PAD * 2 + row.Label:GetStringHeight() + 3 + row.Help:GetStringHeight()
    if sample:GetParent() == row then h = h + 6 + sample:GetStringHeight() end
    row:SetSize(w, h)
    row:ClearAllPoints()
    row:SetPoint("TOPLEFT", list, "TOPLEFT", 0, -y)
    y = y + h
  end
  list:SetSize(w, y)
end

frame:HookScript("OnShow", refresh)
frame:HookScript("OnSizeChanged", layout)

-- The one way in, for the tab, the slash command, the prompter's menu and the minimap button.
function S:Open()
  frame:Show()
  frame:Raise()
  return true
end

ns.SlashHandlers.settings = function() S:Open() end
