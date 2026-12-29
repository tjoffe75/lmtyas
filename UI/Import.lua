local _, ns = ...
local Copy = ns.Copy

-- Import window: paste marked-up text on the left, see a live line-by-line preview on the
-- right, set a title and Save. It is the Write page of the main window. Pure data: nothing here ever sends chat.
-- The debounce timer below only re-parses; it never touches the send path.
local Import = {}
ns.Import = Import

local PAD = 12
local TOP = -ns.Style.BAR_H - 10
local BUTTON_W, BUTTON_H = 100, 24
local LINE_W, BADGE_W = 34, 58
local ROW_MIN, ROW_VPAD, MSG_H = 18, 6, 13
local SCROLLBAR_W = 20
local GRAY, RED, ORANGE = GRAY_FONT_COLOR, RED_FONT_COLOR, ORANGE_FONT_COLOR

Import.DEBOUNCE = 0.3
Import.BOX_BYTES = 70000 -- room for one part of a backup (Share.PART_BYTES)

local trim = ns.Util.Trim

local frame = CreateFrame("Frame", "LMTYASImportFrame", UIParent)
Import.frame = frame
ns.Style.Window(frame, Copy.importNew)
ns.Main.Page("write", frame, function() Import:Resume() end)
-- What is being written, to the right in the title bar.
frame.TitleText:SetFontObject(ns.Style.fonts.small)
ns.Util.SetColor(frame.TitleText, ns.Style.DIM_COLOR) -- not a button

local titleLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
titleLabel:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD, TOP - 4)
titleLabel:SetText(Copy.importTitleLabel)

Import.titleBox = CreateFrame("EditBox", nil, frame, "InputBoxTemplate")
Import.titleBox:SetSize(300, 20)
Import.titleBox:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD + 50, TOP)
Import.titleBox:SetAutoFocus(false)
ns.Style.Input(Import.titleBox)
Import.titleBox:SetMaxBytes(ns.Story.TITLE_MAX + 1)
Import.titleBox:SetScript("OnTextChanged", function() Import:UpdateSaveState() end)
Import.titleBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

-- Details saved with the story: zone, tone, faction, suits, tags and what it is about.
local ROW_A, ROW_B, ROW_C = TOP - 28, TOP - 56, TOP - 84
local function metaLabel(text, x, y)
  local fs = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  fs:SetPoint("TOPLEFT", frame, "TOPLEFT", x, y - 4)
  fs:SetText(text)
  return fs
end
local function metaBox(x, y, w)
  local b = CreateFrame("EditBox", nil, frame, "InputBoxTemplate")
  b:SetSize(w, 20)
  b:SetPoint("TOPLEFT", frame, "TOPLEFT", x, y)
  b:SetAutoFocus(false)
  ns.Style.Input(b)
  b:SetMaxBytes(ns.Story.META_LIMITS.summary + 1)
  b:SetScript("OnTextChanged", function() Import:UpdateDetails() end)
  b:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
  return b
end
Import.zoneLabel = metaLabel(Copy.filterZone, PAD, ROW_A)
Import.zoneBox = metaBox(PAD + 50, ROW_A, 160)
Import.toneDropdown = CreateFrame("DropdownButton", nil, frame, "WowStyle1DropdownTemplate")
Import.toneDropdown:SetWidth(110)
ns.Style.Dropdown(Import.toneDropdown)
Import.toneDropdown:SetDefaultText(Copy.noTone)
Import.toneDropdown:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD + 224, ROW_A + 2)
Import.factionDropdown = CreateFrame("DropdownButton", nil, frame, "WowStyle1DropdownTemplate")
Import.factionDropdown:SetWidth(120)
ns.Style.Dropdown(Import.factionDropdown)
Import.factionDropdown:SetDefaultText(Copy.anyFaction)
Import.factionDropdown:SetPoint("LEFT", Import.toneDropdown, "RIGHT", 4, 0)
Import.suitsLabel = metaLabel(Copy.detailSuits, PAD, ROW_B)
Import.suitsBox = metaBox(PAD + 50, ROW_B, 160)
Import.tagsLabel = metaLabel(Copy.detailTags, PAD + 224, ROW_B)
Import.tagsBox = metaBox(PAD + 270, ROW_B, 180)
Import.aboutLabel = metaLabel(Copy.detailAbout, PAD, ROW_C)
Import.aboutBox = metaBox(PAD + 50, ROW_C, 400)

