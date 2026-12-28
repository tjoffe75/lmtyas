local _, ns = ...

-- Import window: paste marked-up text on the left, see a live line-by-line preview on the
-- right, set a title, Save and tell it. Pure data: nothing here ever sends chat.
-- The debounce timer below only re-parses; it never touches the send path.
local Import = {}
ns.Import = Import

local PAD = 12
local TOP = -38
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

local frame = CreateFrame("Frame", "LMTYASImportFrame", UIParent)
Import.frame = frame
ns.Style.Window(frame, "New story")
frame:SetFrameStrata("DIALOG")
ns.Window.Setup(frame, function()
  local ui = ns.DB.ui
  if type(ui.import) ~= "table" then ui.import = {} end
  return ui.import
end, { defaultW = 760, defaultH = 540, minW = 560, minH = 400 })
frame:Hide()
-- Deliberately not in UISpecialFrames: Escape must not discard a pasted draft.

local titleLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
titleLabel:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD, TOP - 4)
titleLabel:SetText("Title")

Import.titleBox = CreateFrame("EditBox", nil, frame, "InputBoxTemplate")
Import.titleBox:SetSize(300, 20)
Import.titleBox:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD + 50, TOP)
Import.titleBox:SetAutoFocus(false)
ns.Style.Input(Import.titleBox)
Import.titleBox:SetMaxBytes(ns.Story.TITLE_MAX + 1)
Import.titleBox:SetScript("OnTextChanged", function() Import:UpdateSaveState() end)
Import.titleBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

-- Metadata rows (D-11, D-13): zone, tone, faction, suits and tags saved with the story.
local ROW_A, ROW_B = TOP - 28, TOP - 56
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
  b:SetMaxBytes(200)
  b:SetScript("OnTextChanged", function() Import:UpdateDetails() end)
  b:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
  return b
end
Import.zoneLabel = metaLabel("Zone", PAD, ROW_A)
Import.zoneBox = metaBox(PAD + 50, ROW_A, 160)
Import.toneDropdown = CreateFrame("DropdownButton", nil, frame, "WowStyle1DropdownTemplate")
Import.toneDropdown:SetWidth(110)
ns.Style.Dropdown(Import.toneDropdown)
Import.toneDropdown:SetDefaultText("No tone")
Import.toneDropdown:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD + 224, ROW_A + 2)
Import.factionDropdown = CreateFrame("DropdownButton", nil, frame, "WowStyle1DropdownTemplate")
Import.factionDropdown:SetWidth(120)
ns.Style.Dropdown(Import.factionDropdown)
Import.factionDropdown:SetDefaultText("Any faction")
Import.factionDropdown:SetPoint("LEFT", Import.toneDropdown, "RIGHT", 4, 0)
Import.suitsLabel = metaLabel("Suits", PAD, ROW_B)
Import.suitsBox = metaBox(PAD + 50, ROW_B, 160)
Import.tagsLabel = metaLabel("Tags", PAD + 224, ROW_B)
Import.tagsBox = metaBox(PAD + 270, ROW_B, 180)

Import.meta = { tone = nil, faction = nil }

-- Folds the two rows above, so that title and text come first (04.4 D-11).
local DETAILS_H = 56
local detailWidgets = {
  Import.zoneLabel, Import.zoneBox, Import.toneDropdown, Import.factionDropdown,
  Import.suitsLabel, Import.suitsBox, Import.tagsLabel, Import.tagsBox,
}
Import.detailsButton = CreateFrame("Button", nil, frame)
ns.Style.Button(Import.detailsButton, "secondary")
Import.detailsButton:SetSize(80, 20)
Import.detailsButton:SetPoint("LEFT", Import.titleBox, "RIGHT", 8, 0)
Import.detailsButton:SetScript("OnClick", function() Import:SetDetailsOpen(not Import.detailsOpen) end)

local function radioMenu(dropdown, field, anyLabelKey, values)
  -- SetupMenu generates at once when the dropdown is shown, but ns.Copy (Entry.lua) loads
  -- after this file. Skip that load-time pass; OnShow and opening the menu regenerate it.
  dropdown:SetupMenu(function(_, root)
    if not copy() then return end
    local function add(label, value)
      root:CreateRadio(label, function() return Import.meta[field] == value end, function()
        Import.meta[field] = value
        Import:UpdateDetails()
      end)
    end
    add(copy()[anyLabelKey], nil)
    for _, v in ipairs(values) do add(v, v) end
  end)
