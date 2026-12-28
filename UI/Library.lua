local _, ns = ...
local Copy = ns.Copy

-- Story Library window: own and bundled stories in one list, with progress per story (LIB-01).
-- Pure navigation and data management: nothing here ever sends chat.
local L = {}
ns.LibraryUI = L

local PAD = 12
local TOP = -34
local ROW_H, HEADER_H, STORY_H = 20, 22, 36
local BUTTON_W, BUTTON_H = 90, 24
-- Bottom action row: More on the left, Background and Tell on the right.
local ACTION_W = 80
local BROKEN_RGB = RED_FONT_COLOR
local ROW2, ROW3 = 28, 56
local FILTER_H = 52
local DETAIL_H = 112

local frame = CreateFrame("Frame", "LMTYASLibraryFrame", UIParent)
L.frame = frame
ns.Style.Window(frame, Copy.libraryTitle)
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
L.state = { q = "", zone = nil, tone = nil, faction = nil, mine = false, fav = false, groupBy = "source" }
L.lastPickId = nil
L.filteredIds = {}

L.importButton = CreateFrame("Button", nil, frame)
ns.Style.Button(L.importButton, "normal")
L.importButton:SetSize(BUTTON_W, BUTTON_H)
L.importButton:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -(PAD + 20), TOP)
L.importButton:SetText(Copy.importLabel)
L.importButton:SetScript("OnClick", function() ns.Import:Open() end)

L.tellButton = CreateFrame("Button", nil, frame)
ns.Style.Button(L.tellButton, "primary")
L.tellButton:SetSize(ACTION_W, BUTTON_H)
L.tellButton:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -(PAD + 12), PAD)
L.tellButton:SetText(Copy.tellLabel)

-- Edit text, Duplicate and Delete (04.4 D-08). Always enabled, so the reasons can be read.
L.moreButton = ns.Style.MenuButton(frame, "normal", true)
L.moreButton:SetSize(ACTION_W, BUTTON_H)
L.moreButton:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", PAD + 4, PAD)
L.moreButton:SetText(Copy.moreLabel)

L.backgroundButton = CreateFrame("Button", nil, frame)
ns.Style.Button(L.backgroundButton, "normal")
L.backgroundButton:SetSize(ACTION_W, BUTTON_H)
L.backgroundButton:SetPoint("RIGHT", L.tellButton, "LEFT", -6, 0)
L.backgroundButton:SetText(Copy.backgroundLabel)

-- Widen an action button to its text (floor ACTION_W) so longer labels are not clipped (WR-03).
local function fitToText(btn)
  ns.Style.FitButton(btn, ACTION_W)
end
fitToText(L.backgroundButton)

L.list = CreateFrame("Frame", nil, frame, "WowScrollBoxList")
L.list:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD, TOP - ROW3)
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

local capitalise = ns.Util.Capitalise

L.searchBox = CreateFrame("EditBox", nil, frame, "SearchBoxTemplate")
L.searchBox:SetHeight(20)
L.searchBox:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD + 6, TOP - 2)
L.searchBox:SetPoint("TOPRIGHT", L.importButton, "TOPLEFT", -6, -2)
L.searchBox:SetAutoFocus(false)
ns.Style.Input(L.searchBox)
-- HookScript keeps the template's own clear-button and hint handling.
L.searchBox:HookScript("OnTextChanged", function(self)
  L.state.q = self:GetText() or ""
  L:Refresh(true)
end)

-- Row 2 (always visible): Filter toggle, Pick for me, Clear, Telling as (D-10, D-12).
L.filterButton = CreateFrame("Button", nil, frame)
ns.Style.Button(L.filterButton, "secondary")
L.filterButton:SetSize(64, 20)
L.filterButton:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD, TOP - ROW2 - 2)
L.filterButton:SetScript("OnClick", function() L:SetFiltersOpen(not L.filterArea:IsShown()) end)

-- Collapsible area below row 2: Zone, Tone, Faction, Group by, Only mine, Only favourites.
L.filterArea = CreateFrame("Frame", nil, frame)
L.filterArea:SetPoint("TOPLEFT", L.filterButton, "BOTTOMLEFT", 0, -4)
L.filterArea:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -(PAD + 20), TOP - ROW3)
L.filterArea:SetHeight(FILTER_H)
L.filterArea:Hide()

