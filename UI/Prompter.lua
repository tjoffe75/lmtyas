local _, ns = ...
local Copy = ns.Copy

ns.UI = {}
local UI = ns.UI

-- Named layout constants.
UI.DEFAULT_W = 440
UI.DEFAULT_H = 430
UI.MIN_W = 360
UI.MIN_H = 300
UI.PAD = 16
UI.ANCHOR = 0.33 -- the current row sits about one third from the top of the list
UI.ROW_MIN = 20
UI.ROW_X = 8 -- the number starts here, right of the bar on the current row
UI.NUM_W = 24
UI.NUM_GAP = 10
UI.FLAG_H = 14
UI.ROW_PAD = 8 -- above and below the text of a line; the rule stands at the bottom
UI.ROW_FALLBACK_W = 300
UI.SCROLLBAR_W = 20
UI.BUTTON_H = 28
UI.STATUS_ROW_H = 20 -- status text and counter
UI.BANNER_H = 20
UI.PASSED_ALPHA = 0.45
UI.EDIT_EXTENT = 96
UI.EDIT_W = 64
UI.EDIT_H = 18
UI.HEADER_BUTTON_H = 18
UI.PROGRESS_H = 2

local PAD = UI.PAD
local LIST_TOP = -ns.Style.BAR_H - UI.PROGRESS_H - 6
UI.FOOT_Y = 10 -- the status row
local BUTTON_Y = UI.FOOT_Y + UI.STATUS_ROW_H + 6
local LIST_BOTTOM = BUTTON_Y + UI.BUTTON_H + 8
UI.LIST_BOTTOM = LIST_BOTTOM

local frame = CreateFrame("Frame", "LMTYASMainFrame", UIParent)
UI.frame = frame
UI.offersNext = false
-- Action bars and most HUD frames are MEDIUM; HIGH keeps the teleprompter above them. The main
-- window and the library sheet viewer stay DIALOG so windows opened from here appear above it;
-- StaticPopups, menus and tooltips stay above too. HIGH + toplevel matches the Blizzard
-- SettingsPanel, so clicking either window brings it to the front. The docked Background sheet is
-- a child and follows this strata. Never read strata from Blizzard frames (secrets on 1.60.1).
frame:SetFrameStrata("HIGH")
ns.Style.Window(frame, "", true) -- the bar holds the title of the story, see titleText
frame:SetSize(UI.DEFAULT_W, UI.DEFAULT_H) -- UI/Window.lua places it

-- The title bar reads: story title | Background | Library | menu | close. UI/Sheet.lua adds the
-- Background button and ends the title there.
-- The menu holds what is not needed in the middle of a telling. Settings and key bindings go through
-- the same openers as the slash commands.
UI.menuButton = ns.Style.MenuButton(frame, "secondary", false, function(_, root)
  local state = ns.Player:State()
  local story = state ~= nil and state.storyId ~= nil
  local function add(label, body, run)
    local item = root:CreateButton(label, run)
    item:SetEnabled(story)
    item:SetTooltip(function(tooltip)
      ns.Style.TooltipLines(tooltip, label, story and body or Copy.tipRestartNoStory)
    end)
  end
  local rehearsing = story and state.rehearsing
  add(rehearsing and Copy.endRehearsalLabel or Copy.rehearseLabel,
    rehearsing and Copy.tipEndRehearsalBody or Copy.tipRehearseBody, function() LMTYAS_ToggleRehearsal() end)
  add(Copy.restartLabel, rehearsing and Copy.tipRestartRehearsalBody or Copy.tipRestartBody,
    function() LMTYAS_Restart() end)
  local own = story and ns.Own.IsOwnId(state.storyId)
  add(own and Copy.editInWrite or Copy.makeCopy, own and Copy.tipEditInWrite or Copy.tipMakeCopy, function()
    ns.LibraryUI[own and "Edit" or "Duplicate"](ns.LibraryUI, state.storyId, ns.Player:Place())
  end)
  root:CreateButton(Copy.menuSettings, function() ns.SlashHandlers.settings() end)
  root:CreateButton(Copy.menuKeys, function() ns.OpenKeybindings() end)
end)
UI.menuButton:SetSize(ns.Style.GLYPH, ns.Style.GLYPH)
UI.menuButton:SetPoint("RIGHT", frame.CloseButton, "LEFT", -4, 0)
ns.Style.Glyph(UI.menuButton, "more")
ns.Style.HoverWash(UI.menuButton)
ns.Style.Tooltip(UI.menuButton, function() return Copy.tipMenuTitle end,
  function() return Copy.tipMenuBody end)

