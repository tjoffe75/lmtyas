local _, ns = ...
local Copy = ns.Copy

-- Story Library window: tabs, a list on the left and the chosen story as a page on the right. This
-- file has the window, the search, the filters and what is listed. LibraryRows.lua draws the list,
-- LibraryPage.lua the page, and LibraryActions.lua does what the buttons say.
local L = {}
ns.LibraryUI = L

local Style = ns.Style
local TABS_H = 30
local LIST_Y = 42 -- the list starts here, under the search
local VIEWS_H = 24 -- the row that says how the shelves are sorted
local INSET = 14 -- text in the left pane starts here, under the window title
L.INSET = INSET
L.DOT = " \194\183 " -- between the facts on one line
local PAGE_PAD = 20
local FOOT_H = 28

local frame = CreateFrame("Frame", "LMTYASLibraryFrame", UIParent)
L.frame = frame
Style.Window(frame, Copy.libraryTitle)
ns.Main.Page("library", frame, function() L:Open() end)

L.selectedId = nil
-- Session-only view state: never written to SavedVariables.
L.state = { tab = "all", q = "", zone = nil, tone = nil, faction = nil, mine = false, hidden = false }
L.lastPickId = nil
L.revealed = nil -- a shelf that is open only because the story on the page stands on it

-- A text from a story, safe to show.
function L.Clean(s)
  return ns.Story.Sanitize(tostring(s or ""))
end
local sanitize = L.Clean
local capitalise = ns.Util.Capitalise

local function textButton(parent, text)
  return Style.TextButton(parent, "secondary", text)
end

function L.NewText(parent, font, color)
  return Style.Text(parent, font, { color = color })
end

-- Title bar ----------------------------------------------------------------------
L.pickButton = textButton(frame, Copy.pickForMe)
L.pickButton:SetPoint("RIGHT", frame.CloseButton, "LEFT", -4, 0)
L.pickButton:SetScript("OnClick", function() L:PickForMe() end)
Style.Tooltip(L.pickButton, Copy.tipPickTitle, function()
  return L.pickButton:IsEnabled() and Copy.tipPickBody or Copy.tipPickNone
end)

-- Tabs ---------------------------------------------------------------------------
-- Tabs side by side, by key. The caller places the first one.
local function tabRow(parent, keys, height, gap, names, tips, onClick)
  local row, before = {}, nil
  for _, key in ipairs(keys) do
    local b = Style.Tab(parent)
    b:SetHeight(height)
    if before then b:SetPoint("LEFT", before, "RIGHT", gap, 0) end
    b:SetScript("OnClick", function() onClick(key) end)
    Style.Tooltip(b, names[key], tips[key])
    row[key], before = b, b
  end
  return row
end

do
  local keys = {}
  for i, t in ipairs(ns.Catalog.TABS) do keys[i] = t.key end
  L.tabs = tabRow(frame, keys, TABS_H, 18, Copy.tabs, Copy.tipTabs, function(key) L:SetTab(key) end)
  L.tabs[keys[1]]:SetPoint("TOPLEFT", frame.Head, "BOTTOMLEFT", INSET, -1)
  local rule = Style.Rule(frame)
  rule:SetPoint("TOPLEFT", frame.Head, "BOTTOMLEFT", 1, -1 - TABS_H)
  rule:SetPoint("TOPRIGHT", frame.Head, "BOTTOMRIGHT", -1, -1 - TABS_H)
end

-- Two panes ----------------------------------------------------------------------
L.left = CreateFrame("Frame", nil, frame)
L.left:SetPoint("TOPLEFT", frame.Head, "BOTTOMLEFT", 1, -2 - TABS_H)
L.left:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 1, 1)
L.page = CreateFrame("Frame", nil, frame)
L.page:SetPoint("TOPLEFT", L.left, "TOPRIGHT", PAGE_PAD, -16)
L.page:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -PAGE_PAD, 14)
do
  local rule = Style.Rule(frame, true)
  rule:SetPoint("TOPLEFT", L.left, "TOPRIGHT", 0, 0)
  rule:SetPoint("BOTTOMLEFT", L.left, "BOTTOMRIGHT", 0, 0)