L.zoneDropdown = CreateFrame("DropdownButton", nil, L.filterArea, "WowStyle1DropdownTemplate")
setupDropdown(L.zoneDropdown, 90, Copy.filterZone)
L.zoneDropdown:SetPoint("TOPLEFT", L.filterArea, "TOPLEFT", 0, 0)
L.toneDropdown = CreateFrame("DropdownButton", nil, L.filterArea, "WowStyle1DropdownTemplate")
setupDropdown(L.toneDropdown, 90, Copy.filterTone)
L.toneDropdown:SetPoint("LEFT", L.zoneDropdown, "RIGHT", 4, 0)
L.factionDropdown = CreateFrame("DropdownButton", nil, L.filterArea, "WowStyle1DropdownTemplate")
setupDropdown(L.factionDropdown, 90, Copy.filterFaction)
L.factionDropdown:SetPoint("LEFT", L.toneDropdown, "RIGHT", 4, 0)

L.pickButton = CreateFrame("Button", nil, frame)
ns.Style.Button(L.pickButton, "normal")
L.pickButton:SetSize(BUTTON_W, BUTTON_H)
L.pickButton:SetText(Copy.pickForMe)
L.pickButton:SetPoint("LEFT", L.filterButton, "RIGHT", 6, 0)

L.groupDropdown = CreateFrame("DropdownButton", nil, L.filterArea, "WowStyle1DropdownTemplate")
setupDropdown(L.groupDropdown, 120, Copy.groupByLabel)
L.groupDropdown:SetPoint("LEFT", L.factionDropdown, "RIGHT", 4, 0)

L.clearButton = CreateFrame("Button", nil, frame)
ns.Style.Button(L.clearButton, "normal")
L.clearButton:SetSize(60, BUTTON_H)
L.clearButton:SetText(Copy.clearLabel)
L.clearButton:SetPoint("LEFT", L.pickButton, "RIGHT", 6, 0)

L.mineCheck = CreateFrame("CheckButton", nil, L.filterArea, "UICheckButtonTemplate")
L.mineCheck:SetSize(24, 24)
L.mineCheck:SetPoint("TOPLEFT", L.filterArea, "TOPLEFT", 0, -28)
L.mineLabel = L.filterArea:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
L.mineLabel:SetPoint("LEFT", L.mineCheck, "RIGHT", 2, 0)
L.mineLabel:SetText(Copy.onlyMine)
L.favCheck = CreateFrame("CheckButton", nil, L.filterArea, "UICheckButtonTemplate")
L.favCheck:SetSize(24, 24)
L.favCheck:SetPoint("LEFT", L.mineLabel, "RIGHT", 12, 0)
L.favLabel = L.filterArea:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
L.favLabel:SetPoint("LEFT", L.favCheck, "RIGHT", 2, 0)
L.favLabel:SetText(Copy.onlyFavourites)

-- Read-only voice line; the setting lives in Settings (D-12).
L.tellingAsHit = CreateFrame("Frame", nil, frame)
L.tellingAsHit:SetPoint("LEFT", L.clearButton, "RIGHT", 8, 0)
L.tellingAsHit:SetPoint("RIGHT", frame, "RIGHT", -(PAD + 20), 0)
L.tellingAsHit:SetHeight(20)
L.tellingAsText = L.tellingAsHit:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
L.tellingAsText:SetAllPoints(L.tellingAsHit)
L.tellingAsText:SetJustifyH("LEFT")
L.tellingAsText:SetWordWrap(false)
ns.Util.SetColor(L.tellingAsText, ns.Style.MUTED_COLOR)

-- One radio group per filter field; zones are read again every time the menu opens.
local function filterMenu(dropdown, field, anyLabel, valuesFn)
  dropdown:SetupMenu(function(_, root)
    local function add(label, value)
      root:CreateRadio(label, function() return L.state[field] == value end, function()
        L.state[field] = value
        L:Refresh(true)
      end)
    end
    add(Copy[anyLabel], nil)
    for _, item in ipairs(valuesFn()) do add(item.label, item.value) end
    add(Copy.unspecified, ns.Catalog.UNSPECIFIED)
  end)