UI.libraryButton = ns.Style.TextButton(frame, "secondary", Copy.libraryLabel,
  { height = UI.HEADER_BUTTON_H, onClick = function() ns.LibraryUI:Toggle() end })
UI.libraryButton:SetPoint("RIGHT", UI.menuButton, "LEFT", -2, 0)
ns.Style.Tooltip(UI.libraryButton, function() return Copy.tipLibraryTitle end,
  function() return Copy.tipLibraryBody end, "ANCHOR_BOTTOM")

UI.titleText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
UI.titleText:SetFontObject(ns.Style.fonts.title)
UI.titleText:SetPoint("LEFT", frame, "TOPLEFT", ns.Style.TITLE_X, -ns.Style.BAR_H / 2)
UI.titleText:SetPoint("RIGHT", UI.libraryButton, "LEFT", -4, 0)
UI.titleText:SetJustifyH("LEFT")
UI.titleText:SetWordWrap(false)
UI.titleText:SetMaxLines(1)

-- How far the story has come: a thin line under the bar, ember when live and grey in rehearsal.
UI.progress = CreateFrame("Frame", nil, frame)
UI.progress:SetHeight(UI.PROGRESS_H)
UI.progress:SetPoint("TOPLEFT", frame, "TOPLEFT", 1, -ns.Style.BAR_H - 1)
UI.progress:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -1, -ns.Style.BAR_H - 1)
UI.progressFill = UI.progress:CreateTexture(nil, "ARTWORK")
UI.progressFill:SetPoint("TOPLEFT", UI.progress, "TOPLEFT", 0, 0)
UI.progressFill:SetPoint("BOTTOMLEFT", UI.progress, "BOTTOMLEFT", 0, 0)
UI.progressPart = 0
function UI:DrawProgress()
  self.progressFill:SetShown(self.progressPart > 0)
  self.progressFill:SetWidth(math.max(0.01, self.progress:GetWidth() * self.progressPart))
end
UI.progress:SetScript("OnSizeChanged", function() UI:DrawProgress() end)

-- Bottom row: status text, and "pos / total" to the right.
UI.counterText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
UI.counterText:SetPoint("RIGHT", frame, "BOTTOMRIGHT", -PAD, UI.FOOT_Y + UI.HEADER_BUTTON_H / 2)
UI.counterText:SetJustifyH("RIGHT")
ns.Util.SetColor(UI.counterText, ns.Style.DIM_COLOR)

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
  if state.choice then return Copy.tipCounterChoiceTitle end
  return Copy.tipCounterTitle:format(state.pos, state.sendableTotal)
end, function()
  local state = ns.Player:State()
  if not state or not state.storyId then return nil end
  return state.choice and Copy.tipCounterChoiceBody or Copy.tipCounterBody
end, "ANCHOR_BOTTOM")

UI.statusText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
UI.statusText:SetPoint("LEFT", frame, "BOTTOMLEFT", PAD, UI.FOOT_Y + UI.HEADER_BUTTON_H / 2)
UI.statusText:SetPoint("RIGHT", UI.counterText, "LEFT", -8, 0)
UI.statusText:SetJustifyH("LEFT")
UI.statusText:SetWordWrap(false)
UI.statusText:SetMaxLines(1)
-- Hover for the full explanation; motion only, so the window still drags.
UI.statusHit = hitFrame(UI.statusText)
ns.Style.Tooltip(UI.statusHit, nil, function()
  return UI.statusFull or (UI.statusText:IsTruncated() and UI.statusText:GetText()) or nil
end, "ANCHOR_BOTTOM")

-- Button row: Back | Send | Skip, with 4 px gaps. Send takes whatever width is left, so it grows
-- with the window.
UI.NAV_W = 48
UI.BUTTON_GAP = 4
UI.KEY_GAP = 6 -- between the Send label and its key
UI.SEND_INSET = 16 -- room kept free inside Send, both sides together