Import.meta = { tone = nil, faction = nil }

-- Folds the rows above, so that title and text come first.
local DETAILS_H = 84
local detailWidgets = {
  Import.zoneLabel, Import.zoneBox, Import.toneDropdown, Import.factionDropdown,
  Import.suitsLabel, Import.suitsBox, Import.tagsLabel, Import.tagsBox,
  Import.aboutLabel, Import.aboutBox,
}
Import.detailsButton = CreateFrame("Button", nil, frame)
ns.Style.Button(Import.detailsButton, "secondary")
Import.detailsButton:SetSize(80, 20)
Import.detailsButton:SetPoint("LEFT", Import.titleBox, "RIGHT", 8, 0)
Import.detailsButton:SetScript("OnClick", function() Import:SetDetailsOpen(not Import.detailsOpen) end)

local function radioMenu(dropdown, field, anyLabelKey, values)
  dropdown:SetupMenu(function(_, root)
    local function add(label, value)
      root:CreateRadio(label, function() return Import.meta[field] == value end, function()
        Import.meta[field] = value
        Import:UpdateDetails()
      end)
    end
    add(Copy[anyLabelKey], nil)
    for _, v in ipairs(values) do add(v, v) end
  end)
end
radioMenu(Import.toneDropdown, "tone", "noTone", ns.Story.TONES)
radioMenu(Import.factionDropdown, "faction", "anyFaction", ns.Story.FACTIONS)

-- Paste box (left half) with its scroll bar.
Import.box = CreateFrame("Frame", nil, frame, "ScrollingEditBoxTemplate")
local editBox = Import.box:GetEditBox()
if editBox then editBox:SetMaxBytes(Import.BOX_BYTES) end
Import.scrollBar = CreateFrame("EventFrame", nil, frame, "MinimalScrollBar")
ns.Style.TextBox(Import.box)
ns.Style.ScrollThumb(Import.scrollBar)
Import.scrollBar:SetPoint("TOPLEFT", Import.box, "TOPRIGHT", 4, 0)
Import.scrollBar:SetPoint("BOTTOMLEFT", Import.box, "BOTTOMRIGHT", 4, 0)
if ScrollUtil and ScrollUtil.RegisterScrollBoxWithScrollBar and Import.box:GetScrollBox() then
  ScrollUtil.RegisterScrollBoxWithScrollBar(Import.box:GetScrollBox(), Import.scrollBar)
end
Import.box:RegisterCallback("OnTextChanged", function()
  Import:UpdateInsertState()
  Import:Schedule()
  ns.WriteHelp.UpdateRaces()
end, Import)

-- Right column: summary on top, preview list below.
Import.summary = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
Import.summary:SetJustifyH("LEFT")
Import.summary:SetJustifyV("TOP")
Import.summary:SetWordWrap(true)

Import.preview = CreateFrame("Frame", nil, frame, "WowScrollBoxList")
Import.previewBar = CreateFrame("EventFrame", nil, frame, "MinimalScrollBar")
Import.previewBar:SetPoint("TOPLEFT", Import.preview, "TOPRIGHT", 4, 0)
Import.previewBar:SetPoint("BOTTOMLEFT", Import.preview, "BOTTOMRIGHT", 4, 0)
Import.view = CreateScrollBoxListLinearView(0, 0, 0, 0, 2)
ScrollUtil.InitScrollBoxListWithScrollBar(Import.preview, Import.previewBar, Import.view)
ns.Style.ScrollThumb(Import.previewBar)

-- Title and details belong to one story; while a backup is shown (self.plan) they are away.
function Import:Layout()
  local one = self.plan == nil
  local open = one and self.detailsOpen
  for _, w in ipairs({ titleLabel, self.titleBox, self.detailsButton }) do w:SetShown(one) end
  for _, w in ipairs(detailWidgets) do w:SetShown(open) end
  local top = one and TOP - 34 - (open and DETAILS_H or 0) or TOP
  self.box:ClearAllPoints()
  self.box:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD, top)
  self.box:SetPoint("BOTTOMRIGHT", frame, "BOTTOM", -24, 64)
  self.summary:ClearAllPoints()
  self.summary:SetPoint("TOPLEFT", frame, "TOP", 8, top)
  self.summary:SetPoint("RIGHT", frame, "RIGHT", -PAD, 0)
  self.preview:ClearAllPoints()
  self.preview:SetPoint("TOPLEFT", frame, "TOP", 8, top - 50)
  self.preview:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -(PAD + SCROLLBAR_W), 64)
