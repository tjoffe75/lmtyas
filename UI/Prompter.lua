local _, ns = ...

ns.UI = {}
local UI = ns.UI

-- Named layout constants (IN-04).
UI.DEFAULT_W = 420
UI.DEFAULT_H = 380
UI.MIN_W = 360
UI.MIN_H = 240
UI.PAD = 16
UI.ANCHOR = 0.33 -- the current row sits about one third from the top of the list
UI.ROW_MIN = 20
UI.ROW_GAP = 2
UI.BADGE_W = 48
UI.BADGE_GAP = 8
UI.FLAG_H = 14
UI.ROW_VPAD = 8
UI.ROW_FALLBACK_W = 300
UI.SCROLLBAR_W = 20
UI.BUTTON_H = 28
UI.STATUS_ROW_H = 20 -- status text and the Rehearse toggle
UI.REHEARSE_W = 80 -- fits "Rehearse" and "End rehearsal"
UI.BANNER_H = 20
UI.PASSED_ALPHA = 0.45
UI.EDIT_EXTENT = 96
UI.EDIT_W = 40
UI.EDIT_H = 18
-- Header budget at MIN_W: title | Background | gear | Library | counter. Title keeps >= TITLE_MIN_W.
UI.TITLE_MIN_W = 80
UI.COUNTER_MAX_W = 56 -- estimate for "99 / 99+"
UI.HEADER_LIBRARY_W = 52
UI.HEADER_GEAR_W = 18
UI.HEADER_BUTTON_H = 18

local PAD = UI.PAD
local TOP = -28 - 16 -- below the 28 px title bar plus padding
local HEADER_H = 20
local BUTTON_Y = PAD + UI.STATUS_ROW_H + 8
local LIST_BOTTOM = BUTTON_Y + UI.BUTTON_H + 8

local frame = CreateFrame("Frame", "LMTYASMainFrame", UIParent)
UI.frame = frame
UI.offersNext = false
-- Action bars and most HUD frames are MEDIUM; HIGH keeps the teleprompter above them. Library,
-- Import and the library sheet viewer stay DIALOG so windows opened from here appear above it;
-- StaticPopups, menus and tooltips stay above too. HIGH + toplevel matches the Blizzard
-- SettingsPanel, so clicking either window brings it to the front. The docked Background sheet is
-- a child and follows this strata. Never read strata from Blizzard frames (secrets on 1.60.1).
frame:SetFrameStrata("HIGH")
frame:SetToplevel(true)
ns.Style.Window(frame, "Let Me Tell You A Story")
frame:SetSize(UI.DEFAULT_W, UI.DEFAULT_H)
frame:SetPoint("CENTER", 0, 120)
frame:SetMovable(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart", frame.StartMoving)
frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
frame:SetClampedToScreen(true)
if frame.TitleText then
  frame.TitleText:SetText("Let Me Tell You A Story")
end
tinsert(UISpecialFrames, "LMTYASMainFrame")

-- Header reads: title | Background | gear | Library | counter. UI_Sheet adds the Background button
-- and re-anchors the title to it. Budget at MIN_W 360: title keeps >= TITLE_MIN_W (80 px).
-- Header buttons use fixed widths and 10 px labels instead of widening the window.
local headerSecondaryFont
function UI.CompactHeaderButton(btn)
  if btn.lmtyasKind == "secondary" then
    if not headerSecondaryFont then
      headerSecondaryFont = CreateFont("LMTYASHeaderSecondaryFont")
      if _G.GameFontNormalSmall then headerSecondaryFont:CopyFontObject(_G.GameFontNormalSmall) end
      -- Same muted label colour as Style.fonts.secondary (UI/Style.lua).
      headerSecondaryFont:SetTextColor(0.784, 0.749, 0.682)
    end
    btn:SetNormalFontObject(headerSecondaryFont)
  elseif _G.GameFontNormalSmall then
    btn:SetNormalFontObject(_G.GameFontNormalSmall)
  end
  if _G.GameFontHighlightSmall then btn:SetHighlightFontObject(_G.GameFontHighlightSmall) end
  if _G.GameFontDisableSmall then btn:SetDisabledFontObject(_G.GameFontDisableSmall) end
end

-- Header: story title on the left, "pos / total" counter on the right.
UI.counterText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
UI.counterText:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -PAD, TOP)
UI.counterText:SetJustifyH("RIGHT")

-- Library button lives in the header (the bottom bar is full at MIN_W).
UI.libraryButton = CreateFrame("Button", nil, frame)
ns.Style.Button(UI.libraryButton, "normal")
UI.libraryButton:SetSize(UI.HEADER_LIBRARY_W, UI.HEADER_BUTTON_H)
UI.CompactHeaderButton(UI.libraryButton)
UI.libraryButton:SetPoint("RIGHT", UI.counterText, "LEFT", -8, 0)
UI.libraryButton:SetText("Library")
UI.libraryButton:SetScript("OnClick", function() ns.LibraryUI:Toggle() end)
ns.Style.Tooltip(UI.libraryButton, function() return ns.Copy.tipLibraryTitle end,
  function() return ns.Copy.tipLibraryBody end, "ANCHOR_BOTTOM")

-- Gear: settings and key bindings, through the same openers as the slash commands (04.4 D-15).
UI.gearButton = ns.Style.MenuButton(frame, "secondary", false, function(_, root)
  root:CreateButton(ns.Copy.menuSettings, function() ns.SlashHandlers.settings() end)
  root:CreateButton(ns.Copy.menuKeys, function() ns.OpenKeybindings() end)
end)
UI.gearButton:SetSize(UI.HEADER_GEAR_W, UI.HEADER_BUTTON_H)
UI.gearButton:SetPoint("RIGHT", UI.libraryButton, "LEFT", -4, 0)
UI.gearIcon = UI.gearButton:CreateTexture(nil, "ARTWORK")
UI.gearIcon:SetSize(12, 12)
UI.gearIcon:SetPoint("CENTER")
ns.Style.SetIcon(UI.gearIcon, "questlog-icon-setting", "Interface\\Buttons\\UI-OptionsButton")
ns.Style.Tooltip(UI.gearButton, function() return ns.Copy.tipGearTitle end,
  function() return ns.Copy.tipGearBody end)

