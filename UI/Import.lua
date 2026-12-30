local _, ns = ...
local Copy = ns.Copy

-- Import window: paste marked-up text on the left, see a live line-by-line preview on the
-- right, set a title and Save. It is the Write page of the main window. Pure data: nothing here ever
-- sends chat. The debounce timer below only re-parses; it never touches the send path.
-- UI/ImportPreview.lua draws the preview, UI/ImportDrafts.lua keeps what is not saved, and
-- UI/ImportSave.lua saves.
local Import = {}
ns.Import = Import

local PAD = 12
local TOP = -10 -- from the head of the page
local BUTTON_W, BUTTON_H = 100, 24
-- The page has two halves under the title row, above the row of buttons.
local BODY_TOP, BODY_BOTTOM = TOP - 34, 64
local LEFT_END, RIGHT_START = -24, 8 -- from the middle of the window
local SUMMARY_H = 50 -- above the preview
local SCROLLBAR_W = 20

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
titleLabel:SetPoint("TOPLEFT", frame.Head, "BOTTOMLEFT", PAD, TOP - 4)
titleLabel:SetText(Copy.importTitleLabel)

Import.titleBox = CreateFrame("EditBox", nil, frame, "InputBoxTemplate")
Import.titleBox:SetHeight(20)
Import.titleBox:SetPoint("TOPLEFT", frame.Head, "BOTTOMLEFT", PAD + 50, TOP)
Import.titleBox:SetPoint("RIGHT", frame.Head, "BOTTOM", LEFT_END, TOP - 10) -- as wide as the text below
Import.titleBox:SetAutoFocus(false)
ns.Style.Input(Import.titleBox)
Import.titleBox:SetMaxBytes(ns.Story.TITLE_MAX + 1)
Import.titleBox:SetScript("OnTextChanged", function() Import:UpdateSaveState() end)
Import.titleBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

-- The right half is two tabs: the preview, and the details that are saved with the story. Both open
-- under their tab, and the text to the left never moves.
Import.previewButton = ns.Style.Tab(frame)
Import.detailsButton = ns.Style.Tab(frame)
for _, b in ipairs({ Import.previewButton, Import.detailsButton }) do b:SetHeight(20) end
Import.previewButton:SetPoint("TOPLEFT", frame.Head, "BOTTOM", RIGHT_START, TOP)
Import.detailsButton:SetPoint("LEFT", Import.previewButton, "RIGHT", 16, 0)
Import.previewButton:SetScript("OnClick", function() Import:SetDetailsOpen(false) end)
Import.detailsButton:SetScript("OnClick", function() Import:SetDetailsOpen(true) end)

local details = CreateFrame("Frame", nil, frame)
Import.details = details
details:SetPoint("TOPLEFT", frame.Head, "BOTTOM", RIGHT_START, BODY_TOP)
details:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -PAD, BODY_BOTTOM)
local FIELD_X, FIELD_H = 62, 30
local fieldCount = 0
-- The next field from the top: its label, and where the field itself goes.
local function place(widget, text)
  local y = -fieldCount * FIELD_H
  fieldCount = fieldCount + 1
  local label = ns.Style.Text(details, "GameFontNormal")
  label:SetPoint("TOPLEFT", details, "TOPLEFT", 0, y - 4)
  label:SetText(text)
  widget:SetPoint("TOPLEFT", details, "TOPLEFT", FIELD_X, y)
  return widget
end
local function metaBox(text)
  local b = CreateFrame("EditBox", nil, details, "InputBoxTemplate")
  b:SetHeight(20)
  place(b, text):SetPoint("RIGHT", details, "RIGHT", -2, 0)
  b:SetAutoFocus(false)
  ns.Style.Input(b)
  b:SetMaxBytes(ns.Story.META_LIMITS.summary + 1)
  b:SetScript("OnTextChanged", function() Import:UpdateDetails() end)
  b:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
  return b
end
local function metaMenu(text, default)
  local d = CreateFrame("DropdownButton", nil, details, "WowStyle1DropdownTemplate")
  d:SetWidth(130)
  ns.Style.Dropdown(d)
  d:SetDefaultText(default)
  return place(d, text)
end
Import.aboutBox = metaBox(Copy.detailAbout)
Import.zoneBox = metaBox(Copy.filterZone)
Import.toneDropdown = metaMenu(Copy.filterTone, Copy.noTone)
Import.factionDropdown = metaMenu(Copy.filterFaction, Copy.anyFaction)
Import.suitsBox = metaBox(Copy.detailSuits)
Import.tagsBox = metaBox(Copy.detailTags)
local hint = ns.Style.Text(details, "GameFontHighlightSmall", { wrap = true, color = ns.Style.MUTED_COLOR })
hint:SetPoint("TOPLEFT", details, "TOPLEFT", 0, -fieldCount * FIELD_H - 4)
hint:SetPoint("RIGHT", details, "RIGHT", 0, 0)
hint:SetText(Copy.detailsHint)