end

-- Only shows, hides and moves: the fields keep their values and are saved either way (D-13).
function Import:SetDetailsOpen(open)
  self.detailsOpen = open and true or false
  self:Layout()
end
Import:SetDetailsOpen(false)

-- Hidden FontString that measures wrapped row text for the extent calculator.
local measure = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
measure:SetWordWrap(true)
measure:Hide()
local measureSmall = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
measureSmall:SetWordWrap(true)
measureSmall:Hide()

-- The problems of one preview row, one below the other.
local function messages(el)
  local lines = {}
  for _, m in ipairs(el.msgs) do lines[#lines + 1] = m.msg end
  return table.concat(lines, "\n")
end

local function textWidth()
  return math.max(60, (Import.preview:GetWidth() or 300) - LINE_W - BADGE_W - 12)
end

local setColor = ns.Util.SetColor

-- Status line: Save feedback (failures).
Import.status = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
Import.status:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", PAD, PAD)
Import.status:SetPoint("RIGHT", frame, "RIGHT", -(PAD * 2 + BUTTON_W * 2), 0)
Import.status:SetJustifyH("LEFT")

Import.cancelButton = CreateFrame("Button", nil, frame)
ns.Style.Button(Import.cancelButton, "normal")
Import.cancelButton:SetSize(BUTTON_W, BUTTON_H)
Import.cancelButton:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -PAD, PAD + 8)
Import.cancelButton:SetText(Copy.cancelLabel)
Import.cancelButton:SetScript("OnClick", function() Import:Cancel() end)

Import.saveButton = CreateFrame("Button", nil, frame)
ns.Style.Button(Import.saveButton, "primary")
Import.saveButton:SetSize(BUTTON_W, BUTTON_H)
Import.saveButton:SetPoint("RIGHT", Import.cancelButton, "LEFT", -8, 0)
Import.saveButton:SetText(Copy.saveLabel)
Import.saveButton:SetEnabled(false)
Import.saveButton:SetScript("OnClick", function() Import:Save() end)

-- Insert example sits left of Save; the status line stops before it.
Import.insertButton = CreateFrame("Button", nil, frame)
ns.Style.Button(Import.insertButton, "secondary")
Import.insertButton:SetHeight(BUTTON_H)
Import.insertButton:SetWidth(BUTTON_W)
Import.insertButton:SetText(Copy.insertExampleLabel)
Import.insertButton:SetPoint("RIGHT", Import.saveButton, "LEFT", -8, 0)
Import.status:ClearAllPoints()
Import.status:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", PAD, PAD)
Import.status:SetPoint("RIGHT", Import.insertButton, "LEFT", -8, 0)
Import.insertButton:SetScript("OnClick", function()
  if trim(Import.box:GetText() or "") ~= "" then return end
  Import.box:SetText(Copy.importExample)
  local eb = Import.box:GetEditBox()
  if eb and eb.SetCursorPosition then eb:SetCursorPosition(0) end
  Import:Refresh()
  Import:UpdateInsertState()
end)

-- Only while an own story is changed: the way to a new one.
Import.newButton = CreateFrame("Button", nil, frame)
ns.Style.Button(Import.newButton, "secondary")
Import.newButton:SetHeight(20)
Import.newButton:SetText(Copy.newLabel)
ns.Style.FitButton(Import.newButton)
Import.newButton:SetScript("OnClick", function() Import:Open() end)
ns.Style.Tooltip(Import.newButton, Copy.newLabel, Copy.tipNewBody)
Import.newButton:Hide()

Import.editingId = nil
Import.last = nil
Import.summaryBase = ""