UI.titleText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
UI.titleText:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD, TOP)
UI.titleText:SetPoint("RIGHT", UI.gearButton, "LEFT", -8, 0)
UI.titleText:SetHeight(HEADER_H)
UI.titleText:SetJustifyH("LEFT")
UI.titleText:SetWordWrap(false)
UI.titleText:SetMaxLines(1)

-- Hover-only hit frames: full title when truncated, and what the counter's "+" means.
local function hitFrame(fs)
  local hit = CreateFrame("Frame", nil, frame)
  hit:SetAllPoints(fs)
  hit:SetMouseClickEnabled(false)
  hit:SetMouseMotionEnabled(true)
  return hit
end
UI.titleHit = hitFrame(UI.titleText)
ns.Style.Tooltip(UI.titleHit, function()
  if UI.titleText:IsTruncated() then return UI.titleText:GetText() end
end, nil, "ANCHOR_BOTTOM")
UI.counterHit = hitFrame(UI.counterText)
ns.Style.Tooltip(UI.counterHit, function()
  local state = ns.Player:State()
  if not state or not state.storyId then return nil end
  if state.choice then return ns.Copy.tipCounterChoiceTitle end
  return ns.Copy.tipCounterTitle:format(state.pos, state.sendableTotal)
end, function()
  local state = ns.Player:State()
  if not state or not state.storyId then return nil end
  return state.choice and ns.Copy.tipCounterChoiceBody or ns.Copy.tipCounterBody
end, "ANCHOR_BOTTOM")

-- Status row at the bottom (text, then the Rehearse toggle), button bar above it, list in between.
UI.rehearseButton = CreateFrame("Button", nil, frame)
ns.Style.Button(UI.rehearseButton, "secondary")
UI.rehearseButton:SetSize(UI.REHEARSE_W, UI.HEADER_BUTTON_H)
UI.CompactHeaderButton(UI.rehearseButton)
UI.rehearseButton:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -PAD, PAD)
UI.rehearseButton:SetText("Rehearse")
UI.rehearseButton:SetScript("OnClick", function() LMTYAS_ToggleRehearsal() end)
ns.Style.Tooltip(UI.rehearseButton, function() return UI.rehearseButton:GetText() end, function()
  local state = ns.Player:State()
  if not state or not state.storyId then return ns.Copy.tipRestartNoStory end
  return state.rehearsing and ns.Copy.tipEndRehearsalBody or ns.Copy.tipRehearseBody
end)

UI.statusText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
UI.statusText:SetPoint("LEFT", frame, "BOTTOMLEFT", PAD, PAD + UI.HEADER_BUTTON_H / 2)
UI.statusText:SetPoint("RIGHT", UI.rehearseButton, "LEFT", -8, 0)
UI.statusText:SetJustifyH("LEFT")
UI.statusText:SetWordWrap(false)
UI.statusText:SetMaxLines(1)
-- Hover for the full explanation; motion only, so the window still drags.
UI.statusHit = CreateFrame("Frame", nil, frame)
UI.statusHit:SetAllPoints(UI.statusText)
UI.statusHit:SetMouseClickEnabled(false)
UI.statusHit:SetMouseMotionEnabled(true)
ns.Style.Tooltip(UI.statusHit, nil, function()
  return UI.statusFull or (UI.statusText:IsTruncated() and UI.statusText:GetText()) or nil
end, "ANCHOR_BOTTOM")

-- Bottom row at MIN_W 360: Back 48 | Send 156 | Skip 48 | Restart 64, with 4 px gaps. Send takes
-- whatever width is left, so it grows with the window.
UI.NAV_W = 48
UI.RESTART_W = 64
UI.BUTTON_GAP = 4
UI.KEY_GAP = 6 -- between the Send label and its key
UI.SEND_INSET = 16 -- room kept free inside Send, both sides together

UI.prevButton = CreateFrame("Button", nil, frame)
ns.Style.Button(UI.prevButton, "normal")
UI.prevButton:SetSize(UI.NAV_W, UI.BUTTON_H)
UI.prevButton:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", PAD, BUTTON_Y)
UI.prevButton:SetText("Back")

UI.sendButton = CreateFrame("Button", "LMTYASSendButton", frame)
ns.Style.Button(UI.sendButton, "primary")
UI.sendButton:SetHeight(UI.BUTTON_H)
UI.sendButton:SetPoint("LEFT", UI.prevButton, "RIGHT", UI.BUTTON_GAP, 0)
UI.sendButton:SetText("Send next line")
UI.sendButton:RegisterForClicks("LeftButtonUp")

UI.skipButton = CreateFrame("Button", nil, frame)
ns.Style.Button(UI.skipButton, "normal")
UI.skipButton:SetSize(UI.NAV_W, UI.BUTTON_H)
UI.skipButton:SetText("Skip")

UI.restartButton = CreateFrame("Button", nil, frame)
ns.Style.Button(UI.restartButton, "secondary")
UI.restartButton:SetSize(UI.RESTART_W, UI.BUTTON_H)
UI.restartButton:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -PAD, BUTTON_Y)
UI.restartButton:SetText("Restart")
UI.skipButton:SetPoint("RIGHT", UI.restartButton, "LEFT", -UI.BUTTON_GAP, 0)
UI.sendButton:SetPoint("RIGHT", UI.skipButton, "LEFT", -UI.BUTTON_GAP, 0)

