local _, ns = ...

-- Import window: paste marked-up text on the left, see a live line-by-line preview on the
-- right, set a title, Save and tell it. Pure data: nothing here ever sends chat.
-- The debounce timer below only re-parses; it never touches the send path.
local Import = {}
ns.Import = Import

local PAD = 12
local TOP = -34
local BUTTON_W, BUTTON_H = 100, 24
local LINE_W, BADGE_W = 34, 58
local ROW_MIN, ROW_VPAD, MSG_H = 18, 6, 13
local SCROLLBAR_W = 20
local GRAY, RED, ORANGE = GRAY_FONT_COLOR, RED_FONT_COLOR, ORANGE_FONT_COLOR

Import.DEBOUNCE = 0.3

local function trim(s)
  return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function copy() return ns.Copy end

local frame = CreateFrame("Frame", "LMTYASImportFrame", UIParent, "BasicFrameTemplateWithInset")
Import.frame = frame
frame:SetFrameStrata("DIALOG")
ns.Window.Setup(frame, function()
  local ui = ns.DB.ui
  if type(ui.import) ~= "table" then ui.import = {} end
  return ui.import
end, { defaultW = 760, defaultH = 460, minW = 560, minH = 320 })
if frame.TitleText then frame.TitleText:SetText("Import a story") end
frame:Hide()
-- Deliberately not in UISpecialFrames: Escape must not discard a pasted draft.

local titleLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
titleLabel:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD, TOP - 4)
titleLabel:SetText("Title")

Import.titleBox = CreateFrame("EditBox", nil, frame, "InputBoxTemplate")
Import.titleBox:SetSize(300, 20)
Import.titleBox:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD + 50, TOP)
Import.titleBox:SetAutoFocus(false)
Import.titleBox:SetMaxBytes(ns.Story.TITLE_MAX + 1)
Import.titleBox:SetScript("OnTextChanged", function() Import:UpdateSaveState() end)
Import.titleBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

-- Paste box (left half) with its scroll bar.
Import.box = CreateFrame("Frame", nil, frame, "ScrollingEditBoxTemplate")
Import.box:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD, TOP - 34)
Import.box:SetPoint("BOTTOMRIGHT", frame, "BOTTOM", -24, 64)
local editBox = Import.box:GetEditBox()
if editBox then editBox:SetMaxBytes(ns.Story.MAX_SOURCE_BYTES + 4096) end
Import.scrollBar = CreateFrame("EventFrame", nil, frame, "MinimalScrollBar")
Import.scrollBar:SetPoint("TOPLEFT", Import.box, "TOPRIGHT", 4, 0)
Import.scrollBar:SetPoint("BOTTOMLEFT", Import.box, "BOTTOMRIGHT", 4, 0)
if ScrollUtil and ScrollUtil.RegisterScrollBoxWithScrollBar and Import.box:GetScrollBox() then
  ScrollUtil.RegisterScrollBoxWithScrollBar(Import.box:GetScrollBox(), Import.scrollBar)
end
Import.box:RegisterCallback("OnTextChanged", function() Import:Schedule() end, Import)

-- Right column: summary on top, preview list below.
Import.summary = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
Import.summary:SetPoint("TOPLEFT", frame, "TOP", 8, TOP - 34)
Import.summary:SetPoint("RIGHT", frame, "RIGHT", -PAD, 0)
Import.summary:SetJustifyH("LEFT")
Import.summary:SetJustifyV("TOP")
Import.summary:SetWordWrap(true)

Import.preview = CreateFrame("Frame", nil, frame, "WowScrollBoxList")
Import.preview:SetPoint("TOPLEFT", frame, "TOP", 8, TOP - 84)
Import.preview:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -(PAD + SCROLLBAR_W), 64)
Import.previewBar = CreateFrame("EventFrame", nil, frame, "MinimalScrollBar")
Import.previewBar:SetPoint("TOPLEFT", Import.preview, "TOPRIGHT", 4, 0)
Import.previewBar:SetPoint("BOTTOMLEFT", Import.preview, "BOTTOMRIGHT", 4, 0)
Import.view = CreateScrollBoxListLinearView(0, 0, 0, 0, 2)
ScrollUtil.InitScrollBoxListWithScrollBar(Import.preview, Import.previewBar, Import.view)

