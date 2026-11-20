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
UI.STATUS_H = 14
UI.PASSED_ALPHA = 0.45

local PAD = UI.PAD
local TOP = -24 - 16 -- below the 24 px title bar plus padding
local HEADER_H = 20
local BUTTON_Y = PAD + UI.STATUS_H + 8
local LIST_BOTTOM = BUTTON_Y + UI.BUTTON_H + 8

local frame = CreateFrame("Frame", "LMTYASMainFrame", UIParent, "BasicFrameTemplateWithInset")
UI.frame = frame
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

-- Header: story title on the left, "pos / total" counter on the right.
UI.counterText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
UI.counterText:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -PAD, TOP)
UI.counterText:SetJustifyH("RIGHT")

UI.titleText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
UI.titleText:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD, TOP)
UI.titleText:SetPoint("RIGHT", UI.counterText, "LEFT", -8, 0)
UI.titleText:SetHeight(HEADER_H)
UI.titleText:SetJustifyH("LEFT")

-- Status line at the bottom, button bar above it, list in between.
UI.statusText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
UI.statusText:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", PAD, PAD)
UI.statusText:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -PAD, PAD)
UI.statusText:SetJustifyH("LEFT")

UI.NAV_W = 32
UI.BUTTON_GAP = 4

UI.prevButton = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
UI.prevButton:SetSize(UI.NAV_W, UI.BUTTON_H)
UI.prevButton:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", PAD, BUTTON_Y)
UI.prevButton:SetText("<")

UI.sendButton = CreateFrame("Button", "LMTYASSendButton", frame, "UIPanelButtonTemplate")
UI.sendButton:SetSize(140, UI.BUTTON_H)
UI.sendButton:SetPoint("BOTTOMLEFT", UI.prevButton, "BOTTOMRIGHT", UI.BUTTON_GAP, 0)
UI.sendButton:SetText("Send next line")
UI.sendButton:RegisterForClicks("LeftButtonUp")

UI.skipButton = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
UI.skipButton:SetSize(UI.NAV_W, UI.BUTTON_H)
UI.skipButton:SetPoint("BOTTOMLEFT", UI.sendButton, "BOTTOMRIGHT", UI.BUTTON_GAP, 0)
UI.skipButton:SetText(">")

UI.restartButton = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
UI.restartButton:SetSize(104, UI.BUTTON_H)
UI.restartButton:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -PAD, BUTTON_Y)
UI.restartButton:SetText("Restart story")

UI.list = CreateFrame("Frame", nil, frame, "WowScrollBoxList")
UI.list:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD, TOP - HEADER_H - 8)
UI.list:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -(PAD + UI.SCROLLBAR_W), LIST_BOTTOM)
UI.scrollBar = CreateFrame("EventFrame", nil, frame, "MinimalScrollBar")
UI.scrollBar:SetPoint("TOPLEFT", UI.list, "TOPRIGHT", 4, 0)
UI.scrollBar:SetPoint("BOTTOMLEFT", UI.list, "BOTTOMRIGHT", 4, 0)
UI.view = CreateScrollBoxListLinearView(0, 0, 0, 0, UI.ROW_GAP)
ScrollUtil.InitScrollBoxListWithScrollBar(UI.list, UI.scrollBar, UI.view)

-- Hidden FontString that measures wrapped row text for the extent calculator.
UI.measure = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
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
    row.Flag = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.Flag:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -4, 2)
    row.Flag:SetJustifyH("RIGHT")
    row.Highlight = row:CreateTexture(nil, "BACKGROUND")
    row.Highlight:SetAllPoints(row)
    row.Highlight:SetColorTexture(1, 0.82, 0, 0.12)
    -- Clicking a row only moves the cursor; it never sends (D-03).
    row:RegisterForClicks("LeftButtonUp")
    row:SetScript("OnClick", function(self)
      if self.dataIndex then ns.Player:JumpTo(self.dataIndex) end
    end)
  end

  row.dataIndex = element.index
  local r = element.row
  local phase = ns.Player.RowPhase(element.index)
  row.Badge:SetText(ns.Story.BadgeFor(r.kind))
  row.Text:SetText(ns.Story.DisplayText(r, UnitName("player")))

  if phase == "current" then
    setColor(row.Text, NORMAL_FONT_COLOR)
    row.Highlight:Show()
  else
    row.Highlight:Hide()
    if r.kind == "note" then
      -- D-07 deviation: grey without italics (no stock italic font, RESEARCH A9); owner sign-off in 02-09 UAT
      setColor(row.Text, GRAY_FONT_COLOR)
    else
      setColor(row.Text, HIGHLIGHT_FONT_COLOR)
    end
  end
  setColor(row.Badge, r.kind == "note" and GRAY_FONT_COLOR or NORMAL_FONT_COLOR)
  row:SetAlpha(phase == "passed" and UI.PASSED_ALPHA or 1)

  local level, label = ns.Story.ByteFlag(r)
  if level == "warn" then
    setColor(row.Flag, ORANGE_FONT_COLOR)
  elseif level then
    setColor(row.Flag, RED_FONT_COLOR)
  end
  row.Flag:SetText(level and label or "")
