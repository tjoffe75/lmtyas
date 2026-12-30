local _, ns = ...
local Copy = ns.Copy
local UI = ns.UI
local frame = UI.frame

-- The prompter's list of lines: how a row looks, how high it is, and which one is in view.

UI.list = CreateFrame("Frame", nil, frame, "WowScrollBoxList")
local listTop, stripH = UI.LIST_TOP, 0 -- the banner takes from the top, the audience's replies from the bottom
local function anchorList()
  UI.list:ClearAllPoints()
  UI.list:SetPoint("TOPLEFT", frame, "TOPLEFT", 1, listTop)
  UI.list:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -UI.SCROLLBAR_W, UI.LIST_BOTTOM + stripH)
end
anchorList()
UI.scrollBar = CreateFrame("EventFrame", nil, frame, "MinimalScrollBar")
UI.scrollBar:SetPoint("TOPLEFT", UI.list, "TOPRIGHT", 4, 0)
UI.scrollBar:SetPoint("BOTTOMLEFT", UI.list, "BOTTOMRIGHT", 4, 0)
UI.view = CreateScrollBoxListLinearView(0, 0, 0, 0, 0)
ScrollUtil.InitScrollBoxListWithScrollBar(UI.list, UI.scrollBar, UI.view)
ns.Style.ScrollThumb(UI.scrollBar)

-- Hidden FontString that measures wrapped row text for the extent calculator.
UI.measure = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
UI.measure:SetWordWrap(true)
UI.measure:Hide()

local function textX() return UI.ROW_X + UI.NUM_W + UI.NUM_GAP end

local function textWidth()
  local w = UI.list:GetWidth()
  if not w or w <= 0 then return UI.ROW_FALLBACK_W end
  return math.max(w - textX() - 4, 40)
end

local setColor = ns.Util.SetColor

-- Only the current row with text can be edited.
function UI.IsEditable(i, r)
  return r ~= nil and ns.Story.IsSpoken(r.kind) and ns.Player:RowPhase(i) == "current"
end

-- Text shown for a choice row (prompt, plus the picked label once resolved) or an option element.
local function choiceText(r)
  local text = ns.Story.Sanitize(r.prompt or r.text or "")
  if r.picked and r.options and r.options[r.picked] then
    text = text .. "  -> " .. ns.Story.Sanitize(r.options[r.picked])
  end
  return text
end

-- The colour says what a line is: white is spoken, red is yelled, orange is an emote, pale gold is an animation.
local KIND_COLORS = {
  yell = ns.Style.BADGE_COLORS.yell,
  emote = ns.Style.BADGE_COLORS.emote,
  anim = ns.Style.BADGE_COLORS.anim,
  note = ns.Style.NOTE_COLOR,
  choice = GRAY_FONT_COLOR,
}

-- Text, font and colour of an element. The line to say now, and the options to pick, are larger.
local function look(element)
  local fonts = ns.Style.fonts
  if element.option then return ns.Story.Sanitize(element.label or ""), fonts.current, NORMAL_FONT_COLOR end
  local r = element.row
  local color = KIND_COLORS[r.kind] or HIGHLIGHT_FONT_COLOR
  if r.kind == "choice" then
    -- The question to ask now stands out as much as a line to say; its answers below are gold.
    if not r.picked and ns.Player:RowPhase(element.index) == "current" then
      return choiceText(r), fonts.current, HIGHLIGHT_FONT_COLOR
    end
    return choiceText(r), fonts.row, color
  end
  local override = ns.Player:GetOverride(element.index)
  local text
  if r.kind == "anim" then
    text = Copy.animFmt:format(ns.Util.PlayerFullName() or "", Copy.animActions[r.token])
  else
    text = ns.Story.DisplayText(r, ns.Util.PlayerFullName(), override)
  end
  if r.kind == "note" then text = Copy.noteFmt:format(text) end
  if override then text = text .. " " .. Copy.editedTag end
  if ns.Player:RowPhase(element.index) == "current" then
    -- Gold is the line to say now; a yell stays red, because it is heard far away.
    return text, fonts.current, r.kind == "yell" and color or NORMAL_FONT_COLOR
  end
  return text, fonts.row, color
end

-- What a click on this row does, or nil when it does nothing.
local function rowHint(row)
  if row.optionIndex then return Copy.hintPick:format(row.optionIndex) end
  if not row.dataIndex or row.dataIndex == UI.editingIndex then return nil end
  local target = ns.Player:JumpTarget(row.dataIndex)
  if not target then return nil end
  if target.action == "unpick" then return Copy.hintRepick end
  return target.choice and Copy.hintChoice or Copy.hintMove:format(target.pos)
end