end

-- Blizzard's SetupMenu generates once at load time. There are no saved stories to read zones from
-- then; the menu is generated again at every opening.
local function zoneValues()
  local out = {}
  if not ns.DB.stories then return out end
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

L.groupDropdown:SetupMenu(function(_, root)
  for _, g in ipairs({
    { "source", Copy.groupSource }, { "zone", Copy.groupZone },
    { "tone", Copy.groupTone }, { "faction", Copy.groupFaction },
  }) do
    root:CreateRadio(g[2], function() return L.state.groupBy == g[1] end, function()
      L.state.groupBy = g[1]
      L:Refresh(true)
    end)
  end
end)

L.mineCheck:SetScript("OnClick", function(self)
  L.state.mine = self:GetChecked() and true or false
  L:Refresh(true)
end)
L.favCheck:SetScript("OnClick", function(self)
  L.state.fav = self:GetChecked() and true or false
  L:Refresh(true)
end)

local function filterActive()
  local s = L.state
  return (s.q or ""):match("%S") ~= nil or s.zone ~= nil or s.tone ~= nil or s.faction ~= nil or s.mine or s.fav
end

local function filterCount()
  local s = L.state
  local n = 0
  if s.zone ~= nil then n = n + 1 end
  if s.tone ~= nil then n = n + 1 end
  if s.faction ~= nil then n = n + 1 end
  if s.mine then n = n + 1 end
  if s.fav then n = n + 1 end
  return n
end

function L:UpdateFilterLabel()
  local n = filterCount()
  self.filterButton:SetText(n > 0 and Copy.filterCountFmt:format(n) or Copy.filterLabel)
  ns.Style.FitButton(self.filterButton, 64)
end

-- Shows or hides the filter area and re-anchors the list below the visible controls (D-10).
function L:SetFiltersOpen(open, noSave)
  open = open == true
  if open then self.filterArea:Show() else self.filterArea:Hide() end
  if not noSave and ns.DB and type(ns.DB.ui) == "table" then ns.DB.ui.libraryFiltersOpen = open end
  self.list:ClearAllPoints()
  if open then
    self.list:SetPoint("TOPLEFT", self.filterArea, "BOTTOMLEFT", 0, -8)
  else
    self.list:SetPoint("TOPLEFT", self.filterButton, "BOTTOMLEFT", 0, -4)
  end
  self.list:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -(PAD + 20), PAD + BUTTON_H + DETAIL_H + 12)
  if self.list.FullUpdate then self.list:FullUpdate() end
  self:UpdateFilterLabel()
end

function L:UpdateTellingAs()
  local ctx = ns.Voice.Context()
  local who
  if ctx.mode == "neutral" then
    who = Copy.tellAsNeutral
  elseif ctx.mode == "auto" then
    who = sanitize(ctx.label or ctx.faction or "?") .. " " .. Copy.tellingAsAuto
  else
    who = sanitize(ctx.label or "?")
  end
  self.tellingAsText:SetText(Copy.tellingAsFmt:format(who))
end

function L:SetTellAs(v)
  local r = ns.Voice.SetTellAs(v)
  if r == "deferred" then ns.Print(Copy.tellAsDeferred) end
  self:Refresh()
  return r
end

function L:ClearFilters()
  local s = self.state
  s.q, s.zone, s.tone, s.faction, s.mine, s.fav = "", nil, nil, nil, false, false
  self.searchBox:SetText("")
  self.mineCheck:SetChecked(false)
  self.favCheck:SetChecked(false)
  for _, d in ipairs({ self.zoneDropdown, self.toneDropdown, self.factionDropdown, self.groupDropdown }) do
    d:GenerateMenu()
  end
  self:Refresh(true)
end

function L:ScrollToStory(id)
  for i, e in ipairs(self.elements) do
    if e.id == id then
      if self.list.ScrollToElementDataIndex then self.list:ScrollToElementDataIndex(i) end
      break
    end
  end
end