-- Hidden FontString that measures wrapped row text for the extent calculator.
local measure = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
measure:SetWordWrap(true)
measure:Hide()

local function textWidth()
  return math.max(60, (Import.preview:GetWidth() or 300) - LINE_W - BADGE_W - 12)
end

local function setColor(fs, c)
  fs:SetTextColor(c.r, c.g, c.b)
end

-- Status line: Save feedback (failures).
Import.status = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
Import.status:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", PAD, PAD)
Import.status:SetPoint("RIGHT", frame, "RIGHT", -(PAD * 2 + BUTTON_W * 2), 0)
Import.status:SetJustifyH("LEFT")

Import.cancelButton = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
Import.cancelButton:SetSize(BUTTON_W, BUTTON_H)
Import.cancelButton:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -PAD, PAD + 8)
Import.cancelButton:SetText("Cancel")
Import.cancelButton:SetScript("OnClick", function() frame:Hide() end)

Import.saveButton = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
Import.saveButton:SetSize(BUTTON_W, BUTTON_H)
Import.saveButton:SetPoint("RIGHT", Import.cancelButton, "LEFT", -8, 0)
Import.saveButton:SetText("Save")
Import.saveButton:SetEnabled(false)
Import.saveButton:SetScript("OnClick", function() Import:Save() end)

Import.editingId = nil
Import.last = nil
Import.summaryBase = ""

-- "%d error(s), %d warning(s)" with each "(s)" resolved against its own count.
local function countsLine(errors, warnings)
  local counts, i = { errors, warnings }, 0
  local line = copy().importSummary:format(errors, warnings)
  return (line:gsub("%(s%)", function()
    i = i + 1
    return counts[i] == 1 and "" or "s"
  end))
end