end)

UI.view:SetElementExtentCalculator(function(_, element)
  local r = element.row
  UI.measure:SetWidth(textWidth())
  UI.measure:SetText(ns.Story.DisplayText(r, UnitName("player")))
  local h = math.max(UI.ROW_MIN, (UI.measure:GetStringHeight() or 0) + UI.ROW_VPAD)
  if ns.Story.ByteFlag(r) then h = h + UI.FLAG_H end
  return h
end)

local COLORS = {
  neutral = HIGHLIGHT_FONT_COLOR,
  error = RED_FONT_COLOR,
  finished = GRAY_FONT_COLOR,
}

function UI:SetStatus(text, colorKey)
  local c = COLORS[colorKey] or COLORS.neutral
  self.statusColor = colorKey or "neutral"
  self.statusText:SetTextColor(c.r, c.g, c.b)
  self.statusText:SetText(text or "")
end

-- Status that survives a refresh with no cause (window shown again).
local lastStatus = { text = "", color = "neutral" }
local function setBaseStatus(text, colorKey)
  lastStatus.text, lastStatus.color = text, colorKey
  UI:SetStatus(text, colorKey)
end

-- Anchors the list so the first row of the lead-note run sits at ANCHOR from the top.
function UI:ScrollToCurrent(state)
  if not state or not state.total or state.total <= 0 then return end
  self.list:ScrollToElementDataIndex(math.min(state.leadStart, state.total), UI.ANCHOR, 0, ScrollBoxConstants.NoScrollInterpolation)
end

function UI:Relayout()
  self.list:FullUpdate(ScrollBoxConstants.UpdateImmediately)
  self:ScrollToCurrent(ns.Player:State())
end

-- Renders the prompter from Player state. Status copy is set only when cause is given.
function UI:Refresh(state, result, cause)
  local Copy = ns.Copy
  if not state or not state.storyId then
    self.titleText:SetText("No story loaded")
    self.counterText:SetText("")
    self.sendButton:SetEnabled(false)
    self.prevButton:SetEnabled(false)
    self.skipButton:SetEnabled(false)
    self.restartButton:SetEnabled(false)
    self:SetStatus("lmtyas could not find a story to tell. Type /reload. If this repeats, reinstall the addon.", "error")
    return
  end

  self.titleText:SetText(state.title)
  self.counterText:SetText(state.pos .. " / " .. state.sendableTotal)

  if cause == "load" or cause == "restart" or self.elementCount ~= #state.rows then
    local elements = {}
    for i, row in ipairs(state.rows) do
      elements[i] = { index = i, row = row }
    end
    self.elementCount = #elements
    self.list:SetDataProvider(CreateDataProvider(elements))
  else
    self.list:ReinitializeFrames()
  end

  if state.finished then
    self.sendButton:SetText(Copy.finishedLabel)
    self.sendButton:SetEnabled(false)
  else
    self.sendButton:SetText(Copy.sendLabel)
    self.sendButton:SetEnabled(true)
  end
  self.restartButton:SetEnabled(true)
  self.prevButton:SetEnabled(ns.Player.PrevSendable(state.index) ~= nil)
  self.skipButton:SetEnabled(not state.finished)

  if cause == "prev" then
    setBaseStatus(Copy.movedBack:format(state.pos), "neutral")
  elseif cause == "skip" then
    if state.finished then
      setBaseStatus(Copy.finished, "finished")
    else
      setBaseStatus(Copy.skipped:format(state.pos), "neutral")
    end
  elseif cause == "jump" then
    setBaseStatus(Copy.jumped:format(state.pos), "neutral")
  elseif cause == "load" then
    setBaseStatus(Copy.ready, "neutral")
  elseif cause == "restart" then
    setBaseStatus(Copy.restarted, "neutral")
  elseif cause == "sent" then
    if state.finished then
      setBaseStatus(Copy.finished, "finished")
    else
      setBaseStatus(Copy.sent:format(result.pos, ns.Story.BadgeFor(result.kind)), "neutral")
    end
  elseif cause == nil then
    self:SetStatus(lastStatus.text, lastStatus.color)
  end

  self:ScrollToCurrent(state)
end

function UI:ShowNavRefusal(reason)
  self:SetStatus(ns.Copy.errors[reason] or ns.Copy.errors.error, "error")
end

ns.Events:On("CURSOR_CHANGED", function(state, result, cause)
  UI:Refresh(state, result, cause)
end)

ns.Events:On("SEND_FAILED", function(state, result)
  UI:Refresh(state, result, "failed")
  local Copy = ns.Copy
  setBaseStatus(Copy.errors[result.reason] or Copy.errors.error, "error")
end)

UI.sendButton:SetScript("OnClick", function() LMTYAS_SendNext() end)
UI.prevButton:SetScript("OnClick", function() LMTYAS_Prev() end)
UI.skipButton:SetScript("OnClick", function() LMTYAS_Skip() end)
UI.restartButton:SetScript("OnClick", function() LMTYAS_Restart() end)
UI.frame:SetScript("OnShow", function()
  UI:Refresh(ns.Player:State(), nil, nil)
  UI:Relayout()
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
