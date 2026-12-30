local _, ns = ...
local Copy = ns.Copy

-- The rows of the Library's list: how a story, a shelf and a hint look, and the small buttons on the
-- row under the pointer. What is listed, and in what order, is decided in Library.lua.
local L, Style = ns.LibraryUI, ns.Style
local GOLD, WHITE, RED = NORMAL_FONT_COLOR, HIGHLIGHT_FONT_COLOR, RED_FONT_COLOR
local DOT = L.DOT
local SHELF_H, HINT_H, STORY_H = 30, 48, 40
local sanitize, capitalise = L.Clean, ns.Util.Capitalise

-- The line the teller stands on, as the prompter counts it, or nil when the story has not begun.
function L.PlaceText(e)
  local place = e.position
  if not place or place.pos <= 0 then return nil end
  return Copy.progressFmt:format(place.finished and place.pos or place.pos + 1)
end

-- The line under the title: where and in what mood, and how far a started telling has come. Where is the
-- dungeon when the story has one: that is what a group at its door looks for.
local function lineOf(e)
  if e.broken then return Copy.brokenTag .. ": " .. sanitize(e.broken) end
  local parts = { e.hidden and Copy.hiddenTag or nil }
  local where = e.dungeon and e.dungeon.name or e.zone1
  if where and where ~= "" then parts[#parts + 1] = sanitize(where) end
  if e.tone and e.tone ~= "" then parts[#parts + 1] = capitalise(sanitize(e.tone)) end
  parts[#parts + 1] = L.PlaceText(e)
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
  row.textX = marked and L.INSET - 1 + MARK_W or L.INSET - 1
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
  row.Text = L.NewText(row, Style.fonts.item)
  row.Line2 = L.NewText(row, Style.fonts.small)
  row.Line2:SetPoint("TOPLEFT", row.Text, "BOTTOMLEFT", 0, -2)
  row.Line2:SetPoint("TOPRIGHT", row.Text, "BOTTOMRIGHT", 0, -2)
  row.Line2:SetWordWrap(false)
  row.Minutes = L.NewText(row, Style.fonts.small, Style.DIM_COLOR)
  row.Minutes:SetPoint("RIGHT", row, "RIGHT", -8, 0)
  row.Number = L.NewText(row, Style.fonts.small, Style.DIM_COLOR)
  row.Number:SetPoint("LEFT", row, "LEFT", L.INSET - 1, 0)
  for key, kind in pairs({ Tick = "tick", Open = "down", Closed = "right" }) do
    local mark = CreateFrame("Frame", nil, row)
    mark:SetSize(Style.GLYPH, Style.GLYPH)
    mark:SetPoint("LEFT", row, "LEFT", L.INSET - 5, 0)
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