-- The bound key beside the Send label (04.3 D-13), so the teller need not hover to find it.
UI.sendKeyText = UI.sendButton:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
UI.sendKeyText:SetTextColor(ns.Style.MUTED_COLOR.r, ns.Style.MUTED_COLOR.g, ns.Style.MUTED_COLOR.b)
UI.sendKeyText:SetWordWrap(false)
UI.sendKeyText:SetPoint("LEFT", UI.sendButton:GetFontString(), "RIGHT", UI.KEY_GAP, 0)
UI.sendKeyText:Hide()

-- Shows the key when Send can be pressed and both texts fit; the label itself is never cut.
function UI:UpdateSendKey()
  local Copy = ns.Copy
  if not Copy then return end -- Entry.lua loads after this file
  local button, keyText = self.sendButton, self.sendKeyText
  local label = button:GetFontString()
  local key = GetBindingKey("LMTYAS_SEND_NEXT")
  keyText:SetText(key and Copy.keyOnSendFmt:format(GetBindingText(key, true)) or Copy.noKeyShort)
  local extra = UI.KEY_GAP + keyText:GetStringWidth()
  local show = button:IsEnabled() and not self.offersNext and label:GetStringWidth() + extra <= button:GetWidth() - UI.SEND_INSET
  keyText:SetShown(show)
  -- Centre label and key as a pair.
  label:ClearAllPoints()
  label:SetPoint("CENTER", button, "CENTER", show and -extra / 2 or 0, 0)
end

-- Tooltips on the bottom row. Bodies read Player state at hover time and explain disabled buttons.
do
  local function noStory(state) return not state or not state.storyId end
  ns.Style.Tooltip(UI.prevButton, function() return ns.Copy.tipPrevTitle end, function()
    local state = ns.Player:State()
    if noStory(state) then return ns.Copy.tipRestartNoStory end
    if ns.Player.PrevSendable(state.index) == nil then return ns.Copy.tipPrevAtStart end
    return ns.Copy.tipPrevBody
  end)
  ns.Style.Tooltip(UI.skipButton, function() return ns.Copy.tipSkipTitle end, function()
    local state = ns.Player:State()
    if noStory(state) then return ns.Copy.tipRestartNoStory end
    if state.finished then return ns.Copy.tipSkipFinished end
    return ns.Copy.tipSkipBody
  end)
  -- Send: state-specific text, plus the live bound key (never cached) in every state.
  local function keyLine()
    local k1 = GetBindingKey("LMTYAS_SEND_NEXT")
    if k1 then return ns.Copy.keyFmt:format(GetBindingText(k1)) end
    return ns.Copy.noKey
  end
  ns.Style.Tooltip(UI.sendButton, function()
    local state = ns.Player:State()
    if noStory(state) then return ns.Copy.tipSendNoStoryTitle end
    if state.choice then return ns.Copy.tipSendChoiceTitle end
    if state.rehearsing then return state.finished and ns.Copy.rehearsalDoneLabel or ns.Copy.rehearseLineLabel end
    if state.finished then return ns.Copy.nextStoryLabel end
    return ns.Copy.tipSendTitle
  end, function()
    local state = ns.Player:State()
    local body
    if noStory(state) then
      body = ns.Copy.tipSendNoStoryBody
    elseif state.choice then
      body = ns.Copy.tipSendChoiceBody
    elseif state.rehearsing then
      body = state.finished and ns.Copy.tipRehearsalDoneBody or ns.Copy.tipRehearseLineBody
    elseif state.finished then
      return ns.Copy.tipNextStoryBody -- no key line: the key does nothing here
    else
      body = ns.Copy.tipSendBody
    end
    return body .. "\n" .. keyLine()
  end)
  ns.Style.Tooltip(UI.restartButton, function() return ns.Copy.tipRestartTitle end, function()
    local state = ns.Player:State()
    if noStory(state) then return ns.Copy.tipRestartNoStory end
    return state.rehearsing and ns.Copy.tipRestartRehearsalBody or ns.Copy.tipRestartBody
  end)
end

-- Banner under the header, only while rehearsing (04.3 D-12). It takes its height from the list.
local LIST_TOP = TOP - HEADER_H - 8
UI.rehearsalBanner = CreateFrame("Frame", nil, frame)
UI.rehearsalBanner:SetHeight(UI.BANNER_H)
UI.rehearsalBanner:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD, LIST_TOP)
UI.rehearsalBanner:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -PAD, LIST_TOP)
do
  local banner = UI.rehearsalBanner
  local border = banner:CreateTexture(nil, "BACKGROUND", nil, 0)
  border:SetAllPoints(banner)
  border:SetColorTexture(0.541, 0.416, 0.227, 1)
  local fill = banner:CreateTexture(nil, "BACKGROUND", nil, 1)
  fill:SetPoint("TOPLEFT", banner, "TOPLEFT", 1, -1)
  fill:SetPoint("BOTTOMRIGHT", banner, "BOTTOMRIGHT", -1, 1)
  fill:SetColorTexture(0.141, 0.102, 0.063, 1)
  UI.bannerTitle = banner:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  UI.bannerTitle:SetPoint("LEFT", banner, "LEFT", 8, 0)
  UI.bannerText = banner:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  UI.bannerText:SetPoint("LEFT", UI.bannerTitle, "RIGHT", 8, 0)
  local c = ns.Style.MUTED_COLOR
  UI.bannerText:SetTextColor(c.r, c.g, c.b)
  banner:Hide()
end