UI.prevButton = CreateFrame("Button", nil, frame)
ns.Style.Button(UI.prevButton, "secondary")
UI.prevButton:SetSize(UI.NAV_W, UI.BUTTON_H)
UI.prevButton:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", PAD, BUTTON_Y)
UI.prevButton:SetText(Copy.backLabel)

UI.sendButton = CreateFrame("Button", "LMTYASSendButton", frame)
ns.Style.Button(UI.sendButton, "primary")
UI.sendButton:SetHeight(UI.BUTTON_H)
UI.sendButton:SetPoint("LEFT", UI.prevButton, "RIGHT", UI.BUTTON_GAP, 0)
UI.sendButton:SetText(Copy.sendLabel)
UI.sendButton:RegisterForClicks("LeftButtonUp")
UI.sendButton:GetFontString():SetWordWrap(false)

UI.skipButton = CreateFrame("Button", nil, frame)
ns.Style.Button(UI.skipButton, "secondary")
UI.skipButton:SetSize(UI.NAV_W, UI.BUTTON_H)
UI.skipButton:SetText(Copy.skipLabel)

UI.skipButton:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -PAD, BUTTON_Y)
UI.sendButton:SetPoint("RIGHT", UI.skipButton, "LEFT", -UI.BUTTON_GAP, 0)

-- The bound key beside the Send label, so the teller need not hover to find it.
UI.sendKeyText = UI.sendButton:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
ns.Util.SetColor(UI.sendKeyText, ns.Style.MUTED_COLOR)
UI.sendKeyText:SetWordWrap(false)
UI.sendKeyText:SetPoint("LEFT", UI.sendButton:GetFontString(), "RIGHT", UI.KEY_GAP, 0)
UI.sendKeyText:Hide()

-- Shows the key when Send can be pressed and both texts fit; the label itself is never cut.
function UI:UpdateSendKey()
  local button, keyText = self.sendButton, self.sendKeyText
  local label = button:GetFontString()
  local key = GetBindingKey("LMTYAS_SEND_NEXT")
  keyText:SetText(key and Copy.keyOnSendFmt:format(GetBindingText(key, true)) or Copy.noKeyShort)
  local extra = UI.KEY_GAP + keyText:GetStringWidth()
  local show = button:IsEnabled() and not self.offersNext and label:GetStringWidth() + extra <= button:GetWidth() - UI.SEND_INSET
  keyText:SetShown(show)
  -- Only a story title may be cut off; its tooltip shows all of it.
  label:SetWidth(0)
  local room = button:GetWidth() - self.SEND_INSET
  if self.nextId and label:GetStringWidth() > room then label:SetWidth(room) end
  -- Centre label and key as a pair.
  label:ClearAllPoints()
  label:SetPoint("CENTER", button, "CENTER", show and -extra / 2 or 0, 0)
end

-- Tooltips on the bottom row. Bodies read Player state at hover time and explain disabled buttons.
do
  local function noStory(state) return not state or not state.storyId end
  ns.Style.Tooltip(UI.prevButton, function() return Copy.tipPrevTitle end, function()
    local state = ns.Player:State()
    if noStory(state) then return Copy.tipRestartNoStory end
    if ns.Player:PrevSendable(state.index) == nil then return Copy.tipPrevAtStart end
    return Copy.tipPrevBody
  end)
  ns.Style.Tooltip(UI.skipButton, function() return Copy.tipSkipTitle end, function()
    local state = ns.Player:State()
    if noStory(state) then return Copy.tipRestartNoStory end
    if state.finished then return Copy.tipSkipFinished end
    return Copy.tipSkipBody
  end)
  -- Send: state-specific text, plus the live bound key (never cached) in every state.
  local function keyLine()
    local k1 = GetBindingKey("LMTYAS_SEND_NEXT")
    if k1 then return Copy.keyFmt:format(GetBindingText(k1)) end
    return Copy.noKey
  end
  ns.Style.Tooltip(UI.sendButton, function()
    local state = ns.Player:State()
    if noStory(state) then return Copy.tipSendNoStoryTitle end
    if state.choice then return Copy.tipSendChoiceTitle end
    if state.rehearsing then return state.finished and Copy.rehearsalDoneLabel or Copy.rehearseLineLabel end
    if state.finished then return UI:EndLabel() end
    return UI:SendLabel(state)
  end, function()
    local state = ns.Player:State()
    local body
    if noStory(state) then
      body = Copy.tipSendNoStoryBody
    elseif state.choice then
      body = Copy.tipSendChoiceBody
    elseif state.rehearsing then
      body = state.finished and Copy.tipRehearsalDoneBody or Copy.tipRehearseLineBody
    elseif state.finished then
      return UI.nextId and Copy.tipNextTonightBody or Copy.tipNextStoryBody -- no key line: the key does nothing here
    else
      body = state.line.kind == "yell" and Copy.tipYellBody or Copy.tipSendBody
    end
    return body .. "\n" .. keyLine()
  end)
