local _, ns = ...

-- Story Library window: own and bundled stories in one list, with progress per story (LIB-01).
-- Pure navigation and data management: nothing here ever sends chat.
local L = {}
ns.LibraryUI = L

local PAD = 12
local TOP = -34
local ROW_H, HEADER_H = 20, 22
local BUTTON_W, BUTTON_H = 90, 24
-- Bottom action row: 2 left + 3 right buttons must fit the minimum window width (480) without overlap.
local ACTION_W = 80
local BROKEN_RGB = RED_FONT_COLOR
local ROW2, ROW3, LIST_TOP = 28, 56, 84
local DETAIL_H = 112

local frame = CreateFrame("Frame", "LMTYASLibraryFrame", UIParent)
L.frame = frame
ns.Style.Window(frame)
frame:SetFrameStrata("DIALOG")
frame:Hide()
tinsert(UISpecialFrames, "LMTYASLibraryFrame")
ns.Window.Setup(frame, function()
  local ui = ns.DB.ui
  if type(ui.library) ~= "table" then ui.library = {} end
  return ui.library
end, { defaultW = 560, defaultH = 560, minW = 480, minH = 420 })

L.selectedId = nil
-- Session-only view state (D-18): never written to SavedVariables.
L.state = { q = "", zone = nil, tone = nil, faction = nil, mine = false, groupBy = "source" }
L.lastPickId = nil
L.filteredIds = {}

L.importButton = CreateFrame("Button", nil, frame)
ns.Style.Button(L.importButton, "normal")
L.importButton:SetSize(BUTTON_W, BUTTON_H)
L.importButton:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD, TOP - ROW2)
L.importButton:SetText("Import...")
L.importButton:SetScript("OnClick", function() ns.Import:Open() end)

L.tellButton = CreateFrame("Button", nil, frame)
ns.Style.Button(L.tellButton, "primary")
L.tellButton:SetSize(ACTION_W, BUTTON_H)
L.tellButton:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -(PAD + 12), PAD)
L.tellButton:SetText("Tell")

L.deleteButton = CreateFrame("Button", nil, frame)
ns.Style.Button(L.deleteButton, "normal")
L.deleteButton:SetSize(ACTION_W, BUTTON_H)
L.deleteButton:SetPoint("RIGHT", L.tellButton, "LEFT", -6, 0)
L.deleteButton:SetText("Delete")

L.editButton = CreateFrame("Button", nil, frame)
ns.Style.Button(L.editButton, "normal")
L.editButton:SetSize(ACTION_W, BUTTON_H)
L.editButton:SetPoint("RIGHT", L.deleteButton, "LEFT", -6, 0)
L.editButton:SetText("Edit text")

L.duplicateButton = CreateFrame("Button", nil, frame)
ns.Style.Button(L.duplicateButton, "normal")
L.duplicateButton:SetSize(ACTION_W, BUTTON_H)
L.duplicateButton:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", PAD + 4, PAD)
L.duplicateButton:SetText("Duplicate")

L.backgroundButton = CreateFrame("Button", nil, frame)
ns.Style.Button(L.backgroundButton, "normal")
L.backgroundButton:SetSize(ACTION_W, BUTTON_H)
L.backgroundButton:SetPoint("LEFT", L.duplicateButton, "RIGHT", 6, 0)
L.backgroundButton:SetText("Background")

-- Widen an action button to its text (floor ACTION_W) so longer labels are not clipped (WR-03).
-- Budget: about 46px spare at the 480 minimum width.
local function fitToText(btn)
  ns.Style.FitButton(btn, ACTION_W)
end
fitToText(L.duplicateButton)
fitToText(L.backgroundButton)

L.list = CreateFrame("Frame", nil, frame, "WowScrollBoxList")
L.list:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD, TOP - LIST_TOP)
L.list:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -(PAD + 20), PAD + BUTTON_H + DETAIL_H + 12)
L.scrollBar = CreateFrame("EventFrame", nil, frame, "MinimalScrollBar")
L.scrollBar:SetPoint("TOPLEFT", L.list, "TOPRIGHT", 4, 0)
L.scrollBar:SetPoint("BOTTOMLEFT", L.list, "BOTTOMRIGHT", 4, 0)
L.view = CreateScrollBoxListLinearView(0, 0, 0, 0, 2)
ScrollUtil.InitScrollBoxListWithScrollBar(L.list, L.scrollBar, L.view)
ns.Style.ScrollThumb(L.scrollBar)