end

-- The list gets a little less than half, so the page never becomes too narrow to read.
local function layout()
  L.left:SetWidth(math.floor(math.min(frame:GetWidth() * 0.48, 440)))
end
frame:HookScript("OnSizeChanged", layout)
layout()

-- Left pane: search, Filter, Clear (only when there is something to clear), the list, Telling as.
L.filterButton = Style.MenuButton(L.left, "secondary", false)
L.filterButton:SetHeight(22)
L.filterButton:SetText(Copy.filterLabel)
L.filterButton:SetPoint("TOPRIGHT", L.left, "TOPRIGHT", -5, -10)
Style.Tooltip(L.filterButton, Copy.tipFilterTitle, Copy.tipFilterBody)
L.clearButton = textButton(L.left, Copy.clearLabel)
L.clearButton:SetPoint("RIGHT", L.filterButton, "LEFT", 0, 0)
L.clearButton:SetScript("OnClick", function() L:ClearFilters() end)
Style.Tooltip(L.clearButton, Copy.tipClearTitle, Copy.tipClearBody)
L.clearButton:Hide()

L.searchBox = CreateFrame("EditBox", nil, L.left, "SearchBoxTemplate")
L.searchBox:SetHeight(22)
L.searchBox:SetPoint("TOPLEFT", L.left, "TOPLEFT", INSET, -10)
L.searchBox:SetPoint("TOPRIGHT", L.filterButton, "TOPLEFT", -4, 0)
L.searchBox:SetAutoFocus(false)
Style.Input(L.searchBox)
Style.SearchHint(L.searchBox, Copy.searchHint)
-- HookScript keeps the template's own clear-button and hint handling.
L.searchBox:HookScript("OnTextChanged", function(self)
  local q = self:GetText() or ""
  if q == L.state.q then return end -- the client also calls this when nothing was typed
  L.state.q = q
  L:Refresh(true, true)
end)

-- How the stories are put on shelves. Only All has them: the other tabs are short lists.
L.views = CreateFrame("Frame", nil, L.left)
L.views:SetPoint("TOPLEFT", L.left, "TOPLEFT", INSET, 4 - LIST_Y)
L.views:SetPoint("TOPRIGHT", L.left, "TOPRIGHT", 0, 4 - LIST_Y)
L.views:SetHeight(VIEWS_H)
L.viewTabs = tabRow(L.views, ns.Shelves.VIEWS, VIEWS_H, 9, Copy.shelfViews, Copy.tipShelfViews, function(by)
  ns.Shelves.SetBy(by)
  L:Refresh(true)
end)
L.viewTabs[ns.Shelves.VIEWS[1]]:SetPoint("TOPLEFT", L.views, "TOPLEFT", 0, 0)

L.list = CreateFrame("Frame", nil, L.left, "WowScrollBoxList")
L.list:SetPoint("BOTTOMRIGHT", L.left, "BOTTOMRIGHT", -14, FOOT_H)
L.scrollBar = CreateFrame("EventFrame", nil, L.left, "MinimalScrollBar")
L.scrollBar:SetPoint("TOPLEFT", L.list, "TOPRIGHT", 3, 0)
L.scrollBar:SetPoint("BOTTOMLEFT", L.list, "BOTTOMRIGHT", 3, 0)
L.view = CreateScrollBoxListLinearView(0, 0, 0, 0, 0)
ScrollUtil.InitScrollBoxListWithScrollBar(L.list, L.scrollBar, L.view)
Style.ScrollThumb(L.scrollBar)