-- Pure: turns a Parse.Run result into preview elements (one per item, problems attached
-- to their line; story-level messages first). Every string is sanitized.
function Import:BuildPreview(result)
  local S = ns.Story
  local out = {}
  for _, e in ipairs(result.errors) do
    if e.line == 0 then out[#out + 1] = { kind = "error", badge = "ERROR", text = S.Sanitize(e.msg), msgs = {} } end
  end
  for _, w in ipairs(result.warnings) do
    if w.line == 0 then out[#out + 1] = { kind = "warning", badge = "WARN", text = S.Sanitize(w.msg), msgs = {} } end
  end
  local byLine = {}
  for _, it in ipairs(result.items) do
    if it.line ~= 0 then
      local el = { line = it.line, kind = it.kind, badge = tostring(it.kind or "body"):upper(), msgs = {}, parts = it.parts }
      local text = it.text or ""
      if it.kind == "section" then
        text = "@" .. tostring(it.label or it.text or "")
      elseif it.kind == "option" then
        text = tostring(it.label or it.text or "") .. "  -> @" .. tostring(it.target or "")
      elseif it.kind == "goto" then
        text = "-> @" .. tostring(it.target or "")
      elseif it.kind == "anim" then
        text = S.ANIM_NAMES[it.token] or tostring(it.token or "")
      end
      el.text = S.Sanitize(text)
      if it.kind == "say" or it.kind == "emote" then
        local level, label = S.ByteFlag({
          kind = it.kind, split = (it.parts or 1) > 1, part = 1, parts = it.parts or 1,
        }, el.text)
        el.flagLevel, el.flag = level, label
      end
      out[#out + 1] = el
      byLine[it.line] = el
    end
  end
  local function attach(list, sev)
    for _, m in ipairs(list) do
      if m.line ~= 0 then
        local el = byLine[m.line]
        if el and el.kind ~= "error" then
          el.msgs[#el.msgs + 1] = { sev = sev, msg = S.Sanitize(m.msg) }
        elseif not el then
          out[#out + 1] = { line = m.line, kind = sev, badge = sev == "error" and "ERROR" or "WARN",
            text = S.Sanitize(m.msg), msgs = {} }
        end
      end
    end
  end
  attach(result.errors, "error")
  attach(result.warnings, "warning")
  return out
end

Import.view:SetElementInitializer("Button", function(row, el)
  if not row.lmtyasInit then
    row.lmtyasInit = true
    row.Num = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    row.Num:SetPoint("TOPLEFT", row, "TOPLEFT", 0, -4)
    row.Num:SetWidth(LINE_W)
    row.Num:SetJustifyH("RIGHT")
    row.Badge = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    row.Badge:SetPoint("TOPLEFT", row, "TOPLEFT", LINE_W + 4, -4)
    row.Badge:SetWidth(BADGE_W)
    row.Badge:SetJustifyH("LEFT")
    row.Text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.Text:SetPoint("TOPLEFT", row, "TOPLEFT", LINE_W + BADGE_W + 8, -4)
    row.Text:SetPoint("TOPRIGHT", row, "TOPRIGHT", -4, -4)
    row.Text:SetWordWrap(true)
    row.Text:SetJustifyH("LEFT")
    row.Text:SetJustifyV("TOP")
    row.Flag = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.Flag:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -4, 2)
    row.Flag:SetJustifyH("RIGHT")
    row.Msg = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.Msg:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", LINE_W + BADGE_W + 8, 2)
    row.Msg:SetPoint("RIGHT", row, "RIGHT", -4, 0)
    row.Msg:SetJustifyH("LEFT")
  end
  row.Num:SetText(el.line and tostring(el.line) or "")
  setColor(row.Num, GRAY)
  row.Badge:SetText(el.badge)
  row.Text:SetText(el.text)
  local c = HIGHLIGHT_FONT_COLOR
  if el.kind == "error" then
    c = RED
  elseif el.kind == "warning" then
    c = ORANGE
  elseif el.kind == "note" or el.kind == "section" or el.kind == "choice" then
    c = GRAY
  end
  setColor(row.Text, c)
  setColor(row.Badge, (el.kind == "error") and RED or NORMAL_FONT_COLOR)
  if el.flag then
    row.Flag:SetText(el.flag)
    setColor(row.Flag, el.flagLevel == "warn" and ORANGE or RED)
  else
    row.Flag:SetText("")
  end
  local lines, worst = {}, nil
  for _, m in ipairs(el.msgs) do
    lines[#lines + 1] = m.msg
    if m.sev == "error" then worst = "error" elseif not worst then worst = "warning" end
  end
  row.Msg:SetText(table.concat(lines, "\n"))
  setColor(row.Msg, worst == "error" and RED or ORANGE)
end)

Import.view:SetElementExtentCalculator(function(_, el)
  measure:SetWidth(textWidth())
  measure:SetText(el.text or "")
  local h = math.max(ROW_MIN, (measure:GetStringHeight() or 0) + ROW_VPAD)
  h = h + #el.msgs * MSG_H
  if el.flag and #el.msgs == 0 then h = h + MSG_H end
  return h
end)

function Import:UpdateSaveState()
  local S, Copy = ns.Story, copy()
  local res = self.last
  local source = self.box:GetText() or ""
  local title = trim(self.titleBox:GetText() or "")
  if not res or trim(source) == "" then
    self.saveButton:SetEnabled(false)
    return
  end
  local reason
  if #res.errors > 0 then
    reason = Copy.importFixErrors
  elseif title == "" then
    reason = Copy.importNeedTitle
  elseif #title > S.TITLE_MAX then
    reason = "The title is too long (" .. S.TITLE_MAX .. " bytes max)."
  end
  self.summary:SetText(self.summaryBase .. (reason and ("\n" .. reason) or ""))
  self.saveButton:SetEnabled(reason == nil)
end

function Import:Refresh()
  local Copy = copy()
  local source = self.box:GetText() or ""
  self.last = ns.Parse.Run(source)
  local res = self.last
  self.status:SetText("")

  if trim(source) == "" then
    self.summaryBase = Copy.importEmpty
    self.summary:SetText(Copy.importEmpty)
    self.preview:SetDataProvider(CreateDataProvider({}))
    self.saveButton:SetEnabled(false)
    return
  end

  local st = res.stats
  self.summaryBase = ("%d lines: %d say, %d emote, %d anim, %d notes"):format(
    st.say + st.emote + st.anim + st.note, st.say, st.emote, st.anim, st.note)
    .. "\n" .. countsLine(#res.errors, #res.warnings)
  self.preview:SetDataProvider(CreateDataProvider(self:BuildPreview(res)))
  self:UpdateSaveState()
end

-- Re-parses about 0.3 s after the last change. The generation counter drops stale timers.
-- The callback only refreshes the preview; it never sends chat.
local gen = 0
function Import:Schedule()
  gen = gen + 1
  local mine = gen
  C_Timer.After(Import.DEBOUNCE, function()
    if mine == gen and frame:IsShown() then Import:Refresh() end
  end)
end

-- Dialogs are built on first use: ns.Copy (Entry.lua) loads after this file. The text is
-- "%s" and the caller passes the finished sentence, so titles can never inject format codes.
local function ensureDialog()
  local Copy = copy()
  if not StaticPopupDialogs["LMTYAS_TITLE_CLASH"] then
    StaticPopupDialogs["LMTYAS_TITLE_CLASH"] = {
      text = "%s",
      button1 = Copy.replaceLabel,
      button2 = Copy.cancelLabel,
      button3 = Copy.saveAsNewLabel,
      OnAccept = function(_, data) Import:Commit("replace", data) end,
      OnAlt = function(_, data) Import:Commit("new", data) end,
      timeout = 0, whileDead = true, hideOnEscape = true,
    }
  end
end

function Import:Commit(mode, data)
  if type(data) ~= "table" then return end
  local ok, result
  if mode == "replace" then
    ok, result = ns.Own.Save(data.title, data.source, data.otherId)
  elseif mode == "new" then
    ok, result = ns.Own.Save(ns.Own.UniqueTitle(data.title), data.source, nil)
  else
    ok, result = ns.Own.Save(data.title, data.source, self.editingId)
  end
  if not ok then
    self.status:SetText(ns.Story.Sanitize(tostring(result[1] or "The story could not be saved.")))
    return
  end
  local record = ns.Own.Get(result)
  local loaded = ns.Player:State().storyId
  frame:Hide()
  self.editingId = nil
  self.box:SetText("")
  self.titleBox:SetText("")
  print("lmtyas: " .. copy().importSaved:format(ns.Story.Sanitize(record and record.title or data.title)))
  if loaded ~= result then
    ns.Player:Load(result, { resume = true })
    ns.UI:Show()
  end
end

function Import:Save()
  self:Refresh()
  local res = self.last
  local title = trim(self.titleBox:GetText() or "")
  local source = self.box:GetText() or ""
  if not res or #res.errors > 0 or title == "" then return end
  local other = ns.Own.FindByTitle(title)
  if other and other ~= self.editingId then
    ensureDialog()
    StaticPopup_Show("LMTYAS_TITLE_CLASH", copy().titleClash:format(ns.Story.Sanitize(title)), nil,
      { otherId = other, title = title, source = source })
    return
  end
  self:Commit("direct", { title = title, source = source })
end

-- Opens the window. With an own story id it is pre-filled for editing; otherwise the
-- current draft is kept.
function Import:Open(storyId)
  local record = ns.Own.Get(storyId)
  if record then
    self.editingId = storyId
    self.titleBox:SetText(record.title)
    self.box:SetText(record.source)
  else
    self.editingId = nil
  end
  frame:Show()
  self:Refresh()
  self.box:SetFocus()
end

ns.SlashHandlers.import = function() Import:Open() end