local function sanitize(s)
  return ns.Story.Sanitize(tostring(s or ""))
end

-- Filter bar: search, three filters, Group by, Pick for me, Clear, Tell as (D-14..D-17, D-05).
local function setupDropdown(d, width, defaultText)
  d:SetWidth(width)
  d:SetDefaultText(defaultText)
  ns.Style.Dropdown(d)
  return d
end

local function capitalise(s)
  return (s:sub(1, 1):upper() .. s:sub(2))
end

L.searchBox = CreateFrame("EditBox", nil, frame, "SearchBoxTemplate")
L.searchBox:SetSize(120, 20)
L.searchBox:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD + 6, TOP - 2)
L.searchBox:SetAutoFocus(false)
ns.Style.Input(L.searchBox)
-- HookScript keeps the template's own clear-button and hint handling.
L.searchBox:HookScript("OnTextChanged", function(self)
  L.state.q = self:GetText() or ""
  L:Refresh()
end)

L.zoneDropdown = CreateFrame("DropdownButton", nil, frame, "WowStyle1DropdownTemplate")
setupDropdown(L.zoneDropdown, 90, "Zone")
L.zoneDropdown:SetPoint("LEFT", L.searchBox, "RIGHT", 6, 0)
L.toneDropdown = CreateFrame("DropdownButton", nil, frame, "WowStyle1DropdownTemplate")
setupDropdown(L.toneDropdown, 90, "Tone")
L.toneDropdown:SetPoint("LEFT", L.zoneDropdown, "RIGHT", 4, 0)
L.factionDropdown = CreateFrame("DropdownButton", nil, frame, "WowStyle1DropdownTemplate")
setupDropdown(L.factionDropdown, 90, "Faction")
L.factionDropdown:SetPoint("LEFT", L.toneDropdown, "RIGHT", 4, 0)

L.pickButton = CreateFrame("Button", nil, frame)
ns.Style.Button(L.pickButton, "normal")
L.pickButton:SetSize(BUTTON_W, BUTTON_H)
L.pickButton:SetPoint("LEFT", L.importButton, "RIGHT", 6, 0)

L.groupDropdown = CreateFrame("DropdownButton", nil, frame, "WowStyle1DropdownTemplate")
setupDropdown(L.groupDropdown, 120, "Group by")
L.groupDropdown:SetPoint("LEFT", L.pickButton, "RIGHT", 6, 0)

L.clearButton = CreateFrame("Button", nil, frame)
ns.Style.Button(L.clearButton, "normal")
L.clearButton:SetSize(60, BUTTON_H)
L.clearButton:SetPoint("LEFT", L.groupDropdown, "RIGHT", 6, 0)

L.mineCheck = CreateFrame("CheckButton", nil, frame, "UICheckButtonTemplate")
L.mineCheck:SetSize(24, 24)
L.mineCheck:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD, TOP - ROW3)
L.mineLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
L.mineLabel:SetPoint("LEFT", L.mineCheck, "RIGHT", 2, 0)

L.tellAsDropdown = CreateFrame("DropdownButton", nil, frame, "WowStyle1DropdownTemplate")
setupDropdown(L.tellAsDropdown, 150, "Tell as")
L.tellAsDropdown:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -(PAD + 20), TOP - ROW3 - 2)

-- Blizzard's SetupMenu generates at once when the dropdown is shown, but ns.Copy (Entry.lua)
-- loads after this file. Skip that load-time pass; OnShow and opening the menu regenerate it.
local function setupMenu(dropdown, generator)
  dropdown:SetupMenu(function(owner, root)
    if not ns.Copy then return end
    generator(owner, root)
  end)
end

-- One radio group per filter field; zones are read again every time the menu opens.
local function filterMenu(dropdown, field, anyLabel, valuesFn)
  setupMenu(dropdown, function(_, root)
    local function add(label, value)
      root:CreateRadio(label, function() return L.state[field] == value end, function()
        L.state[field] = value
        L:Refresh()
      end)
    end
    add(ns.Copy[anyLabel], nil)
    for _, item in ipairs(valuesFn()) do add(item.label, item.value) end
    add(ns.Copy.unspecified, ns.Catalog.UNSPECIFIED)
  end)