-- "%d error(s), %d warning(s)" with each "(s)" resolved against its own count.
local function countsLine(errors, warnings)
  local counts, i = { errors, warnings }, 0
  local line = Copy.importSummary:format(errors, warnings)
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
    if e.line == 0 then out[#out + 1] = { kind = "error", badge = Copy.badgeError, text = S.Sanitize(e.msg), msgs = {} } end
  end
  for _, w in ipairs(result.warnings) do
    if w.line == 0 then out[#out + 1] = { kind = "warning", badge = Copy.badgeWarning, text = S.Sanitize(w.msg), msgs = {} } end
  end
  local byLine = {}
  -- Of a line and its [Race] lines, the one that this teller tells is marked and the others are dim.
  local voice = ns.Voice.Context()
  local base, told
  local rank = 0
  local function settle()
    if told and told ~= base then
      told.flag, told.flagLevel, base.dim = Copy.importYou, "you", true
    end
    base, told, rank = nil, nil, 0
  end
  for _, it in ipairs(result.items) do
    if it.line ~= 0 then
      local badge = it.kind == "variant" and Copy.badgeVariant or tostring(it.kind or "body"):upper()
      local el = { line = it.line, kind = it.kind, badge = badge, msgs = {}, parts = it.parts }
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
      if S.IsSpoken(it.kind) then
        local level, label = S.ByteFlag({
          kind = it.kind, split = (it.parts or 1) > 1, part = 1, parts = it.parts or 1,
        }, el.text)
        el.flagLevel, el.flag = level, label
        settle()
        base, told = el, el
      elseif it.kind == "variant" and base then
        el.text = "|cffffd100" .. it.who .. ":|r" .. el.text:sub(#it.who + 2)
        el.dim = true
        for _, key in ipairs(it.keys) do
          local r = key == voice.race and 2 or key == voice.faction and 1 or 0
          if r > rank then
            told.dim = true
            told, rank, el.dim = el, r, false
          end
        end
      end
      out[#out + 1] = el
      byLine[it.line] = el
    end
  end
  settle()
  local function attach(list, sev)
    for _, m in ipairs(list) do
      if m.line ~= 0 then
        local el = byLine[m.line]
        if el and el.kind ~= "error" then
          el.msgs[#el.msgs + 1] = { sev = sev, msg = S.Sanitize(m.msg) }
        elseif not el then
          out[#out + 1] = { line = m.line, kind = sev, badge = sev == "error" and Copy.badgeError or Copy.badgeWarning,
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
    row.Msg:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -4, 2)
    row.Msg:SetWordWrap(true)
    row.Msg:SetJustifyH("LEFT")
    ns.Style.HoverWash(row)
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
  elseif el.kind == "note" then
    c = ns.Style.NOTE_COLOR
  elseif el.dim then
    c = ns.Style.DIM_COLOR
  elseif el.kind == "section" or el.kind == "choice" then
    c = GRAY
  end
  setColor(row.Text, c)
  setColor(row.Badge, (el.kind == "error") and RED or ns.Style.BADGE_COLORS[el.kind] or NORMAL_FONT_COLOR)
  if el.flag then
    row.Flag:SetText(el.flag)
    setColor(row.Flag, el.flagLevel == "you" and NORMAL_FONT_COLOR or el.flagLevel == "warn" and ORANGE or RED)
  else
    row.Flag:SetText("")
  end
  local worst
  for _, m in ipairs(el.msgs) do
    if m.sev == "error" then worst = "error" elseif not worst then worst = "warning" end
  end
  row.Msg:SetText(messages(el))
  setColor(row.Msg, el.msgColor or worst == "error" and RED or ORANGE)
end)

Import.view:SetElementExtentCalculator(function(_, el)
  measure:SetWidth(textWidth())
  measure:SetText(el.text or "")
  local h = math.max(ROW_MIN, (measure:GetStringHeight() or 0) + ROW_VPAD)
  if #el.msgs > 0 then
    measureSmall:SetWidth(textWidth())
    measureSmall:SetText(messages(el))
    h = h + math.max(#el.msgs * MSG_H, measureSmall:GetStringHeight() or 0)
  end
  if el.flag and #el.msgs == 0 then h = h + MSG_H end
  return h
end)

-- Why Save is disabled right now (nil when it can run). Shared by the summary and the tooltip.
local function saveReason()
  if Import.plan then return Import.planCount == 0 and Import.summaryBase or nil end
  local res = Import.last
  if not res or trim(Import.box:GetText() or "") == "" then return Copy.importEmpty end
  local title = trim(Import.titleBox:GetText() or "")
  if #res.errors > 0 then
    return Copy.importFixErrors
  elseif title == "" then
    return Copy.importNeedTitle
  elseif #title > ns.Story.TITLE_MAX then
    return Copy.importTitleTooLongFmt:format(#title - ns.Story.TITLE_MAX)
  end
  return nil
end

function Import:UpdateInsertState()
  self.insertButton:SetEnabled(trim(self.box:GetText() or "") == "")
end

function Import:UpdateSaveState()
  if self.plan then return end
  local res = self.last
  if not res or trim(self.box:GetText() or "") == "" then
    self.saveButton:SetEnabled(false)
    return
  end
  local reason = saveReason()
  self.summary:SetText(self.summaryBase .. (reason and ("\n" .. reason) or ""))
  self.saveButton:SetEnabled(reason == nil)
end

ns.Style.Tooltip(Import.insertButton, function() return Copy.tipInsertTitle end, function()
  return Import.insertButton:IsEnabled() and Copy.tipInsertBody or Copy.tipInsertDisabled
end)
ns.Style.Tooltip(Import.saveButton, function() return Copy.tipSaveTitle end, function()
  return saveReason() or (Import.plan and Copy.tipSaveMany or Copy.tipSaveBody)
end)
ns.Style.Tooltip(Import.cancelButton, function() return Copy.tipCancelTitle end,
  function() return Copy.tipCancelBody end)

-- One "Zone: Westfall" line for each filled field.
local function filledDetails()
  local out = {}
  local function add(label, value)
    value = trim(value or "")
    if value:find("[^%s,]") then out[#out + 1] = label .. ": " .. ns.Story.Sanitize(value) end
  end
  add(Copy.filterZone, Import.zoneBox:GetText())
  add(Copy.filterTone, Import.meta.tone)
  add(Copy.filterFaction, Import.meta.faction)
  add(Copy.detailSuits, Import.suitsBox:GetText())
  add(Copy.detailTags, Import.tagsBox:GetText())
  add(Copy.detailAbout, Import.aboutBox:GetText())
  return out
end

function Import:UpdateDetails()
  local n = #filledDetails()
  self.detailsButton:SetText(n > 0 and Copy.detailsCountFmt:format(n) or Copy.detailsLabel)
  ns.Style.FitButton(self.detailsButton, 80)
end

ns.Style.Tooltip(Import.detailsButton, function() return Copy.detailsLabel end, function()
  local lines = filledDetails()
  return #lines > 0 and table.concat(lines, "\n") or Copy.tipDetailsEmpty
end)

local PLAN_TEXT = { new = "planNew", renamed = "planRenamedFmt", here = "planHere", broken = "planBroken", full = "planFull" }

-- One preview row for each story in a backup, with what Save will do with it.
function Import:PlanRows(plan)
  local rows = {}
  for i, item in ipairs(plan) do
    rows[i] = {
      line = i, kind = "story", badge = Copy.badgeStory, text = item.title,
      msgs = { { msg = Copy[PLAN_TEXT[item.result]]:format(item.saveAs) } },
      msgColor = item.result == "broken" and ORANGE or item.saveAs and HIGHLIGHT_FONT_COLOR or GRAY,
    }
  end
  return rows
end

-- plan: the stories of a backup, or nil for one story.
function Import:SetPlan(plan, cut)
  local was = self.plan ~= nil
  self.plan = plan
  if plan then
    local n = 0
    for _, item in ipairs(plan) do if item.saveAs then n = n + 1 end end
    self.planCount = n
    self.summaryBase = (n > 0 and Copy.importManyFmt or Copy.importManyNone):format(#plan, n)
      .. (cut and "\n" .. Copy.importManyCut or "")
    self.summary:SetText(self.summaryBase)
    self.preview:SetDataProvider(CreateDataProvider(self:PlanRows(plan)))
    self.saveButton:SetText(n == 1 and Copy.saveOneStory or Copy.saveManyFmt:format(n))
    self.saveButton:SetEnabled(n > 0)
    ns.Style.FitButton(self.saveButton, BUTTON_W)
  end
  if was == (plan ~= nil) then return end
  if not plan then
    self.saveButton:SetText(Copy.saveLabel)
    self.saveButton:SetWidth(BUTTON_W)
  end
  frame.TitleText:SetText(plan and Copy.importMany or self.title or Copy.importNew)
  self.insertButton:SetShown(not plan)
  self:Layout()
  ns.WriteHelp.Update()
end

-- Puts a piece of the story language into the text, at the cursor where it can stand there, and
-- marks the example words so that typing replaces them. Called by the help panel.
function Import:Write(what, token)
  if self.plan then return end
  local eb = self.box:GetEditBox()
  local text, first, last = ns.Write.Apply(self.box:GetText() or "", eb:GetCursorPosition(), what, token)
  if not text then
    self.status:SetText(Copy.writeRefused[first])
    return
  end
  self.box:SetText(text)
  self.box:SetFocus()
  eb:SetCursorPosition(last)
  if last > first then eb:HighlightText(first, last) end
  self:Refresh()
  self:UpdateInsertState()
  ns.WriteHelp.UpdateRaces()
end

-- One copied story: its title and details go to their fields and leave the text. A field that the
-- text does not name becomes empty, so nothing from the story before is left.
function Import:TakeStory(story)
  local eb = self.box:GetEditBox()
  local after = #(self.box:GetText() or "") - (eb:GetCursorPosition() or 0)
  local f = story.fields
  f.title, f.source, f.literal = story.title, story.source, ns.Share.FirstLine(story.source)
  self.applyFields(f)
  eb:SetCursorPosition(math.max(0, #story.source - after)) -- the box puts it at the top
end

function Import:Refresh()
  local source = self.box:GetText() or ""
  -- A saved story may itself start with [Story]: that line is text, not the start of a copy.
  local stories = ns.Share.FirstLine(source) ~= self.literal and ns.Share.Read(source) or nil
  if stories and #stories > 1 then
    self.last = nil
    self.status:SetText("")
    self.planSource = source
    local cut = #source >= Import.BOX_BYTES - 4
    self:SetPlan(ns.Share.Plan(stories, cut), cut)
    return
  end
  self:SetPlan(nil)
  if stories and stories[1].ready then
    self:TakeStory(stories[1])
    source = self.box:GetText() or ""
  end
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
  self.summaryBase = Copy.importCountsFmt:format(
    st.say + st.yell + st.emote + st.anim + st.note, st.say,
    st.yell > 0 and Copy.importYellFmt:format(st.yell) or "", st.emote, st.anim, st.note)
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

-- The text is "%s" and the caller passes the finished sentence, so titles can never inject
-- format codes.
StaticPopupDialogs["LMTYAS_TITLE_CLASH"] = {
  text = "%s",
  button1 = Copy.replaceLabel,
  button2 = Copy.cancelLabel,
  button3 = Copy.saveAsNewLabel,
  OnAccept = function(_, data) Import:Commit("replace", data) end,
  OnAlt = function(_, data) Import:Commit("new", data) end,
  timeout = 0, whileDead = true, hideOnEscape = true,
}

-- Also returns the suits that are no race or faction, or nil when all are known.
function Import:CollectMeta()
  return ns.Share.Meta({
    zone = self.zoneBox:GetText(), tone = self.meta.tone, faction = self.meta.faction,
    suits = self.suitsBox:GetText(), tags = self.tagsBox:GetText(), summary = self.aboutBox:GetText(),
  })
end

-- Drafts. The window has one set of fields, so the unsaved new story and unsaved edits of own
-- stories are set aside while another story is shown. They are saved at logout and /reload.
Import.newDraft = nil
Import.editDrafts = {} -- own story id -> fields
local FIELDS = { "title", "source", "zone", "tags", "suits", "summary", "tone", "faction" }

-- The raw box texts, so half-typed values survive too. literal is no field: it goes with source.
local function captureFields()
  return {
    literal = Import.literal,
    title = Import.titleBox:GetText() or "",
    source = Import.box:GetText() or "",
    zone = Import.zoneBox:GetText() or "",
    tags = Import.tagsBox:GetText() or "",
    suits = Import.suitsBox:GetText() or "",
    summary = Import.aboutBox:GetText() or "",
    tone = Import.meta.tone,
    faction = Import.meta.faction,
  }
end

local function recordFields(record)
  local fields = ns.Share.Fields(record.meta)
  fields.title, fields.source, fields.literal = record.title, record.source, ns.Share.FirstLine(record.source)
  return fields
end

local function sameFields(a, b)
  if not a or not b then return false end
  for _, k in ipairs(FIELDS) do
    if a[k] ~= b[k] then return false end
  end
  return true
end

-- nil empties every field.
local function applyFields(f)
  f = f or {}
  Import.literal = f.literal
  Import.titleBox:SetText(f.title or "")
  Import.box:SetText(f.source or "")
  Import.zoneBox:SetText(f.zone or "")
  Import.tagsBox:SetText(f.tags or "")
  Import.suitsBox:SetText(f.suits or "")
  Import.aboutBox:SetText(f.summary or "")
  Import.meta.tone = f.tone
  Import.meta.faction = f.faction
  if Import.toneDropdown.GenerateMenu then Import.toneDropdown:GenerateMenu() end
  if Import.factionDropdown.GenerateMenu then Import.factionDropdown:GenerateMenu() end
  Import:UpdateDetails()
end
Import.applyFields = applyFields

-- Sets aside what the page holds before another story takes its place. Also when it is hidden: only
-- Cancel throws an edit away.
local function setAside()
  local id = Import.editingId
  if id == nil then
    Import.newDraft = captureFields()
  else
    local record, now = ns.Own.Get(id), captureFields()
    if record and not sameFields(now, recordFields(record)) then Import.editDrafts[id] = now end
  end
end

-- SavedVariables are user-editable: a draft keeps only what its fields can hold.
local function cleanDraft(raw)
  if type(raw) ~= "table" then return nil end
  local fields = {}
  for _, k in ipairs(FIELDS) do
    local v = raw[k]
    if type(v) == "string" and #v <= Import.BOX_BYTES and trim(v) ~= "" then fields[k] = v end
  end
  if not ns.Story.TONE_SET[fields.tone or ""] then fields.tone = nil end
  if not ns.Story.FACTION_SET[fields.faction or ""] then fields.faction = nil end
  if next(fields) == nil then return nil end
  fields.literal = type(raw.literal) == "string" and raw.literal or nil
  for _, k in ipairs({ "title", "source", "zone", "tags", "suits", "summary" }) do fields[k] = fields[k] or "" end
  return fields
end

ns.RegisterEvent("PLAYER_LOGOUT", function()
  if not ns.DB.db then return end
  setAside()
  ns.DB.db.drafts = { new = cleanDraft(Import.newDraft), edits = Import.editDrafts }
end)

ns.Events:On("DB_READY", function()
  local saved = type(ns.DB.db.drafts) == "table" and ns.DB.db.drafts or {}
  Import.newDraft, Import.editDrafts = cleanDraft(saved.new), {}
  for id, raw in pairs(type(saved.edits) == "table" and saved.edits or {}) do
    if ns.Own.Get(id) then Import.editDrafts[id] = cleanDraft(raw) end
  end
  Import.editingId, Import.title = nil, nil
  applyFields(Import.newDraft)
end)

-- Back to the Library. A changed own story is as it was; a new story stays for the next visit.
function Import:Cancel()
  local id = self.editingId
  if id then
    self.editDrafts[id], self.editingId, self.title = nil, nil, nil
    applyFields(self.newDraft)
  end
  ns.LibraryUI:Open(id)
end

function Import:Commit(mode, data)
  if type(data) ~= "table" then return end
  local ok, result
  if mode == "replace" then
    ok, result = ns.Own.Save(data.title, data.source, data.otherId, data.meta)
  elseif mode == "new" then
    ok, result = ns.Own.Save(ns.Own.UniqueTitle(data.title), data.source, nil, data.meta)
  else
    ok, result = ns.Own.Save(data.title, data.source, data.editingId, data.meta)
  end
  if not ok then
    self.status:SetText(ns.Story.Sanitize(tostring(result[1] or Copy.importSaveFailed)))
    return
  end
  local record = ns.Own.Get(result)
  -- The title question can be answered after the window moved on to another story or the text was
  -- changed: only a window that still holds exactly what was saved is closed and emptied.
  if data.editingId == nil then
    if sameFields(self.newDraft, data.fields) then self.newDraft = nil end
  elseif sameFields(self.editDrafts[data.editingId], data.fields) then
    self.editDrafts[data.editingId] = nil
  end
  self.editDrafts[result] = nil -- its text was just replaced, so an older unsaved edit is obsolete
  if self.editingId == data.editingId and sameFields(captureFields(), data.fields) then
    self.editingId, self.title = nil, nil
    applyFields(data.editingId ~= nil and self.newDraft or nil)
    ns.LibraryUI:Open(result)
  end
  ns.Print(Copy.importSaved:format(ns.Story.Sanitize(record and record.title or data.title)))
  -- In chat, because the window has just closed (04.4 D-14).
  if data.unknownSuits then ns.Print(Copy.importSuitsUnknown:format(data.unknownSuits)) end
  self:UpdateInsertState()
end

-- Saves every story of the backup that can be saved. The plan was made again just now, because the
-- Library may have changed since it was shown. No id is passed, so nothing is ever replaced.
function Import:SaveAll()
  local first, saved, total = nil, 0, #self.plan
  for _, item in ipairs(self.plan) do
    if item.saveAs then
      local ok, id = ns.Own.Save(item.saveAs, item.source, nil, item.meta)
      if ok then
        first = first or id
        saved = saved + 1
      end
    end
  end
  if saved == 0 then return self:Refresh() end
  if self.editingId == nil then self.newDraft = nil end
  self.editingId, self.title = nil, nil
  applyFields(self.newDraft)
  self:SetPlan(nil)
  ns.Print(saved == 1 and Copy.importManySavedOne:format(total - 1) or Copy.importManySaved:format(saved, total - saved))
  ns.LibraryUI:Open(first)
end

function Import:Save()
  local shown = self.plan and self.planSource
  self:Refresh()
  if self.plan then
    -- A text that was pasted a moment ago is shown first.
    if shown == self.planSource then self:SaveAll() end
    return
  end
  local res = self.last
  local title = trim(self.titleBox:GetText() or "")
  local source = self.box:GetText() or ""
  if not res or #res.errors > 0 or title == "" then return end
  local meta, unknownSuits = self:CollectMeta()
  local data = { title = title, source = source, meta = meta, unknownSuits = unknownSuits,
    editingId = self.editingId, fields = captureFields() }
  local other = ns.Own.FindByTitle(title)
  if other and other ~= self.editingId then
    data.otherId = other
    ns.Util.Ask("LMTYAS_TITLE_CLASH", Copy.titleClash:format(ns.Story.Sanitize(title)), nil, data)
    return
  end
  self:Commit("direct", data)
end

-- Shows the page as it was left.
function Import:Resume()
  frame:Show()
  frame:Raise() -- it may be open already
  ns.Style.FitButton(self.insertButton, BUTTON_W)
  self:UpdateDetails()
  self:Refresh()
  frame.TitleText:SetText(self.plan and Copy.importMany or self.title or Copy.importNew)
  local editing = self.editingId ~= nil
  self.newButton:SetShown(editing)
  frame.TitleText:SetShown(editing) -- for a new one the tab says it all
  frame.TitleText:SetPoint("RIGHT", editing and self.newButton or ns.WriteHelp.button, "LEFT", -6, 0)
  self:UpdateInsertState()
  self.box:SetFocus()
end

-- With an own story id the page is filled with that story; otherwise it holds the unsaved new story,
-- with all its details. opts.copy: the story was just duplicated.
function Import:Open(storyId, opts)
  local record = ns.Own.Get(storyId)
  local id = record and storyId or nil
  if self.editingId ~= id then
    setAside()
    self.editingId = id
    applyFields(record and (self.editDrafts[id] or recordFields(record)) or self.newDraft)
    self:SetDetailsOpen(false)
  elseif not frame:IsShown() then
    self:SetDetailsOpen(false)
  end
  self.title = not record and Copy.importNew or opts and opts.copy and Copy.importCopy or Copy.importEdit
  self:Resume()
end

ns.SlashHandlers.new = function() Import:Open() end
ns.SlashHandlers.import = ns.SlashHandlers.new

-- A story that is deleted is not being changed any longer.
ns.Events:On("LIBRARY_CHANGED", function(id)
  if id == nil or ns.Own.Get(id) then return end
  Import.editDrafts[id] = nil
  if id ~= Import.editingId then return end
  Import.editingId, Import.title = nil, nil
  applyFields(Import.newDraft)
  if frame:IsShown() then Import:Resume() end
end)

-- Another race in the settings tells other lines.
ns.Events:On("VOICE_CHANGED", function()
  if frame:IsShown() then Import:Refresh() end
end)