-- Read-only voice line; the setting lives in Settings.
L.clearListButton = textButton(L.left, Copy.clearList)
L.clearListButton:SetPoint("BOTTOMRIGHT", L.left, "BOTTOMRIGHT", -5, 3)
L.clearListButton:SetScript("OnClick", function() ns.Lists.ClearTonight() end)
Style.Tooltip(L.clearListButton, Copy.clearList, Copy.tipClearList)
L.clearListButton:Hide()
L.tellingAsHit = CreateFrame("Frame", nil, L.left)
L.tellingAsHit:SetPoint("BOTTOMLEFT", L.left, "BOTTOMLEFT", INSET, 4)
L.tellingAsHit:SetPoint("BOTTOMRIGHT", L.clearListButton, "BOTTOMLEFT", -4, 1)
L.tellingAsHit:SetHeight(20)
L.tellingAsText = L.NewText(L.tellingAsHit, Style.fonts.small, Style.DIM_COLOR)
L.tellingAsText:SetAllPoints(L.tellingAsHit)
L.tellingAsText:SetWordWrap(false)
L.tellingAsHit:SetScript("OnMouseUp", function() ns.Main.Open("settings") end)
Style.Tooltip(L.tellingAsHit, Copy.tipTellingAsTitle, Copy.tipTellingAsBody)

-- Under the hint on an empty Yours tab.
L.emptyImport = Style.TextButton(L.left, "normal", Copy.importStory,
  { height = 24, onClick = function() ns.Import:Open() end })
L.emptyImport:SetPoint("TOPLEFT", L.list, "TOPLEFT", INSET - 1, -36)
L.emptyImport:SetFrameLevel(L.list:GetFrameLevel() + 20)
Style.Tooltip(L.emptyImport, Copy.tipImportTitle, Copy.tipImportBody)
L.emptyImport:Hide()