end

local function zoneValues()
  local out = {}
  for _, z in ipairs(ns.Catalog.Zones(ns.Catalog.Entries(ns.Voice.Context()))) do
    out[#out + 1] = { label = z, value = z }
  end
  return out
end
local function toneValues()
  local out = {}
  for _, t in ipairs(ns.Story.TONES) do out[#out + 1] = { label = capitalise(t), value = t } end
  return out
end
local function factionValues()
  local out = {}
  for _, f in ipairs(ns.Story.FACTIONS) do out[#out + 1] = { label = f, value = f } end
  return out
end

filterMenu(L.zoneDropdown, "zone", "anyZone", zoneValues)
filterMenu(L.toneDropdown, "tone", "anyTone", toneValues)
filterMenu(L.factionDropdown, "faction", "anyFaction", factionValues)

setupMenu(L.groupDropdown, function(_, root)
  local Copy = ns.Copy
  for _, g in ipairs({
    { "source", Copy.groupSource }, { "zone", Copy.groupZone },
    { "tone", Copy.groupTone }, { "faction", Copy.groupFaction },
  }) do
    root:CreateRadio(g[2], function() return L.state.groupBy == g[1] end, function()
      L.state.groupBy = g[1]
      L:Refresh()
    end)
  end
end)

setupMenu(L.tellAsDropdown, function(_, root)
  local Copy = ns.Copy
  local ctx = ns.Voice.Context()
  for _, o in ipairs(ns.Voice.TellAsOptions()) do
    local label = o.label
    if o.value == "auto" then label = Copy.tellAsAuto:format(sanitize(ctx.label or "?")) end
    if o.value == "neutral" then label = Copy.tellAsNeutral end
    root:CreateRadio(label, function() return ns.Voice.GetTellAs() == o.value end, function()
      L:SetTellAs(o.value)
    end)
  end
end)

L.mineCheck:SetScript("OnClick", function(self)
  L.state.mine = self:GetChecked() and true or false
  L:Refresh()
end)

local function filterActive()
  local s = L.state
  return (s.q or ""):match("%S") ~= nil or s.zone ~= nil or s.tone ~= nil or s.faction ~= nil or s.mine
end

function L:ApplyCopy()
  local Copy = ns.Copy
  self.pickButton:SetText(Copy.pickForMe)
  self.clearButton:SetText(Copy.clearLabel)
  self.mineLabel:SetText(Copy.onlyMine)
  self.zoneDropdown:SetDefaultText(Copy.filterZone)
  self.toneDropdown:SetDefaultText(Copy.filterTone)
  self.factionDropdown:SetDefaultText(Copy.filterFaction)
  self.groupDropdown:SetDefaultText(Copy.groupByLabel)
  self.tellAsDropdown:SetDefaultText(Copy.tellAsLabel)
  self.duplicateButton:SetText(Copy.duplicateLabel)
  self.backgroundButton:SetText(Copy.backgroundLabel)
  self.duplicateButton:SetText(Copy.duplicateLabel)
  self.backgroundButton:SetText(Copy.backgroundLabel)
end

function L:SetTellAs(v)
  local r = ns.Voice.SetTellAs(v)
  if r == "deferred" then print("lmtyas: " .. ns.Copy.tellAsDeferred) end
  self:Refresh()
  return r
end

function L:ClearFilters()
  local s = self.state
  s.q, s.zone, s.tone, s.faction, s.mine, s.groupBy = "", nil, nil, nil, false, "source"
  self.searchBox:SetText("")
  self.mineCheck:SetChecked(false)
  for _, d in ipairs({ self.zoneDropdown, self.toneDropdown, self.factionDropdown, self.groupDropdown }) do
    d:GenerateMenu()
  end
  self:Refresh()
end

function L:PickForMe()
  local id = ns.Catalog.Pick(self.filteredEntries or {}, self.lastPickId)
  if not id then return end
  self.selectedId = id
  self.lastPickId = id
  self:Refresh()
  for i, e in ipairs(self.elements) do
    if e.id == id then
      if self.list.ScrollToElementDataIndex then self.list:ScrollToElementDataIndex(i) end
      break
    end
  end
end

-- Filtered catalog flattened into header / hint / story elements (D-14, D-15).
function L:BuildElements()
  local Copy = ns.Copy
  local ctx = ns.Voice.Context()
  local entries = ns.Catalog.Entries(ctx)
  local filtered = ns.Catalog.Filter(entries, self.state, ctx)
  self.filteredEntries = filtered
  self.filteredIds = {}
  for i, e in ipairs(filtered) do self.filteredIds[i] = e.id end
  local active = filterActive()
  if #filtered == 0 and active then return { { hint = Copy.noMatch } } end
  local elements = {}
  for _, g in ipairs(ns.Catalog.Group(filtered, self.state.groupBy, ctx)) do
    if #g.items > 0 or (not active and (g.hint or g.key == "bundled")) then
      elements[#elements + 1] = { header = g.header }
      if #g.items == 0 and g.hint then elements[#elements + 1] = { hint = g.hint } end
      for _, e in ipairs(g.items) do elements[#elements + 1] = e end
    end
  end
  return elements
end

local function rowText(e)
  local Copy = ns.Copy
  local text = sanitize(e.title)
  if e.broken then
    return text .. "  " .. Copy.brokenTag .. ": " .. sanitize(e.broken)
  end
  -- Short rows (D-19): title, length, first zone, branch and progress tags.
  if e.stats then text = text .. "  " .. Copy.linesFmt:format(e.stats.sendable) end
  if e.zone1 and e.zone1 ~= "" then text = text .. "  " .. sanitize(e.zone1) end
  if e.stats and e.stats.branching then text = text .. "  " .. Copy.branchTag end
  if e.position and e.position.pos > 0 then
    text = text .. "  " .. Copy.progressFmt:format(e.position.pos)
  end
  return text
end

-- Detail panel (D-12, D-19, D-21): metadata of the selected story above the action buttons.
L.detail = CreateFrame("Frame", nil, frame)
L.detail:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", PAD, PAD + BUTTON_H + 6)
L.detail:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -(PAD + 12), PAD + BUTTON_H + 6)
L.detail:SetHeight(DETAIL_H)

local function detailLine(template, y)
  local fs = L.detail:CreateFontString(nil, "OVERLAY", template)
  fs:SetPoint("TOPLEFT", L.detail, "TOPLEFT", 4, y)
  fs:SetPoint("TOPRIGHT", L.detail, "TOPRIGHT", -4, y)
  fs:SetJustifyH("LEFT")
  fs:SetWordWrap(false)
  return fs
end
L.detailTitle = detailLine("GameFontNormal", -2)
L.detailInfo = detailLine("GameFontHighlightSmall", -20)
L.detailLength = detailLine("GameFontHighlightSmall", -34)
L.detailSuits = detailLine("GameFontHighlightSmall", -48)
L.detailSources = detailLine("GameFontHighlightSmall", -62)
L.detailSummary = detailLine("GameFontHighlightSmall", -76)
L.detailSummary:SetWordWrap(true)
L.detailSummary:SetMaxLines(2)
L.detailSummary:SetHeight(28)

local function joined(list)
  local out = {}
  for _, v in ipairs(list or {}) do out[#out + 1] = sanitize(v) end
  return table.concat(out, ", ")
end

function L:UpdateDetail()
  local Copy = ns.Copy
  local id = self.selectedId
  local e
  for _, x in ipairs(self.filteredEntries or {}) do
    if x.id == id then e = x break end
  end
  if not e then
    self.detailTitle:SetText(Copy.detailEmpty)
    self.detailInfo:SetText("")
    self.detailLength:SetText("")
    self.detailSuits:SetText("")
    self.detailSources:SetText("")
    self.detailSummary:SetText("")
    return
  end
  self.detailTitle:SetText(sanitize(e.title))
  if e.broken then
    self.detailInfo:SetText(Copy.brokenTag .. ": " .. sanitize(e.broken))
    self.detailLength:SetText("")
    self.detailSuits:SetText("")
    self.detailSources:SetText("")
    self.detailSummary:SetText("")
    return
  end
  local zones = joined(e.zones)
  local toneTags = {}
  if e.tone then toneTags[1] = sanitize(e.tone) end
  for _, t in ipairs(e.tags or {}) do toneTags[#toneTags + 1] = sanitize(t) end
  self.detailInfo:SetText(table.concat({
    zones ~= "" and zones or Copy.unspecified,
    e.faction and sanitize(e.faction) or Copy.unspecified,
    #toneTags > 0 and table.concat(toneTags, ", ") or Copy.unspecified,
  }, " \194\183 "))
  local length = ns.Catalog.LengthText(e)
  if e.author then length = length .. " \194\183 " .. Copy.byFmt:format(sanitize(e.author)) end
  self.detailLength:SetText(length)
  if e.explicitSuits then
    self.detailSuits:SetText(Copy.suitsFmt:format(ns.Voice.FormatSuits(e.suits)))
  else
    self.detailSuits:SetText(Copy.suitsAny)
  end
  self.detailSources:SetText(e.sources and e.sources > 0 and Copy.sourcesFmt:format(e.sources) or "")
  self.detailSummary:SetText(e.summary and sanitize(e.summary) or "")
end

L.view:SetElementInitializer("Button", function(row, e)
  if not row.lmtyasInit then
    row.lmtyasInit = true
    row.Text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.Text:SetPoint("LEFT", row, "LEFT", 6, 0)
    row.Text:SetPoint("RIGHT", row, "RIGHT", -4, 0)
    row.Text:SetJustifyH("LEFT")
    row.Highlight = ns.Style.Glow(row)
    ns.Style.HoverWash(row)
    row:RegisterForClicks("LeftButtonUp")
    row:SetScript("OnClick", function(self)
      if self.storyId then
        L.selectedId = self.storyId
        L:Refresh()
      end
    end)
  end
  row.storyId = e.id
  if e.header then
    row.Text:SetText(e.header)
    row.Text:SetTextColor(NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b)
    row.Highlight:Hide()
  elseif e.hint then
    row.Text:SetText(e.hint)
    row.Text:SetTextColor(GRAY_FONT_COLOR.r, GRAY_FONT_COLOR.g, GRAY_FONT_COLOR.b)
    row.Highlight:Hide()
  else
    row.Text:SetText(rowText(e))
    local c = e.broken and BROKEN_RGB or HIGHLIGHT_FONT_COLOR
    row.Text:SetTextColor(c.r, c.g, c.b)
    if e.id == L.selectedId then row.Highlight:Show() else row.Highlight:Hide() end
  end
end)

L.view:SetElementExtentCalculator(function(_, e)
  if e.header then return HEADER_H end
  return ROW_H
end)

function L:UpdateButtons()
  local id = self.selectedId
  local registered = id ~= nil and ns.Library[id] ~= nil
  local own = id ~= nil and ns.Own.IsOwnId(id) and ns.Own.Get(id) ~= nil
  local canPick = false
  for _, e in ipairs(self.filteredEntries or {}) do
    if not e.broken then canPick = true break end
  end
  self.pickButton:SetEnabled(canPick)
  self.tellButton:SetEnabled(registered)
  self.editButton:SetEnabled(own)
  self.deleteButton:SetEnabled(own)
  local broken = false
  for _, e in ipairs(self.filteredEntries or {}) do
    if e.id == id and e.broken then broken = true break end
  end
  self.duplicateButton:SetEnabled(registered and not ns.Own.IsOwnId(id) and not broken)
  self.backgroundButton:SetEnabled(registered and not broken)
  self:UpdateDetail()
  -- An open background viewer follows the selection (re-render, not toggle).
  if ns.Sheet.viewerId and ns.Sheet.viewerId ~= id then
    if registered and not broken then ns.Sheet.ShowFor(id, frame) else ns.Sheet.HideViewer() end
  end
end

function L:Refresh()
  local elements = self:BuildElements()
  if self.selectedId then
    local found = false
    for _, e in ipairs(elements) do
      if e.id == self.selectedId then found = true break end
    end
    if not found then self.selectedId = nil end
  end
  self.elements = elements
  self.list:SetDataProvider(CreateDataProvider(elements))
  self:UpdateButtons()
end

function L:Open()
  self:ApplyCopy()
  if frame.TitleText then frame.TitleText:SetText(ns.Copy.libraryTitle) end
  frame:Show()
  self:Refresh()
end

function L:Toggle()
  if frame:IsShown() then frame:Hide() else self:Open() end
end

-- Loads the story with its saved position and shows the prompter.
function L:DoTell(id)
  if not id or not ns.Library[id] then return end
  ns.Player:Load(id, { resume = true })
  ns.UI:Show()
end

-- Dialogs are built on first use: ns.Copy (Entry.lua) loads after this file. The text is
-- "%s" and the caller passes the finished sentence, so titles can never inject format codes.
local function ensureDialogs()
  local Copy = ns.Copy
  if not StaticPopupDialogs["LMTYAS_SWITCH"] then
    StaticPopupDialogs["LMTYAS_SWITCH"] = {
      text = "%s",
      button1 = Copy.switchLabel,
      button2 = Copy.cancelLabel,
      OnAccept = function(_, data)
        if data and data.id then L:DoTell(data.id) end
      end,
      timeout = 0, whileDead = true, hideOnEscape = true,
    }
  end
  if not StaticPopupDialogs["LMTYAS_DELETE"] then
    StaticPopupDialogs["LMTYAS_DELETE"] = {
      text = "%s",
      button1 = Copy.deleteLabel,
      button2 = Copy.cancelLabel,
      OnAccept = function(_, data)
        if data and data.id and ns.Own.IsOwnId(data.id) then ns.Own.Delete(data.id) end
      end,
      timeout = 0, whileDead = true, hideOnEscape = true,
    }
  end
end

function L:Tell(id)
  if not id or not ns.Library[id] then return end
  local state = ns.Player:State()
  if id == state.storyId then
    ns.UI:Show()
  elseif ns.Player:IsMidStory() then
    self:OfferSwitch(id)
  else
    self:DoTell(id)
  end
end

-- Asks before leaving the story in progress for story `id` (shared with Import save).
function L:OfferSwitch(id)
  ensureDialogs()
  local state = ns.Player:State()
  StaticPopup_Show("LMTYAS_SWITCH", ns.Copy.switchConfirm:format(state.pos, sanitize(state.title)), nil, { id = id })
end

function L:Edit(id)
  if id and ns.Own.IsOwnId(id) and ns.Own.Get(id) then ns.Import:Open(id) end
end

function L:Delete(id)
  local record = id and ns.Own.IsOwnId(id) and ns.Own.Get(id)
  if not record then return end
  ensureDialogs()
  StaticPopup_Show("LMTYAS_DELETE", ns.Copy.deleteConfirm:format(sanitize(record.title)), nil, { id = id })
end

-- Copies a bundled story into the teller's own stories (in their voice) and opens it for editing.
function L:Duplicate(id)
  if not id or not ns.Library[id] or ns.Own.IsOwnId(id) then return end
  local ok, res = ns.Own.Duplicate(id, ns.Voice.Context())
  if not ok then
    print("lmtyas: " .. ns.Copy.duplicateFailed:format(sanitize(type(res) == "table" and res[1] or "")))
    return
  end
  self.selectedId = res
  self:Refresh()
  ns.Import:Open(res)
end

-- Shows the background sheet beside the Library; never loads the story.
function L:ShowBackground(id)
  if not id or not ns.Library[id] then return end
  ns.Sheet.ShowFor(id, frame)
end

L.duplicateButton:SetScript("OnClick", function() L:Duplicate(L.selectedId) end)
L.backgroundButton:SetScript("OnClick", function() L:ShowBackground(L.selectedId) end)
frame:HookScript("OnHide", function() ns.Sheet.HideViewer() end)
L.pickButton:SetScript("OnClick", function() L:PickForMe() end)
L.clearButton:SetScript("OnClick", function() L:ClearFilters() end)
L.tellButton:SetScript("OnClick", function() L:Tell(L.selectedId) end)
L.editButton:SetScript("OnClick", function() L:Edit(L.selectedId) end)
L.deleteButton:SetScript("OnClick", function() L:Delete(L.selectedId) end)

local function onChanged()
  if frame:IsShown() then L:Refresh() end
end
ns.Events:On("LIBRARY_CHANGED", onChanged)
ns.Events:On("CURSOR_CHANGED", onChanged)

ns.SlashHandlers.library = function() L:Toggle() end