UI.list = CreateFrame("Frame", nil, frame, "WowScrollBoxList")
local function anchorList(top)
  UI.list:ClearAllPoints()
  UI.list:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD, top)
  UI.list:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -(PAD + UI.SCROLLBAR_W), LIST_BOTTOM)
end
anchorList(LIST_TOP)
UI.scrollBar = CreateFrame("EventFrame", nil, frame, "MinimalScrollBar")
UI.scrollBar:SetPoint("TOPLEFT", UI.list, "TOPRIGHT", 4, 0)
UI.scrollBar:SetPoint("BOTTOMLEFT", UI.list, "BOTTOMRIGHT", 4, 0)
UI.view = CreateScrollBoxListLinearView(0, 0, 0, 0, UI.ROW_GAP)
ScrollUtil.InitScrollBoxListWithScrollBar(UI.list, UI.scrollBar, UI.view)
ns.Style.ScrollThumb(UI.scrollBar)

-- Hidden FontString that measures wrapped row text for the extent calculator.
UI.measure = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
UI.measure:SetFontObject(ns.Style.fonts.row)
UI.measure:SetWordWrap(true)
UI.measure:Hide()

local function textWidth()
  local w = UI.list:GetWidth()
  if not w or w <= 0 then return UI.ROW_FALLBACK_W end
  return math.max(w - UI.BADGE_W - UI.BADGE_GAP - 4, 40)
end

local function setColor(fs, c)
  fs:SetTextColor(c.r, c.g, c.b)
end

-- Only the current say/emote row can be edited (D-09, D-11).
local function isEditable(i, r)
  if not r or r.kind == "choice" then return false end
  return (r.kind == "say" or r.kind == "emote") and ns.Player.RowPhase(i) == "current"
end

-- Text shown for a choice row (prompt, plus the picked label once resolved) or an option element.
local function choiceText(r)
  local text = ns.Story.Sanitize(r.prompt or r.text or "")
  if r.picked and r.options and r.options[r.picked] then
    text = text .. "  -> " .. ns.Story.Sanitize(r.options[r.picked])
  end
  return text
end

local function optionText(element)
  return element.option .. ". " .. ns.Story.Sanitize(element.label or "")
end

-- What a click on this row does, or nil when it does nothing (04.4 D-03).
local function rowHint(row)
  local Copy = ns.Copy
  if row.optionIndex then return Copy.hintPick:format(row.optionIndex) end
  if not row.dataIndex or row.dataIndex == UI.editingIndex then return nil end
  local target = ns.Player:JumpTarget(row.dataIndex)
  if not target then return nil end
  if target.action == "unpick" then return Copy.hintRepick end
  return target.choice and Copy.hintChoice or Copy.hintMove:format(target.pos)
end