end

-- Banner under the header, only while rehearsing. It takes its height from the list.
UI.rehearsalBanner = CreateFrame("Frame", nil, frame)
UI.rehearsalBanner:SetHeight(UI.BANNER_H)
UI.rehearsalBanner:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD, LIST_TOP)
UI.rehearsalBanner:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -PAD, LIST_TOP)
do
  local banner = UI.rehearsalBanner
  local border = banner:CreateTexture(nil, "BACKGROUND", nil, 0)
  border:SetAllPoints(banner)
  border:SetColorTexture(ns.Style.C.edge[1], ns.Style.C.edge[2], ns.Style.C.edge[3], 1)
  local fill = banner:CreateTexture(nil, "BACKGROUND", nil, 1)
  fill:SetPoint("TOPLEFT", banner, "TOPLEFT", 1, -1)
  fill:SetPoint("BOTTOMRIGHT", banner, "BOTTOMRIGHT", -1, 1)
  fill:SetColorTexture(ns.Style.C.banner[1], ns.Style.C.banner[2], ns.Style.C.banner[3], 1)
  UI.bannerTitle = banner:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  UI.bannerTitle:SetPoint("LEFT", banner, "LEFT", 8, 0)
  UI.bannerTitle:SetText(Copy.bannerTitle)
  UI.bannerText = banner:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  UI.bannerText:SetPoint("LEFT", UI.bannerTitle, "RIGHT", 8, 0)
  UI.bannerText:SetWordWrap(false)
  UI.bannerText:SetText(Copy.bannerText)
  -- The way back to telling for real is always in sight.
  UI.endButton = CreateFrame("Button", nil, banner)
  ns.Style.Button(UI.endButton, "secondary")
  UI.endButton:SetNormalFontObject(_G.GameFontNormalSmall)
  UI.endButton:SetHighlightFontObject(_G.GameFontHighlightSmall)
  UI.endButton:SetHeight(UI.HEADER_BUTTON_H)
  UI.endButton:SetText(Copy.endRehearsalLabel)
  ns.Style.FitButton(UI.endButton)
  UI.endButton:SetPoint("RIGHT", banner, "RIGHT", 0, 0)
  UI.endButton:SetScript("OnClick", function() LMTYAS_ToggleRehearsal() end)
  ns.Style.Tooltip(UI.endButton, function() return Copy.endRehearsalLabel end,
    function() return Copy.tipEndRehearsalBody end)
  ns.Util.SetColor(UI.bannerText, ns.Style.MUTED_COLOR)
  banner:Hide()
end

UI.list = CreateFrame("Frame", nil, frame, "WowScrollBoxList")
local listTop, stripH = LIST_TOP, 0 -- the banner takes from the top, the audience's replies from the bottom
local function anchorList()
  UI.list:ClearAllPoints()
  UI.list:SetPoint("TOPLEFT", frame, "TOPLEFT", 1, listTop)
  UI.list:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -UI.SCROLLBAR_W, LIST_BOTTOM + stripH)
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
local function isEditable(i, r)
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
  local editing, editable = i == UI.editingIndex, isEditable(i, r)
  row.EditButton:SetShown(editable and not editing)
  row.Text:SetPoint("TOPRIGHT", row, "TOPRIGHT", editable and -(UI.EDIT_W + 10) or -4, -UI.ROW_PAD)
  placeEditor(row, editing)
  -- A waiting choice is a question to the audience; its options below are what is lit.
  row.Highlight:SetShown(phase == "current" and r.kind ~= "choice")
  row:SetAlpha(phase == "passed" and UI.PASSED_ALPHA or 1)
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
  local editable = r ~= nil and isEditable(element.index, r)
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