end
radioMenu(Import.toneDropdown, "tone", "noTone", ns.Story.TONES)
radioMenu(Import.factionDropdown, "faction", "anyFaction", ns.Story.FACTIONS)

-- Paste box (left half) with its scroll bar.
Import.box = CreateFrame("Frame", nil, frame, "ScrollingEditBoxTemplate")
local editBox = Import.box:GetEditBox()
if editBox then editBox:SetMaxBytes(ns.Story.MAX_SOURCE_BYTES + 4096) end
Import.scrollBar = CreateFrame("EventFrame", nil, frame, "MinimalScrollBar")
ns.Style.InputFill(Import.box)
ns.Style.ScrollThumb(Import.scrollBar)
Import.scrollBar:SetPoint("TOPLEFT", Import.box, "TOPRIGHT", 4, 0)
Import.scrollBar:SetPoint("BOTTOMLEFT", Import.box, "BOTTOMRIGHT", 4, 0)
if ScrollUtil and ScrollUtil.RegisterScrollBoxWithScrollBar and Import.box:GetScrollBox() then
  ScrollUtil.RegisterScrollBoxWithScrollBar(Import.box:GetScrollBox(), Import.scrollBar)
end
Import.box:RegisterCallback("OnTextChanged", function()
  Import:UpdateInsertState()
  Import:Schedule()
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

-- Only shows, hides and moves: the fields keep their values and are saved either way (D-13).
function Import:SetDetailsOpen(open)
  self.detailsOpen = open
  for _, w in ipairs(detailWidgets) do w:SetShown(open) end
  local top = TOP - 34 - (open and DETAILS_H or 0)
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
Import:SetDetailsOpen(false)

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

Import.cancelButton = CreateFrame("Button", nil, frame)
ns.Style.Button(Import.cancelButton, "normal")
Import.cancelButton:SetSize(BUTTON_W, BUTTON_H)
Import.cancelButton:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -PAD, PAD + 8)
Import.cancelButton:SetText("Cancel")
Import.cancelButton:SetScript("OnClick", function() frame:Hide() end)

Import.saveButton = CreateFrame("Button", nil, frame)
ns.Style.Button(Import.saveButton, "primary")
Import.saveButton:SetSize(BUTTON_W, BUTTON_H)
Import.saveButton:SetPoint("RIGHT", Import.cancelButton, "LEFT", -8, 0)
Import.saveButton:SetText("Save")
Import.saveButton:SetEnabled(false)
Import.saveButton:SetScript("OnClick", function() Import:Save() end)

-- Insert example sits left of Save; the status line stops before it.
Import.insertButton = CreateFrame("Button", nil, frame)
ns.Style.Button(Import.insertButton, "secondary")
Import.insertButton:SetHeight(BUTTON_H)
Import.insertButton:SetWidth(BUTTON_W)
Import.insertButton:SetPoint("RIGHT", Import.saveButton, "LEFT", -8, 0)
Import.status:ClearAllPoints()
Import.status:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", PAD, PAD)
Import.status:SetPoint("RIGHT", Import.insertButton, "LEFT", -8, 0)
Import.insertButton:SetScript("OnClick", function()
  if trim(Import.box:GetText() or "") ~= "" then return end
  Import.box:SetText(copy().importExample)
  local eb = Import.box:GetEditBox()
  if eb and eb.SetCursorPosition then eb:SetCursorPosition(0) end
  Import:Refresh()
  Import:UpdateInsertState()
end)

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
  elseif el.kind == "section" or el.kind == "choice" then
    c = GRAY
  end
  setColor(row.Text, c)
  setColor(row.Badge, (el.kind == "error") and RED or ns.Style.BADGE_COLORS[el.kind] or NORMAL_FONT_COLOR)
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

-- Why Save is disabled right now (nil when it can run). Shared by the summary and the tooltip.
local function saveReason()
  local Copy = copy()
  local res = Import.last
  if not res or trim(Import.box:GetText() or "") == "" then return Copy.importEmpty end
  local title = trim(Import.titleBox:GetText() or "")
  if #res.errors > 0 then
    return Copy.importFixErrors
  elseif title == "" then
    return Copy.importNeedTitle
  elseif #title > ns.Story.TITLE_MAX then
    return Copy.importTitleTooLongFmt:format(ns.Story.TITLE_MAX)
  end
  return nil
