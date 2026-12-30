local _, ns = ...
local Copy = ns.Copy

-- Story Library window: tabs, a list on the left and the chosen story as a page on the right.
-- Pure navigation and data management: nothing here ever sends chat.
local L = {}
ns.LibraryUI = L

local Style = ns.Style
local GOLD, WHITE, RED = NORMAL_FONT_COLOR, HIGHLIGHT_FONT_COLOR, RED_FONT_COLOR
local DOT = " \194\183 "
local SHELF_H, HINT_H, STORY_H = 30, 48, 40
local TABS_H = 30
local LIST_Y = 42 -- the list starts here, under the search
local VIEWS_H = 24 -- the row that says how the shelves are sorted
local INSET = 14 -- text in the left pane starts here, under the window title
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

local function sanitize(s)
  return ns.Story.Sanitize(tostring(s or ""))
end
local capitalise = ns.Util.Capitalise

local function textButton(parent, text)
  return Style.TextButton(parent, "secondary", text)
end

local function newText(parent, font, color)
  return Style.Text(parent, font, { color = color })
end

-- Title bar ----------------------------------------------------------------------
L.pickButton = textButton(frame, Copy.pickForMe)
L.pickButton:SetPoint("RIGHT", frame.CloseButton, "LEFT", -4, 0)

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
  L.tabs[keys[1]]:SetPoint("TOPLEFT", frame, "TOPLEFT", INSET, -Style.BAR_H - 1)
  local rule = Style.Rule(frame)
  rule:SetPoint("TOPLEFT", frame, "TOPLEFT", 1, -Style.BAR_H - 1 - TABS_H)
  rule:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -1, -Style.BAR_H - 1 - TABS_H)
end

-- Two panes ----------------------------------------------------------------------
L.left = CreateFrame("Frame", nil, frame)
L.left:SetPoint("TOPLEFT", frame, "TOPLEFT", 1, -Style.BAR_H - 2 - TABS_H)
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
L.clearButton = textButton(L.left, Copy.clearLabel)
L.clearButton:SetPoint("RIGHT", L.filterButton, "LEFT", 0, 0)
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
  L:Refresh(true)
end)