local COLORS = {
  neutral = HIGHLIGHT_FONT_COLOR,
  error = RED_FONT_COLOR,
  warning = ORANGE_FONT_COLOR,
  finished = GRAY_FONT_COLOR,
}

-- A row hint borrows the status line: { row, text, color, full } of what it covers. Every real
-- status goes through SetStatus and so wins over the hint.
local covered

function UI:SetStatus(text, colorKey, full)
  covered = nil
  self.statusFull = full
  self.statusColor = colorKey or "neutral"
  setColor(self.statusText, COLORS[colorKey] or COLORS.neutral)
  self.statusText:SetText(text or "")
end

function UI:ShowHint(row, text)
  if covered then
    covered.row = row
  else
    covered = { row = row, text = self.statusText:GetText(), color = self.statusColor, full = self.statusFull }
  end
  self.statusFull = nil
  setColor(self.statusText, ns.Style.MUTED_COLOR)
  self.statusText:SetText(text)
end

function UI:HideHint(row)
  if covered and covered.row == row then self:SetStatus(covered.text, covered.color, covered.full) end
end

-- Status that survives a refresh with no cause (window shown again).
local lastStatus = { text = "", color = "neutral" }
function UI:SetBaseStatus(text, colorKey, full)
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
  ns.Style.FitRows(self.list, rowHeight)
  self.list:ReinitializeFrames()
end

function UI:Relayout()
  ns.Style.FitRows(self.list, rowHeight)
  self:ScrollToCurrent(ns.Player:State())
end

-- Height of the list when nothing stands under it.
function UI:ListRoom()
  return frame:GetHeight() + listTop - LIST_BOTTOM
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

-- What the button offers when the story is finished: the next one in Tonight, or the Library.
function UI:EndLabel()
  local story = self.nextId and ns.Library[self.nextId]
  return story and Copy.nextTonightFmt:format(ns.Story.Sanitize(story.title)) or Copy.nextStoryLabel
end

-- A yell is heard far away, so the button says it before it is pressed.
function UI:SendLabel(state)
  return state.line and state.line.kind == "yell" and Copy.yellLabel or Copy.sendLabel
end

-- Causes by which the teller has chosen a line.
local CHOSEN = { load = true, resume = true, restart = true, jump = true, prev = true }

-- Remembers when the Send button changed what it does without the teller asking for it.
function UI:NoteSwap(offersNext, cause)
  if offersNext ~= self.offersNext then
    self.offersNext = offersNext
    -- An echo can turn the button back into Send on its own; every other way back is the teller's.
    local surprise = offersNext or cause == "failed" or cause == "unconfirmed"
    self.swappedAt = surprise and GetTime() or nil
  elseif CHOSEN[cause] then
    self.swappedAt = nil
  end
end

-- Everything that tells live from rehearsal, set from the state on every refresh so that no path can
-- leave it wrong. Returns true when the list was moved.
-- offersNext: the live story is finished and the Send button leads to the next one.
function UI:ShowMode(rehearsing, offersNext, cause)
  self:NoteSwap(offersNext, cause)
  local c = rehearsing and ns.Style.C.edge or ns.Style.C.ember
  self.progressFill:SetColorTexture(c[1], c[2], c[3], 1)
  self.sendButton.lmtyasSetEmber(not rehearsing and not offersNext)
  self.nextId = offersNext and ns.Lists.NextTonight(ns.Player:State().storyId) or nil
  if self.rehearsalBanner:IsShown() == rehearsing then return false end
  self.rehearsalBanner:SetShown(rehearsing)
  listTop = rehearsing and LIST_TOP - UI.BANNER_H - 8 or LIST_TOP
  anchorList()
  return true
end

function UI:ShowNoStory()
  self.titleText:SetText(Copy.noStoryTitle)
  self.counterText:SetText("")
  self.progressPart = 0
  self:DrawProgress()
  self.sendButton:SetEnabled(false)
  self.prevButton:SetEnabled(false)
  self.skipButton:SetEnabled(false)
  self:ShowMode(false, false)
  self:UpdateSendKey()
  self:SetStatus(Copy.errors.no_story, "error", Copy.noStoryBody)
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