end

function Import:UpdateInsertState()
  self.insertButton:SetEnabled(trim(self.box:GetText() or "") == "")
end

function Import:UpdateSaveState()
  local res = self.last
  if not res or trim(self.box:GetText() or "") == "" then
    self.saveButton:SetEnabled(false)
    return
  end
  local reason = saveReason()
  self.summary:SetText(self.summaryBase .. (reason and ("\n" .. reason) or ""))
  self.saveButton:SetEnabled(reason == nil)
end

ns.Style.Tooltip(Import.insertButton, function() return copy().tipInsertTitle end, function()
  return Import.insertButton:IsEnabled() and copy().tipInsertBody or copy().tipInsertDisabled
end)
ns.Style.Tooltip(Import.saveButton, function() return copy().tipSaveTitle end, function()
  return saveReason() or copy().tipSaveBody
end)
ns.Style.Tooltip(Import.cancelButton, function() return copy().tipCancelTitle end,
  function() return copy().tipCancelBody end)

-- One "Zone: Westfall" line for each filled field.
local function filledDetails()
  local Copy, out = copy(), {}
  local function add(label, value)
    value = trim(value or "")
    if value:find("[^%s,]") then out[#out + 1] = label .. ": " .. ns.Story.Sanitize(value) end
  end
  add(Copy.filterZone, Import.zoneBox:GetText())
  add(Copy.filterTone, Import.meta.tone)
  add(Copy.filterFaction, Import.meta.faction)
  add(Copy.detailSuits, Import.suitsBox:GetText())
  add(Copy.detailTags, Import.tagsBox:GetText())
  return out
end

function Import:UpdateDetails()
  local Copy = copy()
  if not Copy then return end
  local n = #filledDetails()
  self.detailsButton:SetText(n > 0 and Copy.detailsCountFmt:format(n) or Copy.detailsLabel)
  ns.Style.FitButton(self.detailsButton, 80)
end

ns.Style.Tooltip(Import.detailsButton, function() return copy().detailsLabel end, function()
  local lines = filledDetails()
  return #lines > 0 and table.concat(lines, "\n") or copy().tipDetailsEmpty
end)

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

local function splitList(text)
  local out = {}
  for word in (text or ""):gmatch("[^,]+") do
    word = trim(word)
    if word ~= "" then out[#out + 1] = word end
  end
  return out
end

-- Also returns the suits that are no race or faction, or nil when all are known.
function Import:CollectMeta()
  local suits, unknown = ns.Voice.ParseSuits(self.suitsBox:GetText() or "")
  return {
    zones = splitList(self.zoneBox:GetText()),
    tone = self.meta.tone,
    faction = self.meta.faction,
    suits = suits,
    tags = splitList(self.tagsBox:GetText()),
  }, #unknown > 0 and ns.Story.Sanitize(table.concat(unknown, ", ")) or nil
end

-- Drafts (04.3 D-03, D-04), kept for the session only. The window has one set of fields, so the
-- unsaved new story and unsaved edits of own stories are set aside while another story is shown.
Import.newDraft = nil
Import.editDrafts = {} -- own story id -> fields
local FIELDS = { "title", "source", "zone", "tags", "suits", "tone", "faction" }

-- The raw box texts, so half-typed values survive too.
local function captureFields()
  return {
    title = Import.titleBox:GetText() or "",
    source = Import.box:GetText() or "",
    zone = Import.zoneBox:GetText() or "",
    tags = Import.tagsBox:GetText() or "",
    suits = Import.suitsBox:GetText() or "",
    tone = Import.meta.tone,
    faction = Import.meta.faction,
  }
end

local function recordFields(record)
  local meta = type(record.meta) == "table" and record.meta or {}
  return {
    title = record.title,
    source = record.source,
    zone = table.concat(meta.zones or {}, ", "),
    tags = table.concat(meta.tags or {}, ", "),
    suits = ns.Voice.FormatSuits(meta.suits),
    tone = meta.tone,
    faction = meta.faction,
  }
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
  Import.titleBox:SetText(f.title or "")
  Import.box:SetText(f.source or "")
  Import.zoneBox:SetText(f.zone or "")
  Import.tagsBox:SetText(f.tags or "")
  Import.suitsBox:SetText(f.suits or "")
  Import.meta.tone = f.tone
  Import.meta.faction = f.faction
  if Import.toneDropdown.GenerateMenu then Import.toneDropdown:GenerateMenu() end
  if Import.factionDropdown.GenerateMenu then Import.factionDropdown:GenerateMenu() end
  Import:UpdateDetails()
end

-- Sets aside what the window holds before another story takes its place. A hidden window holds
-- a cancelled edit, which is not kept.
local function setAside()
  local id = Import.editingId
  if id == nil then
    Import.newDraft = captureFields()
  elseif frame:IsShown() then
    local record, now = ns.Own.Get(id), captureFields()
    if record and not sameFields(now, recordFields(record)) then Import.editDrafts[id] = now end
  end
end

-- Cancel or the close button discards an edit. When only a parent is hidden (Alt-Z, loading
-- screen) the frame itself still counts as shown, and nothing is discarded.
frame:HookScript("OnHide", function()
  if Import.editingId and not frame:IsShown() then Import.editDrafts[Import.editingId] = nil end
end)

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
    self.status:SetText(ns.Story.Sanitize(tostring(result[1] or "The story could not be saved.")))
    return
  end
  local record = ns.Own.Get(result)
  local loaded = ns.Player:State().storyId
  -- The title question can be answered after the window moved on to another story or the text was
  -- changed: only a window that still holds exactly what was saved is closed and emptied.
  if data.editingId == nil then
    if sameFields(self.newDraft, data.fields) then self.newDraft = nil end
  elseif sameFields(self.editDrafts[data.editingId], data.fields) then
    self.editDrafts[data.editingId] = nil
  end
  self.editDrafts[result] = nil -- its text was just replaced, so an older unsaved edit is obsolete
  if self.editingId == data.editingId and sameFields(captureFields(), data.fields) then
    frame:Hide()
    self.editingId = nil
    applyFields(data.editingId ~= nil and self.newDraft or nil)
  end
  print("lmtyas: " .. copy().importSaved:format(ns.Story.Sanitize(record and record.title or data.title)))
  -- In chat, because the window has just closed (04.4 D-14).
  if data.unknownSuits then print("lmtyas: " .. copy().importSuitsUnknown:format(data.unknownSuits)) end
  self:UpdateInsertState()
  if loaded ~= result then
    if ns.Player:IsMidStory() then
      ns.LibraryUI:OfferSwitch(result)
    else
      ns.Player:Load(result, { resume = true })
      ns.UI:Show()
    end
  end
end

function Import:Save()
  self:Refresh()
  local res = self.last
  local title = trim(self.titleBox:GetText() or "")
  local source = self.box:GetText() or ""
  if not res or #res.errors > 0 or title == "" then return end
  local meta, unknownSuits = self:CollectMeta()
  local data = { title = title, source = source, meta = meta, unknownSuits = unknownSuits,
    editingId = self.editingId, fields = captureFields() }
  local other = ns.Own.FindByTitle(title)
  if other and other ~= self.editingId then
    ensureDialog()
    data.otherId = other
    StaticPopup_Show("LMTYAS_TITLE_CLASH", copy().titleClash:format(ns.Story.Sanitize(title)), nil, data)
    return
  end
  self:Commit("direct", data)
end

-- Opens the window. With an own story id it is pre-filled for editing; otherwise it shows the
-- unsaved new story, with all its details. opts.copy: the story was just duplicated.
function Import:Open(storyId, opts)
  local record = ns.Own.Get(storyId)
  local fold = not frame:IsShown() or self.editingId ~= (record and storyId or nil)
  if record then
    -- Already open for this story: keep what is typed.
    if not (self.editingId == storyId and frame:IsShown()) then
      setAside()
      self.editingId = storyId
      applyFields(self.editDrafts[storyId] or recordFields(record))
    end
  elseif self.editingId ~= nil then
    setAside()
    self.editingId = nil
    applyFields(self.newDraft)
  end
  local title = copy().importNew
  if record then title = opts and opts.copy and copy().importCopy or copy().importEdit end
  frame.TitleText:SetText(title)
  if fold then self:SetDetailsOpen(false) end
  self:UpdateDetails()
  frame:Show()
  self.insertButton:SetText(copy().insertExampleLabel)
  ns.Style.FitButton(self.insertButton, BUTTON_W)
  self:Refresh()
  self:UpdateInsertState()
  self.box:SetFocus()
end

ns.SlashHandlers.import = function() Import:Open() end