-- Row initializer: badge, wrapped text, byte flag and a highlight for the current row.
UI.view:SetElementInitializer("Button", function(row, element)
  if not row.lmtyasInit then
    row.lmtyasInit = true
    row.Badge = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    row.Badge:SetPoint("TOPLEFT", row, "TOPLEFT", 0, -4)
    row.Badge:SetWidth(UI.BADGE_W)
    row.Badge:SetJustifyH("LEFT")
    row.Text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.Text:SetPoint("TOPLEFT", row, "TOPLEFT", UI.BADGE_W + UI.BADGE_GAP, -4)
    row.Text:SetPoint("TOPRIGHT", row, "TOPRIGHT", -4, -4)
    row.Text:SetWordWrap(true)
    row.Text:SetJustifyH("LEFT")
    row.Text:SetJustifyV("TOP")
    row.Tag = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.Tag:SetWordWrap(false)
    row.Tag:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -4, 2)
    row.Tag:SetJustifyH("RIGHT")
    row.Flag = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.Flag:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -4, 2)
    row.Flag:SetJustifyH("RIGHT")
    row.EditButton = CreateFrame("Button", nil, row)
    ns.Style.Button(row.EditButton, "normal")
    row.EditButton:SetSize(UI.EDIT_W, UI.EDIT_H)
    row.EditButton:SetPoint("TOPRIGHT", row, "TOPRIGHT", -2, -2)
    row.EditButton:SetText(ns.Copy.editLabel)
    row.EditButton:SetScript("OnClick", function()
      if row.dataIndex then UI:BeginEdit(row.dataIndex) end
    end)
    ns.Style.Tooltip(row.EditButton, function() return ns.Copy.tipEditTitle end,
      function() return ns.Copy.tipEditBody end)
    row.Highlight = ns.Style.Glow(row)
    ns.Style.HoverWash(row)
    row:HookScript("OnEnter", function(self)
      local text = rowHint(self)
      if text then UI:ShowHint(self, text) end
    end)
    row:HookScript("OnLeave", function(self) UI:HideHint(self) end)
    -- Clicking a row only moves the cursor; it never sends (D-03).
    row:RegisterForClicks("LeftButtonUp")
    row:SetScript("OnClick", function(self)
      if self.optionIndex then
        LMTYAS_Choose(self.optionIndex)
      elseif self.dataIndex then
        ns.Player:JumpTo(self.dataIndex)
      end
    end)
  end

  UI:HideHint(row) -- the row may be reused for another line under the pointer
  -- Every call: a text-size change reflows reinitialized rows.
  row.Text:SetFontObject(ns.Style.fonts.row)
  row.Badge:SetFontObject(ns.Style.fonts.badge)
  row.Badge:SetWidth(UI.BADGE_W)
  row.dataIndex = element.index
  row.optionIndex = element.option
  if element.option then
    -- Tail option row (D-09): numbered, clickable, never sends (D-10).
    row.Badge:SetText(tostring(element.option))
    row.Text:SetText(optionText(element))
    row.EditButton:Hide()
    row.Text:Show()
    row.Text:ClearAllPoints()
    row.Text:SetPoint("TOPLEFT", row, "TOPLEFT", UI.BADGE_W + UI.BADGE_GAP, -4)
    row.Text:SetPoint("TOPRIGHT", row, "TOPRIGHT", -4, -4)
    setColor(row.Text, HIGHLIGHT_FONT_COLOR)
    setColor(row.Badge, NORMAL_FONT_COLOR)
    row.Highlight:Show()
    row.Flag:SetText("")
    row.Tag:SetText("")
    row:SetAlpha(1)
    return
  end
  local r = element.row
  local phase = ns.Player.RowPhase(element.index)
  row.Badge:SetText(ns.Story.BadgeFor(r.kind))
  local override = ns.Player:GetOverride(element.index)
  local shown = ns.Story.DisplayText(r, UnitName("player"), override)
  if override then shown = shown .. " " .. ns.Copy.editedTag end
  if r.kind == "choice" then shown = choiceText(r) end
  row.Text:SetText(shown)

  local editing = element.index == UI.editingIndex
  local editable = isEditable(element.index, r)
  if editable and not editing then row.EditButton:Show() else row.EditButton:Hide() end
  row.Text:ClearAllPoints()
  row.Text:SetPoint("TOPLEFT", row, "TOPLEFT", UI.BADGE_W + UI.BADGE_GAP, -4)
  row.Text:SetPoint("TOPRIGHT", row, "TOPRIGHT", editable and -(UI.EDIT_W + 6) or -4, -4)
  if editing then
    row.Text:Hide()
    UI.editBox:SetParent(row)
    UI.editBox:ClearAllPoints()
    UI.editBox:SetPoint("TOPLEFT", row, "TOPLEFT", UI.BADGE_W + UI.BADGE_GAP, -4)
    UI.editBox:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -4, UI.FLAG_H + 2)
    UI.editBox:Show()
    UI.editCounter:SetParent(row)
    UI.editCounter:ClearAllPoints()
    UI.editCounter:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -4, 2)
    UI.editCounter:Show()
  else
    row.Text:Show()
    if UI.editBox:GetParent() == row then
      UI.editBox:Hide()
      UI.editCounter:Hide()
    end
  end

  if phase == "current" then
    setColor(row.Text, r.kind == "choice" and GRAY_FONT_COLOR or NORMAL_FONT_COLOR)
    row.Highlight:Show()
  else
    row.Highlight:Hide()
    if r.kind == "note" then
      setColor(row.Text, ns.Style.NOTE_COLOR)
    elseif r.kind == "choice" then
      setColor(row.Text, GRAY_FONT_COLOR)
    else
      setColor(row.Text, HIGHLIGHT_FONT_COLOR)
    end
  end
  -- Player rowStatus "failed" (D-16): a refused line stays current and is shown red.
  local rowStatus = ns.Player.RowStatus(element.index)
  if rowStatus == "failed" then
    setColor(row.Text, RED_FONT_COLOR)
    setColor(row.Tag, RED_FONT_COLOR)
    row.Tag:SetText(ns.Copy.tagNotSent)
  elseif rowStatus == "unconfirmed" then
    -- Echo never arrived but the teller moved on: the line's fate is unknown (D-17).
    setColor(row.Text, ORANGE_FONT_COLOR)
    setColor(row.Tag, ORANGE_FONT_COLOR)
    row.Tag:SetText(ns.Copy.tagUnconfirmed)
  else
    row.Tag:SetText("")
  end
  -- Tag first (rightmost), then the byte flag to its left.
  row.Flag:ClearAllPoints()
  if row.Tag:GetText() ~= "" then
    row.Flag:SetPoint("BOTTOMRIGHT", row.Tag, "BOTTOMLEFT", -4, 0)
  else
    row.Flag:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -4, 2)
  end
  setColor(row.Badge, ns.Style.BADGE_COLORS[r.kind] or HIGHLIGHT_FONT_COLOR)
  row:SetAlpha(phase == "passed" and UI.PASSED_ALPHA or 1)

  local level, label = ns.Story.ByteFlag(r, override)
  if editing then level = nil end
  if level == "warn" then
    setColor(row.Flag, ORANGE_FONT_COLOR)
  elseif level then
    setColor(row.Flag, RED_FONT_COLOR)
  end
  row.Flag:SetText(level and label or "")
end)

UI.view:SetElementExtentCalculator(function(_, element)
  if element.option then
    UI.measure:SetWidth(textWidth())
    UI.measure:SetText(optionText(element))
    return math.max(UI.ROW_MIN, (UI.measure:GetStringHeight() or 0) + UI.ROW_VPAD)
  end
  local r = element.row
  if r.kind == "choice" then
    UI.measure:SetWidth(textWidth())
    UI.measure:SetText(choiceText(r))
    return math.max(UI.ROW_MIN, (UI.measure:GetStringHeight() or 0) + UI.ROW_VPAD)
  end
  if element.index == UI.editingIndex then return UI.EDIT_EXTENT end
  local override = ns.Player:GetOverride(element.index)
  local w = textWidth()
  if isEditable(element.index, r) then w = w - (UI.EDIT_W + 2) end
  UI.measure:SetWidth(w)
  local shown = ns.Story.DisplayText(r, UnitName("player"), override)
  if override then shown = shown .. " " .. ns.Copy.editedTag end
  UI.measure:SetText(shown)
  local h = math.max(UI.ROW_MIN, (UI.measure:GetStringHeight() or 0) + UI.ROW_VPAD)
  if ns.Story.ByteFlag(r, override) or ns.Player.RowStatus(element.index) then h = h + UI.FLAG_H end
  if isEditable(element.index, r) then h = math.max(h, UI.EDIT_H + 6) end
  return h
end)