function UI:ShowButtons(state)
  local rehearsing = state.rehearsing
  local label, enabled
  if state.choice then
    label, enabled = Copy.pickLabel, false
  elseif state.finished then
    label, enabled = rehearsing and Copy.rehearsalDoneLabel or self:EndLabel(), not rehearsing
  else
    label, enabled = rehearsing and Copy.rehearseLineLabel or self:SendLabel(state), true
  end
  self.sendButton:SetText(label)
  self.sendButton:SetEnabled(enabled)
  self:UpdateSendKey()
  self.prevButton:SetEnabled(ns.Player:PrevSendable(state.index) ~= nil)
  self.skipButton:SetEnabled(not state.finished)
end

local function ready() return Copy.ready, "neutral", Copy.readyFull end

-- What the status line says after each cause: text, colour and full text. Nothing: it stays.
local STATUS = {
  load = ready,
  sent = function(state, result)
    if state.finished then return Copy.finished, "finished", Copy.finishedFull end
    local said = Copy.sent[result.kind]:format(result.pos)
    return said, "neutral", said .. Copy.sentMore
  end,
  prev = function(state) return Copy.movedBack:format(state.pos) end,
  jump = function(state) return Copy.jumped:format(state.pos) end,
  skip = function(state)
    if not state.finished then return Copy.skipped:format(state.pos) end
    if state.rehearsing then return Copy.rehearsalFinished, "finished" end
    return Copy.finishedSkipped, "finished", Copy.finishedFull
  end,
  restart = function(state) return state.rehearsing and Copy.rehearsalStart or Copy.restarted end,
  resume = function(state, result)
    local notice = result and result.notice
    if notice == "same" then return Copy.resumed:format(state.pos) end
    if notice == "updated" then return Copy.resumeUpdated:format(state.pos) end
    if notice == "changed" then return Copy.resumeChanged end
    return ready()
  end,
  late = function(state)
    local n = state.finished and state.pos or state.pos - 1
    return Copy.late:format(n), "neutral", Copy.lateFull:format(n)
  end,
  pick = function(state)
    -- The event comes before Choose has filled in result.option, so look for the last answer.
    for i = #state.rows, 1, -1 do
      local r = state.rows[i]
      if r.kind == "choice" and r.picked then return Copy.picked:format(r.picked, r.options[r.picked]) end
    end
  end,
  rehearse = function() return Copy.rehearsalStart end,
  rehearsed = function(state, result)
    if state.finished then return Copy.rehearsalFinished, "finished" end
    return Copy.rehearsedLine:format(result.pos)
  end,
  rehearse_end = function(state)
    return state.finished and Copy.rehearsalEndedDone or Copy.rehearsalEnded:format(state.pos)
  end,
}

-- What was heard or not matters more than a waiting choice.
local ECHO_CAUSES = { failed = true, unconfirmed = true, late = true, lateclear = true }

function UI:ShowCause(state, result, cause)
  if cause == nil then
    self:SetStatus(lastStatus.text, lastStatus.color, lastStatus.full)
  elseif state.choice and not ECHO_CAUSES[cause] then
    self:SetBaseStatus(Copy.choiceStatus, "neutral")
  elseif STATUS[cause] then
    local text, color, full = STATUS[cause](state, result)
    if text then self:SetBaseStatus(text, color or "neutral", full) end
  end
end

-- Renders the prompter from Player state. The status line changes only when a cause is given.
function UI:Refresh(state, result, cause)
  if not state or not state.storyId then return self:ShowNoStory() end
  local moved = self:ShowMode(state.rehearsing == true, state.finished and not state.rehearsing, cause)
  self.titleText:SetText(state.title)
  self.counterText:SetText(state.pos .. " / " .. state.sendableTotal .. (state.choice and "+" or ""))
  self.progressPart = state.finished and 1 or math.max(0, state.pos - 1) / math.max(1, state.sendableTotal)
  self:DrawProgress()
  self:ShowRows(state, cause)
  self:ShowButtons(state)
  self:ShowCause(state, result, cause)
  -- Relayout also scrolls; it is needed when the banner changed the list's height.
  if moved then self:Relayout() else self:ScrollToCurrent(state) end
end