function L:PickForMe()
  local id = ns.Catalog.Pick(self.filteredEntries or {}, self.lastPickId)
  if not id then return end
  self.selectedId = id
  self.lastPickId = id
  self:Refresh()
  self:ScrollToStory(id)
end

-- Filtered catalog flattened into header / hint / story elements (D-14, D-15).
function L:BuildElements()
  local ctx = ns.Voice.Context()
  self.zone = GetZoneText()
  ctx.zone = self.zone
  local entries = ns.Catalog.Entries(ctx)
  local filtered = ns.Catalog.Filter(entries, self.state, ctx)
  self.filteredEntries = filtered
  self.filteredIds = {}
  for i, e in ipairs(filtered) do self.filteredIds[i] = e.id end
  local active = filterActive()
  if #filtered == 0 and active then
    local none = self.state.fav and not ns.Lists.HasFavourites()
    return { { hint = none and Copy.noFavourites or Copy.noMatch } }
  end
  local elements = {}
  for _, g in ipairs(ns.Catalog.Group(filtered, self.state.groupBy, ctx)) do
    if #g.items > 0 or (not active and (g.hint or g.key == "bundled")) then
      elements[#elements + 1] = { header = g.header, key = g.key }
      if #g.items == 0 and g.hint then elements[#elements + 1] = { hint = g.hint } end
      for _, e in ipairs(g.items) do elements[#elements + 1] = e end
    end
  end
  return elements
end

local function titleOf(e)
  local text = sanitize(e.title)
  if e.broken then text = text .. "  " .. Copy.brokenTag .. ": " .. sanitize(e.broken) end
  return text
end

-- Length, branch and progress tags after the title; zone moved to the tag line (D-14).
local function metaOf(e)
  local text = ""
  if e.broken then return text end
  if e.stats then text = text .. "  " .. Copy.linesFmt:format(e.stats.sendable) end
  if e.stats and e.stats.branching then text = text .. "  " .. Copy.branchTag end
  if e.position and e.position.pos > 0 then
    text = text .. "  " .. Copy.progressFmt:format(e.position.pos)
  end
  return text
end

local function tagsOf(e)
  if e.broken then return "" end
  local parts = {}
  if e.zone1 and e.zone1 ~= "" then parts[#parts + 1] = sanitize(e.zone1) end
  if e.tone and e.tone ~= "" then parts[#parts + 1] = capitalise(sanitize(e.tone)) end
  if e.faction and e.faction ~= "" then parts[#parts + 1] = sanitize(e.faction) end
  return table.concat(parts, " \194\183 ")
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

-- Small buttons at the right end of a story row, for the row under the pointer and the selected one.
-- A set star always shows. They act on the row's own story and never select or open it.
local GLYPH_GAP = 3

local function buildControls(row)
  row.Star = ns.Style.GlyphButton(row, "star")
  row.Star:SetScript("OnClick", function() ns.Lists.ToggleFavourite(row.storyId) end)
  ns.Style.Tooltip(row.Star, function() return row.Star.on and Copy.isFavourite or Copy.markFavourite end,
    function() return row.Star.on and Copy.tipIsFavourite or Copy.tipMarkFavourite end)
  local function add(key, kind, fits, title, body, run)
    local b = ns.Style.GlyphButton(row, kind)
    b.fits = fits
    b:SetScript("OnClick", function() run(row.storyId) end)
    ns.Style.Tooltip(b, title, body)
    row[key] = b
  end
  local function listed(e) return e.tonight ~= nil end
  add("Add", "plus", function(e) return e.tonight == nil end, Copy.addTonight, Copy.tipAddTonight, ns.Lists.AddTonight)
  add("Remove", "minus", listed, Copy.removeTonight, Copy.tipRemoveTonight, ns.Lists.RemoveTonight)
  add("Down", "down", listed, Copy.moveDown, nil, function(id) ns.Lists.MoveTonight(id, 1) end)
  add("Up", "up", listed, Copy.moveUp, nil, function(id) ns.Lists.MoveTonight(id, -1) end)
  row.controls = { row.Star, row.Add, row.Remove, row.Down, row.Up } -- from the right
end

local function placeControls(row)
  local e = row.entry
  local hot = not row.isHeaderOrHint and (row.over or e.id == L.selectedId)
  local x = -4
  for _, b in ipairs(row.controls) do
    local on = hot and (not b.fits or b.fits(e)) or (b == row.Star and e.favourite == true)
    b:SetShown(on)
    if on then
      b:ClearAllPoints()
      b:SetPoint("RIGHT", row, "RIGHT", x, 0)
      x = x - ns.Style.GLYPH - GLYPH_GAP
    end
  end
  row.Text:SetPoint("RIGHT", row, "RIGHT", x, 0)
  row.Line2:SetPoint("RIGHT", row, "RIGHT", x, 0)
end

-- Tonight's own marks: the number or a tick before the title, and Clear list on its header.
local NUMBER_W = 22

local function buildTonight(row)
  row.Number = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  row.Number:SetPoint("LEFT", row, "LEFT", 6, 0)
  row.Tick = CreateFrame("Frame", nil, row)
  row.Tick:SetSize(ns.Style.GLYPH, ns.Style.GLYPH)
  row.Tick:SetPoint("LEFT", row, "LEFT", 2, 0)
  ns.Style.Glyph(row.Tick, "tick")
  row.Clear = CreateFrame("Button", nil, row)
  ns.Style.Button(row.Clear, "secondary")
  ns.UI.CompactHeaderButton(row.Clear)
  row.Clear:SetHeight(ns.Style.GLYPH)
  row.Clear:SetPoint("RIGHT", row, "RIGHT", -4, 0)
  row.Clear:SetText(Copy.clearList)
  ns.Style.FitButton(row.Clear, 60)
  row.Clear:SetScript("OnClick", function() ns.Lists.ClearTonight() end)
  ns.Style.Tooltip(row.Clear, Copy.clearList, Copy.tipClearList)
end

local function placeTonight(row, e)
  local told = e.told == true
  row.Clear:SetShown(e.key == "tonight")
  row.Tick:SetShown(told)
  row.Number:SetText(e.tonight and not told and e.tonight .. "." or "")
  row.Text:ClearAllPoints()
  row.Text:SetPoint("TOPLEFT", row, "TOPLEFT", e.tonight and 6 + NUMBER_W or 6, -4)
  row.Text:SetAlpha(told and 0.5 or 1)
  row.Line2:SetAlpha(told and 0.5 or 1)
  row.Up:SetEnabled((e.tonight or 1) > 1)
  row.Down:SetEnabled((e.tonight or 0) < #ns.Lists.Tonight())
end

-- The pointer on a button of the row is still on the row.
local function watchPointer(row)
  local function enter()
    row.over = true
    placeControls(row)
  end
  local function leave()
    row.over = row:IsMouseOver() == true
    placeControls(row)
  end
  row:HookScript("OnEnter", enter)
  row:HookScript("OnLeave", leave)
  for _, b in ipairs(row.controls) do
    b:HookScript("OnEnter", enter)
    b:HookScript("OnLeave", leave)
  end
end

L.view:SetElementInitializer("Button", function(row, e)
  if not row.lmtyasInit then
    row.lmtyasInit = true
    row.Text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.Text:SetPoint("TOPLEFT", row, "TOPLEFT", 6, -4)
    row.Text:SetPoint("RIGHT", row, "RIGHT", -4, 0)
    row.Text:SetJustifyH("LEFT")
    row.Text:SetWordWrap(false)
    row.Line2 = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    row.Line2:SetPoint("TOPLEFT", row.Text, "BOTTOMLEFT", 0, -2)
    row.Line2:SetPoint("RIGHT", row, "RIGHT", -4, 0)
    row.Line2:SetJustifyH("LEFT")
    row.Line2:SetWordWrap(false)
    ns.Util.SetColor(row.Line2, ns.Style.MUTED_COLOR)
    row.Highlight = ns.Style.Glow(row)
    ns.Style.HoverWash(row)
    row:RegisterForClicks("LeftButtonUp")
    row:SetScript("OnClick", function(self)
      if self.storyId then
        L.selectedId = self.storyId
        L.list:ReinitializeFrames()
        L:UpdateButtons()
      end
    end)
    row:SetScript("OnDoubleClick", function(self)
      if self.storyId and not self.isHeaderOrHint then L:Tell(self.storyId) end
    end)
    buildControls(row)
    buildTonight(row)
    watchPointer(row)
  end
  row.entry = e
  row.storyId = e.id
  row.isHeaderOrHint = (e.header or e.hint) and true or false
  row.over = row:IsMouseOver() == true
  row.Star:SetOn(e.favourite == true)
  placeTonight(row, e)
  placeControls(row)
  row.Line2:SetText("")
  if e.header then
    row.Text:SetText(e.header)
    row.Text:SetTextColor(NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b)
    row.Highlight:Hide()
  elseif e.hint then
    row.Text:SetText(e.hint)
    row.Text:SetTextColor(GRAY_FONT_COLOR.r, GRAY_FONT_COLOR.g, GRAY_FONT_COLOR.b)
    row.Highlight:Hide()
  else
    row.Text:SetText(titleOf(e) .. metaOf(e))
    row.Line2:SetText(tagsOf(e))
    local c = e.broken and BROKEN_RGB or HIGHLIGHT_FONT_COLOR
    row.Text:SetTextColor(c.r, c.g, c.b)
    if e.id == L.selectedId then row.Highlight:Show() else row.Highlight:Hide() end
  end
end)

L.view:SetElementExtentCalculator(function(_, e)
  if e.header then return HEADER_H end
  if e.hint then return ROW_H end
  return STORY_H
end)

function L:UpdateButtons()
  local id = self.selectedId
  local registered = id ~= nil and ns.Library[id] ~= nil
  local canPick = false
  for _, e in ipairs(self.filteredEntries or {}) do
    if not e.broken then canPick = true break end
  end
  self.pickButton:SetEnabled(canPick)
  self.tellButton:SetEnabled(registered)
  local broken = false
  for _, e in ipairs(self.filteredEntries or {}) do
    if e.id == id and e.broken then broken = true break end
  end
  self.backgroundButton:SetEnabled(registered and not broken)
  self:UpdateDetail()
  -- An open background viewer follows the selection (re-render, not toggle).
  if ns.Sheet.viewerId and ns.Sheet.viewerId ~= id then
    if registered and not broken then ns.Sheet.ShowFor(id, frame) else ns.Sheet.HideViewer() end
  end
end

-- fromTop: the teller changed what is listed. Otherwise the list stays where it was scrolled.
function L:Refresh(fromTop)
  local elements = self:BuildElements()
  if self.selectedId then
    local found = false
    for _, e in ipairs(elements) do
      if e.id == self.selectedId then found = true break end
    end
    if not found then self.selectedId = nil end
  end
  self.elements = elements
  self.list:SetDataProvider(CreateDataProvider(elements), not fromTop and ScrollBoxConstants.RetainScrollPosition or nil)
  self:UpdateFilterLabel()
  self:UpdateTellingAs()
  self:UpdateButtons()
end

-- id: a story to select and bring into view. Filters that could hide it are cleared.
function L:Open(id)
  frame:Show()
  self:SetFiltersOpen(ns.DB and ns.DB.ui and ns.DB.ui.libraryFiltersOpen, true)
  if id then
    if filterActive() then self:ClearFilters() end
    self.selectedId = id
  end
  self:Refresh(true)
  if id then self:ScrollToStory(id) end
end

function L:Toggle()
  if frame:IsShown() then frame:Hide() else self:Open() end
end

-- Loads the story with its saved position and shows the prompter. The Library closes, because at
-- its default position it covers the prompter and its Send button (04.3 D-02).
-- opts.rehearse: start in rehearsal instead of live. Loading ends any rehearsal in progress.
function L:DoTell(id, opts)
  if not id or not ns.Library[id] then return end
  ns.Player:Load(id, { resume = true })
  if opts and opts.rehearse then ns.Player.StartRehearsal() end
  frame:Hide()
  ns.UI:Show()
end

-- The text is "%s" and the caller passes the finished sentence, so titles can never inject
-- format codes.
StaticPopupDialogs["LMTYAS_SWITCH"] = {
  text = "%s",
  button1 = Copy.switchLabel,
  button2 = Copy.cancelLabel,
  OnAccept = function(_, data)
    if data and data.id then L:DoTell(data.id, { rehearse = data.rehearse }) end
  end,
  timeout = 0, whileDead = true, hideOnEscape = true,
}
StaticPopupDialogs["LMTYAS_DELETE"] = {
  text = "%s",
  button1 = Copy.deleteLabel,
  button2 = Copy.cancelLabel,
  OnAccept = function(_, data)
    if data and data.id and ns.Own.IsOwnId(data.id) then ns.Own.Delete(data.id) end
  end,
  timeout = 0, whileDead = true, hideOnEscape = true,
}

function L:Tell(id, opts)
  if not id or not ns.Library[id] then return end
  local state = ns.Player:State()
  if id == state.storyId then
    -- Tell means live, also for the story being rehearsed.
    ns.Player.StopRehearsal()
    -- A finished story starts over, as it does when another one is loaded.
    if ns.Player:State().finished and not (opts and opts.rehearse) then return self:DoTell(id) end
    if opts and opts.rehearse then ns.Player.StartRehearsal() end
    frame:Hide()
    ns.UI:Show()
  elseif ns.Player:IsMidStory() then
    self:OfferSwitch(id, opts)
  else
    self:DoTell(id, opts)
  end
end

-- Asks before leaving the story in progress for story `id` (shared with Import save).
function L:OfferSwitch(id, opts)
  local pos, title = ns.Player:LivePosition()
  StaticPopup_Show("LMTYAS_SWITCH", Copy.switchConfirm:format(pos, sanitize(title)), nil,
    { id = id, rehearse = opts and opts.rehearse })
end

function L:Edit(id)
  if id and ns.Own.IsOwnId(id) and ns.Own.Get(id) then ns.Import:Open(id) end
end

function L:Delete(id)
  local record = id and ns.Own.IsOwnId(id) and ns.Own.Get(id)
  if not record then return end
  StaticPopup_Show("LMTYAS_DELETE", Copy.deleteConfirm:format(sanitize(record.title)), nil, { id = id })
end

-- Copies a bundled story into the teller's own stories (in their voice) and opens it for editing.
function L:Duplicate(id)
  if not id or not ns.Library[id] or ns.Own.IsOwnId(id) then return end
  local ok, res = ns.Own.Duplicate(id, ns.Voice.Context())
  if not ok then
    ns.Print(Copy.duplicateFailed:format(sanitize(type(res) == "table" and res[1] or "")))
    return
  end
  self.selectedId = res
  self:Refresh()
  ns.Import:Open(res, { copy = true })
end

-- Shows the background sheet beside the Library; never loads the story.
function L:ShowBackground(id)
  if not id or not ns.Library[id] then return end
  ns.Sheet.ShowFor(id, frame)
end

L.backgroundButton:SetScript("OnClick", function() L:ShowBackground(L.selectedId) end)
frame:HookScript("OnHide", function() ns.Sheet.HideViewer() end)
L.pickButton:SetScript("OnClick", function() L:PickForMe() end)
L.clearButton:SetScript("OnClick", function() L:ClearFilters() end)
L.tellButton:SetScript("OnClick", function() L:Tell(L.selectedId) end)

-- Tooltips: disabled actions say why and what to do (D-16). Reasons are read at hover time.
local function selectionInfo()
  local id = L.selectedId
  local registered = id ~= nil and ns.Library[id] ~= nil
  local own = id ~= nil and ns.Own.IsOwnId(id) and ns.Own.Get(id) ~= nil
  local broken = false
  for _, e in ipairs(L.filteredEntries or {}) do
    if e.id == id and e.broken then broken = true break end
  end
  return id, registered, own, broken
end

-- The More menu: marks first, then what works on the story or the whole collection. Each item says why when it is grey. It acts on the story it was opened for.
function L:FillMore(root)
  local id, registered, own, broken = selectionInfo()
  local bundled = registered and not own
  local ownReason = not id and Copy.tipSelectAny or nil
  local function add(label, enabled, body, run)
    local item = root:CreateButton(label, function() run(L, id) end)
    item:SetEnabled(enabled)
    item:SetTooltip(function(tooltip)
      tooltip:AddLine(label, 1, 0.82, 0)
      tooltip:AddLine(body, 1, 1, 1, true)
    end)
  end
  local listed = id ~= nil and ns.Lists.PlaceInTonight(id) ~= nil
  add(listed and Copy.removeTonight or Copy.addTonight, id ~= nil,
    ownReason or (listed and Copy.tipRemoveTonight or Copy.tipAddTonight),
    function() (listed and ns.Lists.RemoveTonight or ns.Lists.AddTonight)(id) end)
  local favourite = id ~= nil and ns.Lists.IsFavourite(id)
  add(favourite and Copy.removeFavourite or Copy.markFavourite, id ~= nil,
    ownReason or (favourite and Copy.tipIsFavourite or Copy.tipMarkFavourite),
    function() ns.Lists.ToggleFavourite(id) end)
  local duplicateBody = Copy.tipDuplicateBody
  if own then
    duplicateBody = Copy.tipDuplicateOwn
  elseif broken then
    duplicateBody = Copy.tipDuplicateBroken
  end
  add(Copy.tipEditLibTitle, own, ownReason or (own and Copy.tipEditTextBody or Copy.tipEditBundled), L.Edit)
  add(Copy.tipDuplicateTitle, bundled and not broken, ownReason or duplicateBody, L.Duplicate)
  add(Copy.copyAsText, own, ownReason or (own and Copy.tipCopyAsText or Copy.tipCopyBundled),
    function() ns.CopyText:ShowStory(id) end)
  local any = ns.DB.stories ~= nil and #ns.Own.List() > 0 -- the menu is also built once at load
  add(Copy.copyAll, any, any and Copy.tipCopyAll or Copy.tipCopyNone, function() ns.CopyText:ShowAll() end)
  add(Copy.tipDeleteTitle, own, ownReason or (own and Copy.tipDeleteBody or Copy.tipDeleteBundled), L.Delete)
end

L.moreButton:SetupMenu(function(_, root) L:FillMore(root) end)

local function tip(button, titleKey, bodyFn)
  ns.Style.Tooltip(button, function() return Copy[titleKey] end, bodyFn)
end

tip(L.filterButton, "tipFilterTitle", function() return Copy.tipFilterBody end)
tip(L.pickButton, "tipPickTitle", function()
  if L.pickButton:IsEnabled() then return Copy.tipPickBody end
  return Copy.tipPickNone
end)
tip(L.clearButton, "tipClearTitle", function() return Copy.tipClearBody end)
tip(L.importButton, "tipImportTitle", function() return Copy.tipImportBody end)
ns.Style.Tooltip(L.tellingAsHit, function() return Copy.tipTellingAsTitle end,
  function() return Copy.tipTellingAsBody end)
tip(L.tellButton, "tipTellTitle", function()
  local _, registered, _, broken = selectionInfo()
  if broken then return Copy.tipTellBroken end
  if not registered then return Copy.tipTellNone end
  return Copy.tipTellBody
end)
tip(L.moreButton, "tipMoreTitle", function() return Copy.tipMoreBody end)
tip(L.backgroundButton, "tipBackgroundTitle", function()
  local _, registered, _, broken = selectionInfo()
  if broken then return Copy.tipBackgroundBroken end
  if not registered then return Copy.tipSelectAny end
  return Copy.tipBackgroundBody
end)

local function onChanged()
  if frame:IsShown() then L:Refresh() end
end
ns.Events:On("LIBRARY_CHANGED", onChanged)
ns.Events:On("CURSOR_CHANGED", onChanged)
ns.Events:On("LISTS_CHANGED", onChanged)

-- The zone group follows the teller (04.6 D-14). A closed Library reads the zone when it opens.
local function onZone()
  if frame:IsShown() and GetZoneText() ~= L.zone then L:Refresh() end
end
for _, event in ipairs({ "ZONE_CHANGED", "ZONE_CHANGED_INDOORS", "ZONE_CHANGED_NEW_AREA" }) do
  ns.RegisterEvent(event, onZone)
end

ns.SlashHandlers.library = function() L:Toggle() end