local COLORS = {
  neutral = HIGHLIGHT_FONT_COLOR,
  error = RED_FONT_COLOR,
  warning = ORANGE_FONT_COLOR,
  finished = GRAY_FONT_COLOR,
}

-- A row hint borrows the status line: { row, text, color, full } of what it covers. Every real
-- status goes through SetStatus and so wins over the hint (04.4 D-02).
local covered

function UI:SetStatus(text, colorKey, full)
  covered = nil
  self.statusFull = full
  local c = COLORS[colorKey] or COLORS.neutral
  self.statusColor = colorKey or "neutral"
  self.statusText:SetTextColor(c.r, c.g, c.b)
  self.statusText:SetText(text or "")
end

function UI:ShowHint(row, text)
  if covered then
    covered.row = row
  else
    covered = { row = row, text = self.statusText:GetText(), color = self.statusColor, full = self.statusFull }
  end
  local c = ns.Style.MUTED_COLOR
  self.statusFull = nil
  self.statusText:SetTextColor(c.r, c.g, c.b)
  self.statusText:SetText(text)
end

function UI:HideHint(row)
  if covered and covered.row == row then self:SetStatus(covered.text, covered.color, covered.full) end
end

-- Status that survives a refresh with no cause (window shown again).
local lastStatus = { text = "", color = "neutral" }
local function setBaseStatus(text, colorKey, full)
  lastStatus.text, lastStatus.color, lastStatus.full = text, colorKey, full
  UI:SetStatus(text, colorKey, full)
end

-- Anchors the list so the first row of the lead-note run sits at ANCHOR from the top.
function UI:ScrollToCurrent(state)
  if not state or not state.total or state.total <= 0 then return end
  if state.choice and self.elementCount and self.elementCount > 0 then
    -- A pending choice: show the options (the last elements) at the bottom.
    self.list:ScrollToElementDataIndex(self.elementCount, 1, 0, ScrollBoxConstants.NoScrollInterpolation)
    return
  end
  self.list:ScrollToElementDataIndex(math.min(state.leadStart, state.total), UI.ANCHOR, 0, ScrollBoxConstants.NoScrollInterpolation)
end

-- Row extents depend on cursor/override state, so recompute them, then re-run the initializers
-- (FullUpdate alone skips shown frames; ReinitializeFrames alone skips extents).
function UI:RelayoutRows()
  self.list:FullUpdate(ScrollBoxConstants.UpdateImmediately)
  self.list:ReinitializeFrames()
end

function UI:Relayout()
  self.list:FullUpdate(ScrollBoxConstants.UpdateImmediately)
  self:ScrollToCurrent(ns.Player:State())
end

-- Everything that tells live from rehearsal, set from the state on every refresh so that no path can
-- leave it wrong. Returns true when the list was moved.
-- offersNext: the live story is finished and the Send button opens the Library (04.4 D-04).
function UI:ShowMode(rehearsing, offersNext, cause)
  if offersNext ~= self.offersNext then
    self.offersNext = offersNext
    -- An echo can turn the button back into Send on its own; every other way back is the teller's.
    local surprise = offersNext or cause == "failed" or cause == "unconfirmed"
    self.swappedAt = surprise and GetTime() or nil
  elseif cause == "load" or cause == "resume" or cause == "restart" or cause == "jump" or cause == "prev" then
    self.swappedAt = nil -- the teller has chosen a line since
  end
  local Copy = ns.Copy
  self.rehearseButton:SetText(rehearsing and Copy.endRehearsalLabel or Copy.rehearseLabel)
  self.sendButton.lmtyasSetEmber(not rehearsing and not offersNext)
  self.bannerTitle:SetText(Copy.bannerTitle)
  self.bannerText:SetText(Copy.bannerText)
  if self.rehearsalBanner:IsShown() == rehearsing then return false end
  self.rehearsalBanner:SetShown(rehearsing)
  anchorList(rehearsing and LIST_TOP - UI.BANNER_H - 8 or LIST_TOP)
  return true
end