-- How the stories are put on shelves. Only All has them: the other tabs are short lists.
L.views = CreateFrame("Frame", nil, L.left)
L.views:SetPoint("TOPLEFT", L.left, "TOPLEFT", INSET, 4 - LIST_Y)
L.views:SetPoint("TOPRIGHT", L.left, "TOPRIGHT", 0, 4 - LIST_Y)
L.views:SetHeight(VIEWS_H)
L.viewTabs = tabRow(L.views, ns.Shelves.VIEWS, VIEWS_H, 14, Copy.shelfViews, Copy.tipShelfViews, function(by)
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
L.tellingAsText = newText(L.tellingAsHit, Style.fonts.small, Style.DIM_COLOR)
L.tellingAsText:SetAllPoints(L.tellingAsHit)
L.tellingAsText:SetWordWrap(false)
L.tellingAsHit:SetScript("OnMouseUp", function() ns.Main.Open("settings") end)

-- Under the hint on an empty Yours tab.
L.emptyImport = Style.TextButton(L.left, "normal", Copy.importStory,
  { height = 24, onClick = function() ns.Import:Open() end })
L.emptyImport:SetPoint("TOPLEFT", L.list, "TOPLEFT", INSET - 1, -36)
L.emptyImport:SetFrameLevel(L.list:GetFrameLevel() + 20)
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

-- Reads the chosen tab: what matches the search and the filters, on its shelves.
function L:ReadTab()
  local ctx = ns.Voice.Context()
  self.zone = GetZoneText()
  ctx.zone = self.zone
  if not ns.Lists.AnyHidden() then self.state.hidden = false end
  local entries = ns.Catalog.Entries(ctx, self.state.hidden)
  -- totals: the stories on each tab. counts: those that match the search and the filters.
  self.totals, self.counts = {}, {}
  local tab, filtered = self.state.tab, nil
  for _, t in ipairs(ns.Catalog.TABS) do
    local all = ns.Catalog.InTab(entries, t.key, ctx)
    local match = ns.Catalog.Filter(all, self.state, ctx)
    self.totals[t.key], self.counts[t.key] = #all, #match
    if t.key == tab then filtered = match end
  end
  self.filteredEntries = filtered
  self.groups = tab == "all" and ns.Shelves.Group(filtered, ns.Shelves.By())
    or { { items = ns.Catalog.Sort(filtered, tab) } }
end

-- Every listed story in order, also those on closed shelves: run(entry, shelf key or nil). Stops at
-- the first true.
local function eachStory(run)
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

-- Rows ---------------------------------------------------------------------------
-- The line the teller stands on, as the prompter counts it, or nil when the story has not begun.
local function placeText(e)
  local place = e.position
  if not place or place.pos <= 0 then return nil end
  return Copy.progressFmt:format(place.finished and place.pos or place.pos + 1)
end

-- The line under the title: where and in what mood, and how far a started telling has come.
local function lineOf(e)
  if e.broken then return Copy.brokenTag .. ": " .. sanitize(e.broken) end
  local parts = { e.hidden and Copy.hiddenTag or nil }
  if e.zone1 and e.zone1 ~= "" then parts[#parts + 1] = sanitize(e.zone1) end
  if e.tone and e.tone ~= "" then parts[#parts + 1] = capitalise(sanitize(e.tone)) end
  parts[#parts + 1] = placeText(e)
  if #parts == 0 and e.starter then return Copy.startHere end
  return table.concat(parts, DOT)
end

-- Small buttons at the right end of the row under the pointer, in place of the minutes. A set star
-- always shows. They act on the row's own story and never select or open it.
local GLYPH_GAP = 3

local function onTonight() return L.state.tab == "tonight" end

local function buildControls(row)
  row.Star = Style.GlyphButton(row, "star")
  row.Star:SetScript("OnClick", function() ns.Lists.ToggleFavourite(row.storyId) end)
  Style.Tooltip(row.Star, function() return row.Star.on and Copy.isFavourite or Copy.markFavourite end,
    function() return row.Star.on and Copy.tipIsFavourite or Copy.tipMarkFavourite end)
  local function add(key, kind, fits, title, body, run)
    local b = Style.GlyphButton(row, kind)
    b.fits = fits
    b:SetScript("OnClick", function() run(row.storyId) end)
    Style.Tooltip(b, title, body)
    row[key] = b
  end
  local function listed(e) return e.tonight ~= nil end
  local function ordered(e) return e.tonight ~= nil and onTonight() end
  add("Add", "plus", function(e) return e.tonight == nil end, Copy.addTonight, Copy.tipAddTonight, ns.Lists.AddTonight)
  add("Remove", "minus", listed, Copy.removeTonight, Copy.tipRemoveTonight, ns.Lists.RemoveTonight)
  add("Down", "down", ordered, Copy.moveDown, nil, function(id) ns.Lists.MoveTonight(id, 1) end)
  add("Up", "up", ordered, Copy.moveUp, nil, function(id) ns.Lists.MoveTonight(id, -1) end)
  row.controls = { row.Star, row.Add, row.Remove, row.Down, row.Up } -- from the right
end

-- On Tonight the chosen row keeps its buttons: its page has none for the order.
local function showsControls(row)
  local id = row.entry.id
  return id ~= nil and (row.over or (onTonight() and id == L.selectedId))
end

local function placeControls(row)
  local e = row.entry
  local hot = showsControls(row)
  row.Minutes:SetShown(not hot)
  local x = -6
  if not hot then x = x - 6 - math.ceil(row.Minutes:GetStringWidth()) end
  for _, b in ipairs(row.controls) do
    local on = hot and (not b.fits or b.fits(e)) or (b == row.Star and e.favourite == true)
    b:SetShown(on)
    if on then
      b:ClearAllPoints()
      b:SetPoint("RIGHT", row, "RIGHT", x, 0)
      x = x - Style.GLYPH - GLYPH_GAP
    end
  end
  -- A title with no line under it stands in the middle.
  local top = e.shelf and -8 or (e.id and row.line == "") and -13 or -6
  row.Text:ClearAllPoints()
  row.Text:SetPoint("TOPLEFT", row, "TOPLEFT", row.textX, top)
  row.Text:SetPoint("TOPRIGHT", row, "TOPRIGHT", x - 2, top)
end

-- What stands before the title: on Tonight the number or a tick, on a shelf the sign that it is open.
-- Stories on a shelf stand in under its name.
local MARK_W = 22

-- A heading that opens and closes its shelf when it is pressed.
local function folds(e) return e.shelf ~= nil and not e.fixed end

-- The story's place in Tonight, or a tick when it was told. Returns whether it has either.
local function placeNumber(row, e)
  local number = e.tonight ~= nil and onTonight()
  local told = e.told == true and onTonight()
  row.Tick:SetShown(told)
  row.Number:SetText(number and not told and e.tonight .. "." or "")
  row.Up:SetEnabled((e.tonight or 1) > 1)
  row.Down:SetEnabled((e.tonight or 0) < #ns.Lists.Tonight())
  return number or told
end

local function placeMarks(row, e)
  row.Open:SetShown(folds(e) and e.open)
  row.Closed:SetShown(folds(e) and not e.open)
  local marked = placeNumber(row, e) or e.shelf ~= nil or (e.id ~= nil and L.groups[1].key ~= nil)
  row.textX = marked and INSET - 1 + MARK_W or INSET - 1
  local alpha = (row.Tick:IsShown() or e.hidden) and 0.5 or 1
  row.Text:SetAlpha(alpha)
  row.Line2:SetAlpha(alpha)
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

local function buildRow(row)
  row.Text = newText(row, Style.fonts.item)
  row.Line2 = newText(row, Style.fonts.small)
  row.Line2:SetPoint("TOPLEFT", row.Text, "BOTTOMLEFT", 0, -2)
  row.Line2:SetPoint("TOPRIGHT", row.Text, "BOTTOMRIGHT", 0, -2)
  row.Line2:SetWordWrap(false)
  row.Minutes = newText(row, Style.fonts.small, Style.DIM_COLOR)
  row.Minutes:SetPoint("RIGHT", row, "RIGHT", -8, 0)
  row.Number = newText(row, Style.fonts.small, Style.DIM_COLOR)
  row.Number:SetPoint("LEFT", row, "LEFT", INSET - 1, 0)
  for key, kind in pairs({ Tick = "tick", Open = "down", Closed = "right" }) do
    local mark = CreateFrame("Frame", nil, row)
    mark:SetSize(Style.GLYPH, Style.GLYPH)
    mark:SetPoint("LEFT", row, "LEFT", INSET - 5, 0)
    Style.Glyph(mark, kind)
    row[key] = mark
  end
  row.Highlight = Style.Glow(row)
  row.Wash = Style.HoverWash(row)
  row:RegisterForClicks("LeftButtonUp")
  row:SetScript("OnClick", function(self)
    if self.entry.shelf then
      L:ToggleShelf(self.entry)
    elseif self.storyId then
      L.selectedId = self.storyId
      L.list:ReinitializeFrames()
      L:UpdateButtons()
    end
  end)
  row:SetScript("OnDoubleClick", function(self)
    if self.entry.shelf then
      L:ToggleShelf(self.entry) -- the second of two quick clicks
    elseif self.storyId then
      L:Tell(self.storyId)
    end
  end)
  buildControls(row)
  watchPointer(row)
end

local function titleColor(e, chosen)
  if e.broken then return RED end
  if chosen or e.chosen then return GOLD end
  return e.id and WHITE or Style.MUTED_COLOR
end

L.view:SetElementInitializer("Button", function(row, e)
  if not row.lmtyasInit then
    row.lmtyasInit = true
    buildRow(row)
  end
  row.entry = e
  row.storyId = e.id
  row.over = row:IsMouseOver() == true
  row.Star:SetOn(e.favourite == true)
  row.Minutes:SetText(e.id and ns.Catalog.MinutesText(e) or e.count or "")
  row.line = e.id and lineOf(e) or ""
  placeMarks(row, e)
  placeControls(row)
  row.Wash:SetAlpha((e.id or folds(e)) and 1 or 0)
  row.Text:SetFontObject(e.hint and Style.fonts.small or Style.fonts.item)
  row.Text:SetWordWrap(e.hint ~= nil)
  row.Text:SetText(e.hint or e.name or sanitize(e.title))
  row.Line2:SetText(row.line)
  local chosen = e.id ~= nil and e.id == L.selectedId
  row.Highlight:SetShown(chosen)
  ns.Util.SetColor(row.Text, titleColor(e, chosen))
end)

L.view:SetElementExtentCalculator(function(_, e)
  if e.shelf then return SHELF_H end
  if e.hint then return HINT_H end
  return STORY_H
end)

-- The page -------------------------------------------------------
local page = L.page
local function pageText(font, colour)
  local fs = newText(page, font, colour)
  fs:SetWordWrap(true)
  return fs
end
-- Puts a full-width text or line under the one above it.
local function under(region, above, gap)
  region:ClearAllPoints()
  region:SetPoint("TOPLEFT", above, "BOTTOMLEFT", 0, -gap)
  region:SetPoint("TOPRIGHT", above, "BOTTOMRIGHT", 0, -gap)
end

page.Title = pageText(Style.fonts.heading)
page.Title:SetPoint("TOPLEFT", page, "TOPLEFT", 0, 0)
page.Title:SetPoint("TOPRIGHT", page, "TOPRIGHT", 0, 0)
page.Title:SetMaxLines(3)
page.Length = pageText(Style.fonts.small)
under(page.Length, page.Title, 6)
local SUMMARY_LINES = 6
page.Summary = pageText("GameFontHighlight")
page.Summary:SetSpacing(4)
page.Summary:SetMaxLines(SUMMARY_LINES)
under(page.Summary, page.Length, 12)
page.Rule = Style.Rule(page)

local FACT_X = 58
page.facts = {}
for i, key in ipairs({ "where", "mood", "side", "suits", "place", "sources" }) do
  local names = {
    where = Copy.factWhere, mood = Copy.factMood, side = Copy.factSide, suits = Copy.detailSuits,
    place = Copy.factPlace, sources = Copy.factSources,
  }
  local value = pageText(Style.fonts.small, WHITE)
  value:SetMaxLines(2)
  value.Name = pageText(Style.fonts.small, Style.DIM_COLOR)
  value.Name:SetPoint("TOPLEFT", value, "TOPLEFT", -FACT_X, 0)
  value.Name:SetText(names[key])
  value.key = key
  page.facts[i] = value
  page.facts[key] = value
end

-- With an outline, so that they look like something to click. They stand close: a narrow page has
-- room for all three.
local PAGE_BUTTON = { height = 22, pad = 16 }
local PAGE_GAP = 6
L.tonightButton = Style.TextButton(page, "normal", Copy.linkAddTonight, PAGE_BUTTON)
L.tonightButton:SetScript("OnClick", function()
  local id = L.selectedId
  if ns.Lists.PlaceInTonight(id) then ns.Lists.RemoveTonight(id) else ns.Lists.AddTonight(id) end
end)
L.favouriteButton = Style.TextButton(page, "normal", Copy.isFavourite, PAGE_BUTTON)
L.favouriteButton:SetPoint("LEFT", L.tonightButton, "RIGHT", PAGE_GAP, 0)
L.favouriteButton:SetWidth(L.favouriteButton:GetWidth() + 16)
L.favouriteButton:GetFontString():ClearAllPoints()
L.favouriteButton:GetFontString():SetPoint("LEFT", L.favouriteButton, "LEFT", 22, 0)
L.favouriteButton.Icon = L.favouriteButton:CreateTexture(nil, "ARTWORK")
L.favouriteButton.Icon:SetSize(13, 13)
L.favouriteButton.Icon:SetPoint("LEFT", L.favouriteButton, "LEFT", 6, 0)
L.favouriteButton:SetScript("OnClick", function() ns.Lists.ToggleFavourite(L.selectedId) end)
L.backgroundButton = Style.TextButton(page, "normal", Copy.backgroundLabel, PAGE_BUTTON)
L.backgroundButton:SetPoint("LEFT", L.favouriteButton, "RIGHT", PAGE_GAP, 0)

L.tellButton = Style.TextButton(page, "primary", Copy.tellLabel, { height = 28, width = 96 })
L.tellButton:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", 0, 0)

-- Edit text, Duplicate and Copy. Always enabled, so the reasons can be read.
L.moreButton = Style.MenuButton(page, "normal", true)
L.moreButton:SetHeight(28)
L.moreButton:SetText(Copy.moreLabel)
Style.FitButton(L.moreButton)
L.moreButton:SetPoint("BOTTOMLEFT", page, "BOTTOMLEFT", 0, 0)

-- Delete for the teller's own story, Hide or Show again for a bundled one.
L.removeButton = Style.TextButton(page, "normal", Copy.deleteLabel, { height = 28 })
L.removeButton:SetPoint("LEFT", L.moreButton, "RIGHT", PAGE_GAP, 0)
L.removeButton:SetScript("OnClick", function() L:Remove(L.selectedId) end)

local function removeLabel(id)
  if ns.Own.IsOwnId(id) then return Copy.deleteLabel, Copy.tipDeleteBody end
  if ns.Lists.IsHidden(id) then return Copy.unhideLabel, Copy.tipUnhideBody end
  return Copy.hideLabel, Copy.tipHideBody
end

local function joined(list)
  local out = {}
  for _, v in ipairs(list or {}) do out[#out + 1] = sanitize(v) end
  return table.concat(out, ", ")
end

function L:Selected()
  for _, e in ipairs(self.filteredEntries or {}) do
    if e.id == self.selectedId then return e end
  end
end

-- What the page says about a story. A fact that is not known is left out.
local function factsOf(e)
  if e.broken then return {} end
  local mood = joined(e.tags)
  if e.tone then mood = capitalise(sanitize(e.tone)) .. (mood ~= "" and ", " .. mood or "") end
  return {
    where = joined(e.zones),
    mood = mood,
    side = e.faction and sanitize(e.faction) or "",
    suits = e.explicitSuits and ns.Voice.FormatSuits(e.suits) or Copy.anyone,
    place = placeText(e) or "",
    sources = e.sources > 0 and tostring(e.sources) or "",
  }
end

-- A story with much of everything gets fewer lines of summary, so that the links stay above Tell.
function L:FitPage()
  for lines = SUMMARY_LINES, 1, -1 do
    page.Summary:SetMaxLines(lines)
    local bottom, top = self.tonightButton:GetBottom(), self.tellButton:GetTop()
    if not bottom or not top or bottom >= top then return end
  end
end
frame:HookScript("OnSizeChanged", function() L:FitPage() end)

-- The line under the title and the summary; e nil when no story is chosen.
local function pageTexts(e)
  if not e then return "", Copy.detailEmpty end
  if e.broken then return "", Copy.brokenTag .. ": " .. sanitize(e.broken) end
  local length = ns.Catalog.LengthText(e)
  if e.stats and e.stats.branching then length = length .. DOT .. Copy.branchTag end
  if e.author then length = length .. DOT .. Copy.byFmt:format(sanitize(e.author)) end
  return length, e.summary and sanitize(e.summary) or ""
end

local function summaryColor(e)
  if not e then return Style.MUTED_COLOR end
  return e.broken and RED or WHITE
end

-- Puts the known facts under the line. Returns the last thing placed.
local function placeFacts(facts)
  page.Rule:SetShown(next(facts) ~= nil)
  local above, gap = page.Rule, 12
  for _, value in ipairs(page.facts) do
    local text = facts[value.key] or ""
    value:SetShown(text ~= "")
    value.Name:SetShown(text ~= "")
    value:SetText(text)
    if text ~= "" then
      under(value, above, gap)
      value:SetPoint("TOPLEFT", above, "BOTTOMLEFT", above == page.Rule and FACT_X or 0, -gap)
      above, gap = value, 6
    end
  end
  return above
end

function L:PlacePageButtons(e, above)
  for _, b in ipairs({ self.tonightButton, self.favouriteButton, self.backgroundButton, self.removeButton }) do
    b:SetShown(e ~= nil)
  end
  if not e then return end
  self.removeButton:SetText((removeLabel(e.id)))
  Style.FitButton(self.removeButton)
  self.tonightButton:ClearAllPoints()
  self.tonightButton:SetPoint("TOPLEFT", above, "BOTTOMLEFT", above == page.Rule and 0 or -FACT_X, -14)
  self.tonightButton:SetText(e.tonight and Copy.linkRemoveTonight or Copy.linkAddTonight)
  Style.FitButton(self.tonightButton, 0, PAGE_BUTTON.pad)
  Style.StarIcon(self.favouriteButton.Icon, e.favourite)
  self:FitPage()
end

function L:UpdateDetail()
  local e = self:Selected()
  local length, summary = pageTexts(e)
  page.Title:SetText(e and sanitize(e.title) or "")
  page.Length:SetText(length)
  page.Summary:SetText(summary)
  ns.Util.SetColor(page.Summary, summaryColor(e))
  under(page.Rule, summary ~= "" and page.Summary or page.Length, 12)
  self:PlacePageButtons(e, placeFacts(e and factsOf(e) or {}))
end

-- Has the teller begun this story, live or in rehearsal, and not finished it? Then Tell reads Continue.
function L.Continues(id)
  if not id or not ns.Library[id] then return false end
  local state = ns.Player:State()
  if state.rehearsing and state.storyId == id then return not state.finished end
  local place = ns.Player:PositionOf(id)
  return place ~= nil and place.pos > 0 and not place.finished
end

function L:UpdateButtons()
  local id = self.selectedId
  local registered = id ~= nil and ns.Library[id] ~= nil
  local canPick = false
  for _, e in ipairs(self.filteredEntries or {}) do
    if ns.Catalog.Pickable(e) then canPick = true break end
  end
  self.pickButton:SetEnabled(canPick)
  self.tellButton:SetEnabled(registered)
  self.tellButton:SetText(L.Continues(id) and Copy.continueLabel or Copy.tellLabel)
  local e = self:Selected()
  local broken = e ~= nil and e.broken ~= nil
  self.backgroundButton:SetEnabled(registered and not broken)
  self:UpdateDetail()
  -- An open background viewer follows the selection (re-render, not toggle).
  if ns.Sheet.viewerId and ns.Sheet.viewerId ~= id then
    if registered and not broken then ns.Sheet.ShowFor(id, frame) else ns.Sheet.HideViewer() end
  end
end

-- The page always shows a story of the list: the chosen one, else the one in the prompter, else the
-- first. Returns the shelf it stands on.
local function keepSelection()
  local wanted, loaded = L.selectedId, ns.Player:State().storyId
  local id, shelf, rank = nil, nil, 0
  eachStory(function(e, key)
    local r = e.id == wanted and 3 or e.id == loaded and 2 or 1
    if r > rank then id, shelf, rank = e.id, key, r end
    return r == 3
  end)
  L.selectedId = id
  return shelf
end

-- fromTop: the teller changed what is listed, and the shelf of the story on the page opens. Otherwise
-- the list stays where it was scrolled, and a closed shelf with that story has its name in gold.
function L:Refresh(fromTop)
  self:ReadTab()
  local shelf = keepSelection()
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

-- Loads the story with its saved position and shows the prompter. The Library closes, because at
-- its default position it covers the prompter and its Send button.
-- opts.rehearse: start in rehearsal instead of live. Loading ends any rehearsal in progress.
function L:DoTell(id, opts)
  if not id or not ns.Library[id] then return end
  ns.Player:Load(id, { resume = true })
  if opts and opts.rehearse then ns.Player:StartRehearsal() end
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
    -- Back to the rehearsal: a rehearsal becomes public only through End rehearsal, or when it is done.
    if state.rehearsing and not state.finished and not (opts and opts.rehearse) then
      frame:Hide()
      ns.UI:Show()
      return
    end
    ns.Player:StopRehearsal()
    -- A finished story starts over, as it does when another one is loaded.
    if ns.Player:State().finished and not (opts and opts.rehearse) then return self:DoTell(id) end
    if opts and opts.rehearse then ns.Player:StartRehearsal() end
    frame:Hide()
    ns.UI:Show()
  elseif ns.Player:IsMidStory() then
    self:OfferSwitch(id, opts)
  else
    self:DoTell(id, opts)
  end
end

-- Asks before leaving the story in progress for story `id`.
function L:OfferSwitch(id, opts)
  local pos, title = ns.Player:LivePosition()
  ns.Util.Ask("LMTYAS_SWITCH", Copy.switchConfirm:format(pos, sanitize(title)), nil,
    { id = id, rehearse = opts and opts.rehearse })
end

-- place: the line to stand at, from Player:Place.
function L:Edit(id, place)
  if id and ns.Own.IsOwnId(id) and ns.Own.Get(id) then ns.Import:Open(id, { place = place }) end
end

function L:Delete(id)
  local record = id and ns.Own.IsOwnId(id) and ns.Own.Get(id)
  if not record then return end
  ns.Util.Ask("LMTYAS_DELETE", Copy.deleteConfirm:format(sanitize(record.title)), nil, { id = id })
end

-- The story below `id` on its shelf, or the one above when it is the last there. Next to look are the
-- shelves around it.
local function neighbour(id)
  local near, nearShelf, shelf, found
  eachStory(function(e, key)
    if e.id == id then
      found, shelf = true, key
      return
    end
    if found and near and nearShelf == shelf and key ~= shelf then return true end
    near, nearShelf = e.id, key
    return found
  end)
  return near
end

-- What the button beside More does: deletes an own story, hides a bundled one or shows it again.
function L:Remove(id)
  if not id then return end
  if ns.Own.IsOwnId(id) then return self:Delete(id) end
  local e = self:Selected()
  local hide = not ns.Lists.IsHidden(id)
  if hide and not self.state.hidden then self.selectedId = neighbour(id) end
  ns.Lists.ToggleHidden(id)
  if hide and e then ns.Print(Copy.hidStoryFmt:format(sanitize(e.title))) end
end

-- Copies a bundled story into the teller's own stories (in their voice) and opens it for editing.
function L:Duplicate(id, place)
  if not id or not ns.Library[id] or ns.Own.IsOwnId(id) then return end
  local ok, res = ns.Own.Duplicate(id, ns.Voice.Context())
  if not ok then
    ns.Print(Copy.duplicateFailed:format(sanitize(type(res) == "table" and res[1] or "")))
    return
  end
  self:Select(res)
  ns.Import:Open(res, { copy = true, place = place })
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

-- Tooltips: disabled actions say why and what to do. Reasons are read at hover time.
local function selectionInfo()
  local id = L.selectedId
  local registered = id ~= nil and ns.Library[id] ~= nil
  local own = id ~= nil and ns.Own.IsOwnId(id) and ns.Own.Get(id) ~= nil
  local e = L:Selected()
  return id, registered, own, e ~= nil and e.broken ~= nil
end

-- The items that put a mark on the story. none: why they are grey when no story is chosen.
local function addMarks(add, id, none)
  local listed = id ~= nil and ns.Lists.PlaceInTonight(id) ~= nil
  add(listed and Copy.removeTonight or Copy.addTonight, id ~= nil,
    none or (listed and Copy.tipRemoveTonight or Copy.tipAddTonight),
    function() (listed and ns.Lists.RemoveTonight or ns.Lists.AddTonight)(id) end)
  local favourite = id ~= nil and ns.Lists.IsFavourite(id)
  add(favourite and Copy.removeFavourite or Copy.markFavourite, id ~= nil,
    none or (favourite and Copy.tipIsFavourite or Copy.tipMarkFavourite),
    function() ns.Lists.ToggleFavourite(id) end)
end

local function duplicateTip(own, broken)
  if own then return Copy.tipDuplicateOwn end
  return broken and Copy.tipDuplicateBroken or Copy.tipDuplicateBody
end

-- The More menu: marks first, then what works on the story or the whole collection. Each item says
-- why when it is grey. It acts on the story it was opened for.
function L:FillMore(root)
  local id, registered, own, broken = selectionInfo()
  local none = not id and Copy.tipSelectAny or nil
  local function add(label, enabled, body, run)
    local item = root:CreateButton(label, function() run(L, id) end)
    item:SetEnabled(enabled)
    item:SetTooltip(function(tooltip)
      Style.TooltipLines(tooltip, label, body)
    end)
  end
  addMarks(add, id, none)
  add(Copy.tipEditLibTitle, own, none or (own and Copy.tipEditTextBody or Copy.tipEditBundled), L.Edit)
  add(Copy.tipDuplicateTitle, registered and not own and not broken, none or duplicateTip(own, broken), L.Duplicate)
  add(Copy.copyAsText, own, none or (own and Copy.tipCopyAsText or Copy.tipCopyBundled),
    function() ns.CopyText:ShowStory(id) end)
  local any = ns.DB.stories ~= nil and #ns.Own.List() > 0 -- the menu is also built once at load
  add(Copy.copyAll, any, any and Copy.tipCopyAll or Copy.tipCopyNone, function() ns.CopyText:ShowAll() end)
end

L.moreButton:SetupMenu(function(_, root) L:FillMore(root) end)

local function tip(button, titleKey, bodyFn)
  Style.Tooltip(button, function() return Copy[titleKey] end, bodyFn)
end

tip(L.filterButton, "tipFilterTitle", function() return Copy.tipFilterBody end)
tip(L.pickButton, "tipPickTitle", function()
  if L.pickButton:IsEnabled() then return Copy.tipPickBody end
  return Copy.tipPickNone
end)
tip(L.clearButton, "tipClearTitle", function() return Copy.tipClearBody end)
Style.Tooltip(L.tellingAsHit, function() return Copy.tipTellingAsTitle end,
  function() return Copy.tipTellingAsBody end)
Style.Tooltip(L.tellButton, function()
  return L.Continues(L.selectedId) and Copy.tipContinueTitle or Copy.tipTellTitle
end, function()
  local _, registered, _, broken = selectionInfo()
  if broken then return Copy.tipTellBroken end
  if not registered then return Copy.tipTellNone end
  if not L.Continues(L.selectedId) then return Copy.tipTellBody end
  local state = ns.Player:State()
  if state.rehearsing and state.storyId == L.selectedId then return Copy.tipContinueRehearsal end
  return Copy.tipContinueBody
end)
tip(L.moreButton, "moreLabel", function() return Copy.tipMoreBody end)
Style.Tooltip(L.removeButton, function() return (removeLabel(L.selectedId)) end,
  function() return (select(2, removeLabel(L.selectedId))) end)
tip(L.emptyImport, "tipImportTitle", function() return Copy.tipImportBody end)
Style.Tooltip(L.tonightButton, function()
  return ns.Lists.PlaceInTonight(L.selectedId) and Copy.removeTonight or Copy.addTonight
end, function()
  return ns.Lists.PlaceInTonight(L.selectedId) and Copy.tipRemoveTonight or Copy.tipAddTonight
end)
Style.Tooltip(L.favouriteButton, function()
  return ns.Lists.IsFavourite(L.selectedId) and Copy.isFavourite or Copy.markFavourite
end, function()
  return ns.Lists.IsFavourite(L.selectedId) and Copy.tipIsFavourite or Copy.tipMarkFavourite
end)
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

-- The Nearby tab follows the teller. A closed Library reads the zone when it opens.
local function onZone()
  if frame:IsShown() and GetZoneText() ~= L.zone then L:Refresh() end
end
for _, event in ipairs({ "ZONE_CHANGED", "ZONE_CHANGED_INDOORS", "ZONE_CHANGED_NEW_AREA" }) do
  ns.RegisterEvent(event, onZone)
end

ns.SlashHandlers.library = function() L:Toggle() end