-- The parts of a row, made once: the line's number, its text, a rule under it, byte flag, tag and a
-- highlight for the current row. A line that wraps has one number and no rule inside, so it never
-- looks like two.
local function buildRow(row)
  row.lmtyasInit = true
  row.Num = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  row.Num:SetPoint("TOPLEFT", row, "TOPLEFT", UI.ROW_X, -UI.ROW_PAD)
  row.Num:SetWidth(UI.NUM_W)
  row.Num:SetJustifyH("RIGHT")
  row.Text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  row.Text:SetWordWrap(true)
  row.Text:SetJustifyH("LEFT")
  row.Text:SetJustifyV("TOP")
  row.Tag = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  row.Tag:SetWordWrap(false)
  row.Tag:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -4, 4)
  row.Tag:SetJustifyH("RIGHT")
  row.Flag = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  row.Flag:SetJustifyH("RIGHT")
  row.EditButton = CreateFrame("Button", nil, row)
  ns.Style.Button(row.EditButton, "normal")
  row.EditButton:SetSize(UI.EDIT_W, UI.EDIT_H)
  row.EditButton:SetPoint("TOPRIGHT", row, "TOPRIGHT", -4, -UI.ROW_PAD + 1)
  row.EditButton:SetText(Copy.editLabel)
  row.EditButton:SetScript("OnClick", function()
    if row.dataIndex then UI:BeginEdit(row.dataIndex) end
  end)
  ns.Style.Tooltip(row.EditButton, function() return Copy.tipEditTitle end,
    function() return Copy.tipEditBody end)
  local rule = ns.Style.Rule(row)
  rule:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 0, 0)
  rule:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", 0, 0)
  row.Highlight = ns.Style.Glow(row)
  ns.Style.HoverWash(row)
  row:HookScript("OnEnter", function(self)
    local text = rowHint(self)
    if text then UI:ShowHint(self, text) end
  end)
  row:HookScript("OnLeave", function(self) UI:HideHint(self) end)
  -- Clicking a row only moves the cursor; it never sends.
  row:RegisterForClicks("LeftButtonUp")
  row:SetScript("OnClick", function(self)
    if self.optionIndex then
      LMTYAS_Choose(self.optionIndex)
    elseif self.dataIndex then
      ns.Player:JumpTo(self.dataIndex)
    end
  end)
end

-- An answer to the question above it: numbered, and a click picks it.
local function showOption(row, element)
  row.Num:SetText(tostring(element.option))
  setColor(row.Num, NORMAL_FONT_COLOR)
  row.Text:SetPoint("TOPRIGHT", row, "TOPRIGHT", -4, -UI.ROW_PAD)
  row.EditButton:Hide()
  row.Text:Show()
  row.Highlight:Show()
  row.Flag:SetText("")
  row.Tag:SetText("")
  row:SetAlpha(1)
end

-- Puts the one edit box in the row that is edited, and takes it away from a row that no longer is.
local function placeEditor(row, editing)
  row.Text:SetShown(not editing)
  if editing then
    UI.editBox:SetParent(row)
    UI.editBox:ClearAllPoints()
    UI.editBox:SetPoint("TOPLEFT", row, "TOPLEFT", textX(), -UI.ROW_PAD)
    UI.editBox:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -4, UI.FLAG_H + 6)
    UI.editBox:Show()
    UI.editCounter:SetParent(row)
    UI.editCounter:ClearAllPoints()
    UI.editCounter:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -4, 4)
    UI.editCounter:Show()
  elseif UI.editBox:GetParent() == row then
    UI.editBox:Hide()
    UI.editCounter:Hide()
  end
end

-- failed: the line was refused and is still the current one. unconfirmed: the teller moved on, but
-- nobody can tell whether it was heard.
local STATUS_TAGS = {
  failed = { text = Copy.tagNotSent, color = RED_FONT_COLOR },
  unconfirmed = { text = Copy.tagUnconfirmed, color = ORANGE_FONT_COLOR },
}

-- The tag stands at the right, and the byte flag to the left of it.
local function showMarks(row, level, label)
  local tag = STATUS_TAGS[ns.Player:RowStatus(row.dataIndex)]
  row.Tag:SetText(tag and tag.text or "")
  row.Flag:ClearAllPoints()
  if tag then
    setColor(row.Text, tag.color)
    setColor(row.Tag, tag.color)
    row.Flag:SetPoint("BOTTOMRIGHT", row.Tag, "BOTTOMLEFT", -4, 0)
  else
    row.Flag:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -4, 4)
  end
  if level then setColor(row.Flag, level == "warn" and ORANGE_FONT_COLOR or RED_FONT_COLOR) end
  row.Flag:SetText(level and label or "")
end