-- The end was reached without sending the last line, or Send was pressed there again.
function UI:ShowFinished()
  if ns.Player:IsRehearsing() then
    UI:SetBaseStatus(Copy.rehearsalFinished, "finished")
  else
    UI:SetBaseStatus(Copy.finishedSkipped, "finished", Copy.finishedFull)
  end
end

function UI:ShowNavRefusal(reason)
  self:SetStatus(Copy.errors[reason] or Copy.errors.error, "error",
    Copy.errorsFull[reason] or Copy.errorsFull.error)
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
  if discarded and state.storyId then UI:SetStatus(Copy.editDiscarded, "warning", Copy.editDiscardedFull) end
end)

ns.Events:On("SEND_FAILED", function(state, result)
  UI:Refresh(state, result, "failed")
  local copy = Copy.errors[result.reason] or Copy.errors.error
  local full = Copy.errorsFull[result.reason] or Copy.errorsFull.error
  UI:SetBaseStatus(copy, "error", full)
  -- An async failure (echo timeout) has no press to report it; tell the teller in chat too.
  if result.async and not UI:IsShown() then ns.Print(full) end
end)

ns.Events:On("SEND_UNCONFIRMED", function(state, p)
  UI:Refresh(state, nil, "unconfirmed")
  local pos = 0
  for i = 1, math.min(p.idx, #state.rows) do
    if ns.Story.IsSendable(state.rows[i].kind) then pos = pos + 1 end
  end
  local copy = Copy.unconfirmed:format(pos)
  local full = Copy.unconfirmedFull:format(pos)
  UI:SetBaseStatus(copy, "warning", full)
  if not UI:IsShown() then ns.Print(full) end
end)

-- Tonight, or a title in it, changed while the button offers the next story.
local function updateNext()
  if not UI.offersNext then return end
  UI.nextId = ns.Lists.NextTonight(ns.Player:State().storyId)
  UI.sendButton:SetText(UI:EndLabel())
  UI:UpdateSendKey()
end
ns.Events:On("LISTS_CHANGED", updateNext)
ns.Events:On("LIBRARY_CHANGED", updateNext)

-- The button has two meanings: speak in public, or go to the next story. A click right after it
-- changed was meant for the other one, so it is ignored. The key only ever sends.
UI.SWAP_GUARD = 0.6
UI.sendButton:SetScript("OnClick", function()
  if UI.swappedAt and GetTime() - UI.swappedAt < UI.SWAP_GUARD then return end
  if not UI.offersNext then
    LMTYAS_SendNext()
  elseif UI.nextId then
    ns.LibraryUI:Tell(UI.nextId)
    UI.swappedAt = GetTime() -- the button is Send now: a double click must not speak the first line
  else
    ns.LibraryUI:Open()
  end
end)
UI.prevButton:SetScript("OnClick", function() LMTYAS_Prev() end)
UI.skipButton:SetScript("OnClick", function() LMTYAS_Skip() end)
-- Send is stretched with the window, and a binding can change while the prompter is open.
UI.sendButton:SetScript("OnSizeChanged", function() UI:UpdateSendKey() end)
ns.RegisterEvent("UPDATE_BINDINGS", function() UI:UpdateSendKey() end)
-- OnShow refreshes the key too, through Refresh.
-- A hook, because SetScript would remove the one from Style.Window.
UI.frame:HookScript("OnShow", function()
  UI:Refresh(ns.Player:State(), nil, nil)
  UI:Relayout()
end)
-- In a window of another width the lines wrap in other places, also while it is being dragged.
UI.frame:HookScript("OnSizeChanged", function()
  if UI:IsShown() then UI:Relayout() end
end)

-- Escape closes the frames that are named in UISpecialFrames. The teller can take the prompter out.
function UI.ApplyEscape()
  for i = #UISpecialFrames, 1, -1 do
    if UISpecialFrames[i] == "LMTYASMainFrame" then table.remove(UISpecialFrames, i) end
  end
  if ns.DB.ui.escapeCloses then tinsert(UISpecialFrames, "LMTYASMainFrame") end
end
ns.Events:On("DB_READY", function()
  if type(ns.DB.ui.escapeCloses) ~= "boolean" then ns.DB.ui.escapeCloses = true end
  UI.ApplyEscape()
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