Import.meta = { tone = nil, faction = nil }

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
  for _, w in ipairs({ titleLabel, self.titleBox, self.previewButton, self.detailsButton }) do w:SetShown(one) end
  self.details:SetShown(open)
  for _, w in ipairs({ self.summary, self.preview, self.previewBar }) do w:SetShown(not open) end
  local top = one and BODY_TOP or TOP
  self.box:ClearAllPoints()
  self.box:SetPoint("TOPLEFT", frame.Head, "BOTTOMLEFT", PAD, top)
  self.box:SetPoint("BOTTOMRIGHT", frame, "BOTTOM", LEFT_END, BODY_BOTTOM)
  self.summary:ClearAllPoints()
  self.summary:SetPoint("TOPLEFT", frame.Head, "BOTTOM", RIGHT_START, top)
  self.summary:SetPoint("RIGHT", frame, "RIGHT", -PAD, 0)
  self.preview:ClearAllPoints()
  self.preview:SetPoint("TOPLEFT", frame.Head, "BOTTOM", RIGHT_START, top - SUMMARY_H)
  self.preview:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -(PAD + SCROLLBAR_W), BODY_BOTTOM)
end

-- Only shows and hides: the fields keep their values and are saved either way.
function Import:SetDetailsOpen(open)
  self.detailsOpen = open and true or false
  self:Layout()
  self:UpdateDetails()
end

-- Status line: Save feedback (failures).
Import.status = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
Import.status:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", PAD, PAD)
Import.status:SetPoint("RIGHT", frame, "RIGHT", -(PAD * 2 + BUTTON_W * 2), 0)
Import.status:SetJustifyH("LEFT")

Import.cancelButton = ns.Style.TextButton(frame, "normal", Copy.cancelLabel,
  { width = BUTTON_W, height = BUTTON_H, onClick = function() Import:Cancel() end })
Import.cancelButton:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -PAD, PAD + 8)

Import.saveButton = ns.Style.TextButton(frame, "primary", Copy.saveLabel,
  { width = BUTTON_W, height = BUTTON_H, onClick = function() Import:Save() end })
Import.saveButton:SetPoint("RIGHT", Import.cancelButton, "LEFT", -8, 0)
Import.saveButton:SetEnabled(false)

-- Insert example sits left of Save; the status line stops before it.
Import.insertButton = ns.Style.TextButton(frame, "secondary", Copy.insertExampleLabel,
  { width = BUTTON_W, height = BUTTON_H })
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
Import.newButton = ns.Style.TextButton(frame, "secondary", Copy.newLabel,
  { height = 20, onClick = function() Import:Open() end })
ns.Style.Tooltip(Import.newButton, Copy.newLabel, Copy.tipNewBody)
Import.newButton:Hide()

Import.editingId = nil
Import.last = nil
Import.summaryBase = ""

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
  self.previewButton:Set(Copy.previewLabel, 0, not self.detailsOpen)
  self.detailsButton:Set(Copy.detailsLabel, #filledDetails(), self.detailsOpen)
end
Import:SetDetailsOpen(false)

ns.Style.Tooltip(Import.detailsButton, function() return Copy.detailsLabel end, function()
  local lines = filledDetails()
  return #lines > 0 and table.concat(lines, "\n") or Copy.tipDetailsEmpty
end)

-- "%d error(s), %d warning(s)" with each "(s)" resolved against its own count.
local function countsLine(errors, warnings)
  local counts, i = { errors, warnings }, 0
  local line = Copy.importSummary:format(errors, warnings)
  return (line:gsub("%(s%)", function()
    i = i + 1
    return counts[i] == 1 and "" or "s"
  end))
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
  self.ApplyFields(f)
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

-- Back to the Library. A changed own story is as it was; a new story stays for the next visit.
function Import:Cancel()
  local id = self.editingId
  if id then
    self.editDrafts[id], self.editingId, self.title = nil, nil, nil
    Import.ApplyFields(self.newDraft)
  end
  ns.LibraryUI:Open(id)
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

-- Puts the cursor at the end of a line of the story. Without that line, it stays where it is.
function Import:GoTo(spot)
  local line = self.last and ns.Parse.LineOf(self.last, spot.section, spot.src)
  if not line then return end
  local text, at = self.box:GetText() or "", 0
  for _ = 1, line do at = (text:find("\n", at + 1, true) or #text + 1) end
  self.box:GetEditBox():SetCursorPosition(at - 1)
end

-- With an own story id the page is filled with that story; otherwise it holds the unsaved new story,
-- with all its details. opts.copy: the story was just duplicated.
-- opts.place: the line to stand at.
function Import:Open(storyId, opts)
  local record = ns.Own.Get(storyId)
  local id = record and storyId or nil
  if self.editingId ~= id then
    Import.SetAside()
    self.editingId = id
    Import.ApplyFields(record and (self.editDrafts[id] or Import.RecordFields(record)) or self.newDraft)
    self:SetDetailsOpen(false)
  elseif not frame:IsShown() then
    self:SetDetailsOpen(false)
  end
  self.title = not record and Copy.importNew or opts and opts.copy and Copy.importCopy or Copy.importEdit
  self:Resume()
  if opts and opts.place then self:GoTo(opts.place) end
end

ns.SlashHandlers.new = function() Import:Open() end
ns.SlashHandlers.import = ns.SlashHandlers.new

-- A story that is deleted is not being changed any longer.
ns.Events:On("LIBRARY_CHANGED", function(id)
  if id == nil or ns.Own.Get(id) then return end
  Import.editDrafts[id] = nil
  if id ~= Import.editingId then return end
  Import.editingId, Import.title = nil, nil
  Import.ApplyFields(Import.newDraft)
  if frame:IsShown() then Import:Resume() end
end)

-- Another race in the settings tells other lines.
ns.Events:On("VOICE_CHANGED", function()
  if frame:IsShown() then Import:Refresh() end
end)