-- The Filter menu ------------------------------------------------------------------
-- Blizzard's SetupMenu generates once at load time. There are no saved stories to read zones from
-- then; the menu is generated again at every opening.
local function zoneValues()
  local out = {}
  if not ns.DB.stories then return out end
  for _, z in ipairs(ns.Catalog.Zones(ns.Catalog.Entries(ns.Voice.Context()))) do
    out[#out + 1] = { z, z }
  end
  return out
end
local function toneValues()
  local out = {}
  for _, t in ipairs(ns.Story.TONES) do out[#out + 1] = { capitalise(t), t } end
  return out
end
local function factionValues()
  local out = {}
  for _, f in ipairs(ns.Story.FACTIONS) do out[#out + 1] = { f, f } end
  return out
end

local function set(field, value)
  L.state[field] = value
  L:Refresh(true)
end

-- A submenu with one choice; its own label says what is chosen now.
local function choices(root, name, field, values)
  local now
  for _, v in ipairs(values) do
    if v[2] == L.state[field] and v[2] ~= nil then now = v[1] end
  end
  local sub = root:CreateButton(now and name .. ": " .. now or name)
  for _, v in ipairs(values) do
    sub:CreateRadio(v[1], function() return L.state[field] == v[2] end, function() set(field, v[2]) end)
  end
end

-- { any label, nil } first and Unspecified last.
local function filterValues(any, values)
  local out = { { any, nil } }
  for _, v in ipairs(values) do out[#out + 1] = v end
  out[#out + 1] = { Copy.unspecified, ns.Catalog.UNSPECIFIED }
  return out
end

L.filterButton:SetupMenu(function(_, root)
  choices(root, Copy.filterZone, "zone", filterValues(Copy.anyZone, zoneValues()))
  choices(root, Copy.filterTone, "tone", filterValues(Copy.anyTone, toneValues()))
  choices(root, Copy.filterFaction, "faction", filterValues(Copy.anyFaction, factionValues()))
  root:CreateCheckbox(Copy.onlyMine, function() return L.state.mine end, function() set("mine", not L.state.mine) end)
  if ns.Lists.AnyHidden() then
    root:CreateCheckbox(Copy.showHidden, function() return L.state.hidden end,
      function() set("hidden", not L.state.hidden) end)
  end
end)

local function filterCount()
  local s = L.state
  local n = 0
  if s.zone ~= nil then n = n + 1 end
  if s.tone ~= nil then n = n + 1 end
  if s.faction ~= nil then n = n + 1 end
  if s.mine then n = n + 1 end
  return n
end

local function searching()
  return (L.state.q or ""):match("%S") ~= nil
end

local function filterActive()
  return searching() or filterCount() > 0
end

function L:UpdateFilterLabel()
  local n = filterCount()
  self.filterButton:SetText(n > 0 and Copy.filterCountFmt:format(n) or Copy.filterLabel)
  Style.FitButton(self.filterButton)
  local active = filterActive()
  self.clearButton:SetShown(active)
  self.searchBox:SetPoint("TOPRIGHT", active and self.clearButton or self.filterButton, "TOPLEFT", -4, 0)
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
  s.q, s.zone, s.tone, s.faction, s.mine = "", nil, nil, nil, false
  self.searchBox:SetText("")
  self:Refresh(true)
end

function L:SetTab(key)
  self.state.tab = key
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
  self:Refresh(true)
  self:ScrollToStory(id)
end

-- What an empty tab says.
local function emptyHint(tab, zone)
  if tab == "nearby" then
    return zone and zone ~= "" and Copy.noNearbyFmt:format(sanitize(zone)) or Copy.noNearby
  elseif tab == "tonight" then
    return Copy.noTonight
  elseif tab == "favourites" then
    return Copy.noFavourites
  elseif tab == "all" then
    return Copy.allHidden
  end
  return Copy.emptyOwn
end

local SAID = "said" -- the last shelf of a search: found only in the words of the story

local function groupsOf(entries, onlySaid, tab)
  local shown, said = {}, {}
  for _, e in ipairs(entries) do table.insert(onlySaid[e.id] and said or shown, e) end
  local groups = tab == "all" and ns.Shelves.Group(shown, ns.Shelves.By())
    or { { items = ns.Catalog.Sort(shown, tab) } }
  if #said > 0 then
    groups[#groups + 1] = { key = SAID, name = Copy.shelfSaid, items = ns.Catalog.Sort(said, tab) }
  end
  return groups
end

-- Reads the chosen tab: what matches the search and the filters, on its shelves.
function L:ReadTab()
  local ctx = ns.Voice.Context()
  self.zone = GetZoneText()
  ctx.zone = self.zone
  if not ns.Lists.AnyHidden() then self.state.hidden = false end
  local entries = ns.Catalog.Entries(ctx, self.state.hidden)
  -- totals: the stories on each tab. counts: those that match the search and the filters.
  self.totals, self.counts = {}, {}
  local tab, filtered, onlySaid = self.state.tab, nil, nil
  for _, t in ipairs(ns.Catalog.TABS) do
    local all = ns.Catalog.InTab(entries, t.key, ctx)
    local match, said = ns.Catalog.Filter(all, self.state, ctx)
    self.totals[t.key], self.counts[t.key] = #all, #match
    if t.key == tab then filtered, onlySaid = match, said end
  end
  self.filteredEntries = filtered
  self.groups = groupsOf(filtered, onlySaid, tab)
end

-- Every listed story in order, also those on closed shelves: run(entry, shelf key or nil). Stops at
-- the first true.
function L.EachStory(run)
  for _, g in ipairs(L.groups) do
    for _, e in ipairs(g.items) do
      if run(e, g.key) then return end
    end
  end
end

-- The rows: shelves with the stories of the open ones, or a hint. A search looks on all shelves, so
-- while there is one they are open and cannot be closed. shelf: the one of the story on the page.
function L:Rows(shelf)
  local tab = self.state.tab
  if #self.filteredEntries == 0 then
    if self.totals[tab] == 0 then return { { hint = emptyHint(tab, self.zone) } } end
    return { { hint = self.counts.all > 0 and Copy.noMatchHereFmt:format(self.counts.all) or Copy.noMatch } }
  end
  local rows, all = {}, searching()
  for _, g in ipairs(self.groups) do
    local open = g.key == nil or all or g.key == self.revealed or ns.Shelves.IsOpen(g.key)
    if g.key then
      rows[#rows + 1] = {
        shelf = g.key, name = g.name, count = #g.items, open = open, fixed = all,
        chosen = g.key == shelf and not open,
      }
    end
    for _, e in ipairs(open and g.items or {}) do rows[#rows + 1] = e end
  end
  return rows
end

function L:ToggleShelf(row)
  if row.fixed then return end
  if row.open and self.revealed == row.shelf then self.revealed = nil end
  ns.Shelves.SetOpen(row.shelf, not row.open)
  self:Refresh()
end

-- The page always shows a story of the list: the chosen one, else the one in the prompter, else the
-- first. typed: the search was just changed, and what it found in a title or on a page goes before any
-- story it found only in the words. Returns the shelf it stands on.
local function keepSelection(typed)
  local wanted, loaded = L.selectedId, ns.Player:State().storyId
  local id, shelf, rank = nil, nil, -math.huge
  L.EachStory(function(e, key)
    local r = e.id == wanted and 3 or e.id == loaded and 2 or 1
    if typed and key == SAID then r = r - 3 end
    if r > rank then id, shelf, rank = e.id, key, r end
    return r == 3
  end)
  L.selectedId = id
  return shelf
end

-- fromTop: the teller changed what is listed, and the shelf of the story on the page opens. Otherwise
-- the list stays where it was scrolled, and a closed shelf with that story has its name in gold.
function L:Refresh(fromTop, typed)
  self:ReadTab()
  local shelf = keepSelection(typed)
  if fromTop then self.revealed = shelf end
  local elements = self:Rows(shelf)
  self.elements = elements
  self.list:SetDataProvider(CreateDataProvider(elements), not fromTop and ScrollBoxConstants.RetainScrollPosition or nil)
  local tab = self.state.tab
  for key, b in pairs(self.tabs) do b:Set(Copy.tabs[key], self.counts[key], key == tab) end
  for key, b in pairs(self.viewTabs) do b:Set(Copy.shelfViews[key], 0, key == ns.Shelves.By()) end
  self.views:SetShown(tab == "all")
  self.list:SetPoint("TOPLEFT", self.left, "TOPLEFT", 1, tab == "all" and -LIST_Y - VIEWS_H or -LIST_Y)
  self.clearListButton:SetShown(tab == "tonight" and self.totals.tonight > 0)
  self.emptyImport:SetShown(tab == "own" and self.totals.own == 0)
  self:UpdateFilterLabel()
  self:UpdateTellingAs()
  self:UpdateButtons()
end

-- Selects a story and brings it into view. The tab and filters change only when they hide it.
function L:Select(id)
  self.selectedId = id
  self:Refresh(true)
  if self.selectedId ~= id then
    self.state.tab = "all"
    self.state.hidden = ns.Lists.IsHidden(id)
    self:ClearFilters()
    self.selectedId = id
    self:Refresh(true)
  end
  self:ScrollToStory(id)
end

function L:Open(id)
  frame:Show()
  frame:Raise() -- it may be open already
  if id then self:Select(id) else self:Refresh(true) end
end

function L:Toggle()
  if frame:IsShown() then frame:Hide() else self:Open() end
end

frame:HookScript("OnHide", function() ns.Sheet.HideViewer() end)

local function onChanged()
  if frame:IsShown() then L:Refresh() end
end
ns.Events:On("LIBRARY_CHANGED", onChanged)
ns.Events:On("CURSOR_CHANGED", onChanged)
ns.Events:On("LISTS_CHANGED", onChanged)

-- The Nearby tab follows the teller. A closed Library reads the zone when it opens.
local function onZone()
  if frame:IsShown() and GetZoneText() ~= L.zone then L:Refresh() end
end
for _, event in ipairs({ "ZONE_CHANGED", "ZONE_CHANGED_INDOORS", "ZONE_CHANGED_NEW_AREA" }) do
  ns.RegisterEvent(event, onZone)
end

ns.SlashHandlers.library = function() L:Toggle() end