-- Renders the prompter from Player state. Status copy is set only when cause is given.
function UI:Refresh(state, result, cause)
  local Copy = ns.Copy
  -- UI/Prompter.lua loads before Entry.lua defines ns.Copy; the initial empty refresh has no copy yet.
  if not Copy then return end
  if not state or not state.storyId then
    self.titleText:SetText(Copy.noStoryTitle)
    self.counterText:SetText("")
    self.sendButton:SetEnabled(false)
    self.prevButton:SetEnabled(false)
    self.skipButton:SetEnabled(false)
    self.restartButton:SetEnabled(false)
    self.rehearseButton:SetEnabled(false)
    self:ShowMode(false, false)
    self:UpdateSendKey()
    self:SetStatus(Copy.errors.no_story, "error", Copy.noStoryBody)
    return
  end

  local rehearsing = state.rehearsing == true
  local moved = self:ShowMode(rehearsing, state.finished and not rehearsing, cause)
  self.rehearseButton:SetEnabled(true)
  self.titleText:SetText(state.title)
  self.counterText:SetText(state.pos .. " / " .. state.sendableTotal .. (state.choice and "+" or ""))

  -- Option elements are tail elements after the pending choice row (never in the middle).
  local elements = {}
  for i, row in ipairs(state.rows) do
    elements[i] = { index = i, row = row }
  end
  if state.choice then
    for k, label in ipairs(state.choice.options) do
      elements[#elements + 1] = { index = state.choice.index, option = k, label = label }
    end
  end
  if cause == "load" or cause == "restart" or cause == "resume" or cause == "pick" or cause == "unpick"
    or cause == "rehearse" or cause == "rehearse_end" or self.elementCount ~= #elements then
    self.elementCount = #elements
    self.list:SetDataProvider(CreateDataProvider(elements))
  else
    self:RelayoutRows()
  end

  if state.choice then
    self.sendButton:SetText(Copy.pickLabel)
    self.sendButton:SetEnabled(false)
  elseif state.finished then
    self.sendButton:SetText(rehearsing and Copy.rehearsalDoneLabel or Copy.nextStoryLabel)
    self.sendButton:SetEnabled(not rehearsing)
  else
    self.sendButton:SetText(rehearsing and Copy.rehearseLineLabel or Copy.sendLabel)
    self.sendButton:SetEnabled(true)
  end
  self:UpdateSendKey()
  self.restartButton:SetEnabled(true)
  self.prevButton:SetEnabled(ns.Player.PrevSendable(state.index) ~= nil)
  self.skipButton:SetEnabled(not state.finished)

  if rehearsing and state.finished and (cause == "rehearsed" or cause == "skip") then
    setBaseStatus(Copy.rehearsalFinished, "finished")
  elseif cause == "rehearse" or (rehearsing and cause == "restart") then
    setBaseStatus(Copy.rehearsalStart, "neutral")
  elseif cause == "rehearsed" then
    setBaseStatus(Copy.rehearsedLine:format(result.pos), "neutral")
  elseif cause == "rehearse_end" then
    setBaseStatus(state.finished and Copy.rehearsalEndedDone or Copy.rehearsalEnded:format(state.pos), "neutral")
  elseif cause == "prev" then
    setBaseStatus(Copy.movedBack:format(state.pos), "neutral")
  elseif cause == "skip" then
    if state.finished then
      self:ShowFinished()
    else
      setBaseStatus(Copy.skipped:format(state.pos), "neutral")
    end
  elseif cause == "jump" then
    setBaseStatus(Copy.jumped:format(state.pos), "neutral")
  elseif cause == "load" then
    setBaseStatus(Copy.ready, "neutral", Copy.readyFull)
  elseif cause == "resume" then
    local notice = result and result.notice
    if notice == "same" then
      setBaseStatus(Copy.resumed:format(state.pos), "neutral")
    elseif notice == "updated" then
      setBaseStatus(Copy.resumeUpdated:format(state.pos), "neutral")
    elseif notice == "changed" then
      setBaseStatus(Copy.resumeChanged, "neutral")
    else
      setBaseStatus(Copy.ready, "neutral", Copy.readyFull)
    end
  elseif cause == "restart" then
    setBaseStatus(Copy.restarted, "neutral")
  elseif cause == "sent" then
    if state.finished then
      setBaseStatus(Copy.finished, "finished", Copy.finishedFull)
    else
      local pos, label = result.pos, ns.Story.BadgeFor(result.kind)
      setBaseStatus(Copy.sent:format(pos, label), "neutral", Copy.sentFull:format(pos, label))
    end
  elseif cause == "late" then
    local n = state.finished and state.pos or state.pos - 1
    setBaseStatus(Copy.late:format(n), "neutral", Copy.lateFull:format(n))
  elseif cause == "pick" and not state.choice then
    -- The event fires before Choose fills result.option, so read the newest picked choice row.
    for i = #state.rows, 1, -1 do
      local r = state.rows[i]
      if r.kind == "choice" and r.picked then
        setBaseStatus(Copy.picked:format(r.picked, r.options[r.picked]), "neutral")
        break
      end
    end
  elseif cause == nil then
    self:SetStatus(lastStatus.text, lastStatus.color, lastStatus.full)
  end
  -- A waiting choice outranks the per-cause message (D-09).
  if state.choice and cause ~= nil and cause ~= "failed" and cause ~= "unconfirmed" and cause ~= "late"
    and cause ~= "lateclear" then
    setBaseStatus(Copy.choiceStatus, "neutral")
  end

  -- Relayout also scrolls; it is needed when the banner changed the list's height.
  if moved then self:Relayout() else self:ScrollToCurrent(state) end
end

-- The end was reached without sending the last line, or Send was pressed there again.
function UI:ShowFinished()
  if ns.Player.IsRehearsing() then
    setBaseStatus(ns.Copy.rehearsalFinished, "finished")
  else
    setBaseStatus(ns.Copy.finishedSkipped, "finished", ns.Copy.finishedFull)
  end
end

function UI:ShowNavRefusal(reason)
  self:SetStatus(ns.Copy.errors[reason] or ns.Copy.errors.error, "error",
    ns.Copy.errorsFull[reason] or ns.Copy.errorsFull.error)
end

ns.Events:On("CURSOR_CHANGED", function(state, result, cause)
  local i = UI.editingIndex
  local discarded = false
  if i then
    local row = state.rows and state.rows[i]
    -- Late/lateclear is background echo bookkeeping, not the teller's action: keep the edit.
    local keep = (cause == "late" or cause == "lateclear") and row and isEditable(i, row)
    if not keep then
      -- Never commit here: after a send the line is already out, so an override would
      -- falsely mark it edited. Discard, but say so when typed text is thrown away.
      discarded = (UI.editBox:GetText() or "") ~= (UI.editSeed or "")
      UI:EndEdit()
    end
  end
  UI:Refresh(state, result, cause)
  if discarded and state.storyId then UI:SetStatus(ns.Copy.editDiscarded, "warning", ns.Copy.editDiscardedFull) end
end)

ns.Events:On("SEND_FAILED", function(state, result)
  UI:Refresh(state, result, "failed")
  local Copy = ns.Copy
  local copy = Copy.errors[result.reason] or Copy.errors.error
  local full = Copy.errorsFull[result.reason] or Copy.errorsFull.error
  setBaseStatus(copy, "error", full)
  -- An async failure (echo timeout) has no press to report it; tell the teller in chat too.
  if result.async and not UI:IsShown() then print("lmtyas: " .. full) end
end)

ns.Events:On("SEND_UNCONFIRMED", function(state, p)
  UI:Refresh(state, nil, "unconfirmed")
  local pos = 0
  for i = 1, math.min(p.idx, #state.rows) do
    if ns.Story.IsSendable(state.rows[i].kind) then pos = pos + 1 end
  end
  local copy = ns.Copy.unconfirmed:format(pos)
  local full = ns.Copy.unconfirmedFull:format(pos)
  setBaseStatus(copy, "warning", full)
  if not UI:IsShown() then print("lmtyas: " .. full) end
end)

-- The button has two meanings: speak in public, or open the Library. A click right after it changed
-- was meant for the other one, so it is ignored. The key only ever sends.
UI.SWAP_GUARD = 0.6
UI.sendButton:SetScript("OnClick", function()
  if UI.swappedAt and GetTime() - UI.swappedAt < UI.SWAP_GUARD then return end
  if UI.offersNext then ns.LibraryUI:Open() else LMTYAS_SendNext() end
end)
UI.prevButton:SetScript("OnClick", function() LMTYAS_Prev() end)
UI.skipButton:SetScript("OnClick", function() LMTYAS_Skip() end)
UI.restartButton:SetScript("OnClick", function() LMTYAS_Restart() end)
-- Send is stretched with the window, and a binding can change while the prompter is open.
UI.sendButton:SetScript("OnSizeChanged", function() UI:UpdateSendKey() end)
ns.RegisterEvent("UPDATE_BINDINGS", function() UI:UpdateSendKey() end)
-- OnShow refreshes the key too, through Refresh.
UI.frame:SetScript("OnShow", function()
  UI:Refresh(ns.Player:State(), nil, nil)
  UI:Relayout()
end)

-- Shared inline editor (D-09): one multi-line EditBox moved into the row being edited.
UI.editBox = CreateFrame("EditBox", nil, UI.list)
UI.editBox:SetMultiLine(true)
UI.editBox:SetAutoFocus(false)
UI.editBox:SetFontObject("GameFontHighlight")
ns.Style.InputFill(UI.editBox)
-- The client counts the terminator; the commit-time #text check in Player is authoritative.
UI.editBox:SetMaxBytes(ns.Story.MAX_BYTES + 1)
UI.editBox:Hide()
UI.editCounter = UI.list:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
UI.editCounter:Hide()

local function updateCounter()
  local n = #(UI.editBox:GetText() or "")
  UI.editCounter:SetText(("%d / %d"):format(n, ns.Story.MAX_BYTES))
  local c = HIGHLIGHT_FONT_COLOR
  if n > ns.Story.MAX_BYTES then
    c = RED_FONT_COLOR
  elseif n >= ns.Story.BYTE_WARN then
    c = ORANGE_FONT_COLOR
  end
  UI.editCounter:SetTextColor(c.r, c.g, c.b)
end

function UI:BeginEdit(i)
  local state = ns.Player:State()
  local row = state.rows[i]
  if not row or (row.kind ~= "say" and row.kind ~= "emote") then return end
  self.editingIndex = i
  self.editSeed = ns.Player:GetOverride(i) or row.text
  self.editBox:SetText(self.editSeed)
  updateCounter()
  -- FullUpdate recalculates extents but does NOT re-run the row initializer on frames
  -- already shown (Blizzard ScrollBox.lua: "FullUpdate ... existing frames will [not] be
  -- reinitialized"), so the row would never place and show the EditBox. Reinitialize too.
  self.list:FullUpdate(ScrollBoxConstants.UpdateImmediately)
  self.list:ReinitializeFrames()
  self.editBox:SetFocus()
end

function UI:EndEdit()
  if not self.editingIndex then return end
  self.editingIndex = nil
  self.editBox:ClearFocus()
  self.editBox:Hide()
  self.editCounter:Hide()
  self.list:FullUpdate(ScrollBoxConstants.UpdateImmediately)
  self.list:ReinitializeFrames()
end

-- Enter commits (never sends; only the Send button does). Esc cancels.
local function commitEdit()
  local i = UI.editingIndex
  if not i then return end
  local text = UI.editBox:GetText() or ""
  local ok, reason = ns.Player:SetOverride(i, text)
  if ok then
    UI:EndEdit()
    if ns.Player.IsRehearsing() then
      setBaseStatus(ns.Copy.editKeptRehearsal, "neutral")
    else
      setBaseStatus(ns.Copy.editKept, "neutral", ns.Copy.editKeptFull)
    end
  elseif reason == "empty" then
    UI:EndEdit()
  elseif reason == "too_long" then
    setBaseStatus(ns.Copy.editTooLong:format(#text), "error")
  else
    UI:EndEdit()
  end
end

UI.editBox:SetScript("OnTextChanged", function(_, userInput)
  local text = UI.editBox:GetText() or ""
  -- A multi-line box may insert a newline on Enter: treat it as a commit.
  if userInput and text:find("[\r\n]") then
    UI.editBox:SetText((text:gsub("[\r\n]", "")))
    updateCounter()
    commitEdit()
    return
  end
  updateCounter()
end)
UI.editBox:SetScript("OnEnterPressed", commitEdit)
UI.editBox:SetScript("OnEscapePressed", function() UI:EndEdit() end)

ns.Events:On("EDIT_CHANGED", function()
  UI:RelayoutRows()
end)

function UI:Show() self.frame:Show() end
function UI:Hide() self.frame:Hide() end
function UI:IsShown() return self.frame:IsShown() and true or false end
function UI:Toggle()
  if self:IsShown() then self:Hide() else self:Show() end
end

-- Initial empty state (a story replaces this once one is loaded).
UI:Refresh(nil)
frame:Hide()