local function showLine(row, element)
  local i, r = element.index, element.row
  local phase = ns.Player:RowPhase(i)
  -- The same number as in the counter and the status line. Notes and choices are never sent.
  row.Num:SetText(element.pos and tostring(element.pos) or "")
  setColor(row.Num, ns.Style.DIM_COLOR)
  local editing, editable = i == UI.editingIndex, UI.IsEditable(i, r)
  row.EditButton:SetShown(editable and not editing)
  row.Text:SetPoint("TOPRIGHT", row, "TOPRIGHT", editable and -(UI.EDIT_W + 10) or -4, -UI.ROW_PAD)
  placeEditor(row, editing)
  -- A waiting choice is a question to the audience; its options below are what is lit.
  row.Highlight:SetShown(phase == "current" and r.kind ~= "choice")
  row:SetAlpha((phase == "passed" or phase == "leftout") and UI.PASSED_ALPHA or 1)
  if editing then
    showMarks(row) -- the editor has its own counter
  else
    showMarks(row, ns.Story.ByteFlag(r, ns.Player:GetOverride(i)))
  end
end

UI.view:SetElementInitializer("Button", function(row, element)
  if not row.lmtyasInit then buildRow(row) end
  UI:HideHint(row) -- the row may be reused for another line under the pointer
  -- Every call: a text-size change reflows reinitialized rows.
  local text, font, color = look(element)
  row.Text:SetFontObject(font)
  row.Text:SetText(text)
  setColor(row.Text, color)
  row.Num:SetFontObject(ns.Style.fonts.badge)
  row.dataIndex = element.index
  row.optionIndex = element.option
  row.Text:ClearAllPoints()
  row.Text:SetPoint("TOPLEFT", row, "TOPLEFT", textX(), -UI.ROW_PAD)
  if element.option then showOption(row, element) else showLine(row, element) end
end)

local function rowHeight(_, element)
  local r = element.row
  if element.index == UI.editingIndex then return UI.EDIT_EXTENT end
  local editable = r ~= nil and UI.IsEditable(element.index, r)
  local text, font = look(element)
  UI.measure:SetFontObject(font)
  UI.measure:SetWidth(textWidth() - (editable and UI.EDIT_W + 6 or 0))
  UI.measure:SetText(text)
  local h = math.max(UI.ROW_MIN, (UI.measure:GetStringHeight() or 0) + 2 * UI.ROW_PAD)
  if not r or r.kind == "choice" then return h end
  if editable then h = math.max(h, UI.EDIT_H + 2 * UI.ROW_PAD - 2) end
  if ns.Story.ByteFlag(r, ns.Player:GetOverride(element.index)) or ns.Player:RowStatus(element.index) then
    h = h + UI.FLAG_H
  end
  return h
end
UI.view:SetElementExtentCalculator(rowHeight)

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
  ns.Style.FitRows(self.list, rowHeight)
  self.list:ReinitializeFrames()
end

function UI:Relayout()
  ns.Style.FitRows(self.list, rowHeight)
  self:ScrollToCurrent(ns.Player:State())
end

-- Height of the list when nothing stands under it.
function UI:ListRoom()
  return frame:GetHeight() + listTop - UI.LIST_BOTTOM
end

-- The banner takes its height from the list.
function UI:SetBanner(on)
  self.rehearsalBanner:SetShown(on)
  listTop = on and self.LIST_TOP - self.BANNER_H - 8 or self.LIST_TOP
  anchorList()
end

-- Gives h px under the list to the audience's replies. The current row stays in view, but a teller
-- who has scrolled away from it is not pulled back.
function UI:SetStripHeight(h)
  if h == stripH then return end
  local state = ns.Player:State()
  local at = math.min(state.index, state.total)
  local inView = self.list:FindFrameByPredicate(function(_, element) return element.index == at end) ~= nil
  stripH = h
  anchorList()
  self.list:FullUpdate(ScrollBoxConstants.UpdateImmediately)
  if not inView then return end
  if state.choice then
    self:ScrollToCurrent(state)
  else
    self.list:ScrollToElementDataIndex(at, ScrollBoxConstants.AlignNearest, 0, ScrollBoxConstants.NoScrollInterpolation)
  end
end

-- What the list shows: the lines so far, and after a waiting choice its options.
local function listElements(state)
  local elements, number = {}, 0
  for i, row in ipairs(state.rows) do
    local sendable = ns.Story.IsSendable(row.kind)
    if sendable then number = number + 1 end
    elements[i] = { index = i, row = row, pos = sendable and number or nil }
  end
  if state.choice then
    for k, label in ipairs(state.choice.options) do
      elements[#elements + 1] = { index = state.choice.index, option = k, label = label }
    end
  end
  return elements
end

-- After these the rows may be others, also when there are as many as before.
local NEW_ROWS = { load = true, restart = true, resume = true, pick = true, unpick = true, rehearse = true, rehearse_end = true }

function UI:ShowRows(state, cause)
  local elements = listElements(state)
  if NEW_ROWS[cause] or self.elementCount ~= #elements then
    self.elementCount = #elements
    self.list:SetDataProvider(CreateDataProvider(elements))
  else
    self:RelayoutRows()
  end
end
