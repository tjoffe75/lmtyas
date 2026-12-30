local _, ns = ...
local Copy = ns.Copy

-- The right side of the Library: the chosen story as a page, with its facts and its buttons. What the
-- buttons do is in LibraryActions.lua.
local L, Style = ns.LibraryUI, ns.Style
local page = L.page
local WHITE, RED = HIGHLIGHT_FONT_COLOR, RED_FONT_COLOR
local DOT = L.DOT
local sanitize, capitalise = L.Clean, ns.Util.Capitalise

local function pageText(font, colour)
  local fs = L.NewText(page, font, colour)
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
L.favouriteButton = Style.TextButton(page, "normal", Copy.isFavourite, PAGE_BUTTON)
L.favouriteButton:SetPoint("LEFT", L.tonightButton, "RIGHT", PAGE_GAP, 0)
L.favouriteButton:SetWidth(L.favouriteButton:GetWidth() + 16)
L.favouriteButton:GetFontString():ClearAllPoints()
L.favouriteButton:GetFontString():SetPoint("LEFT", L.favouriteButton, "LEFT", 22, 0)
L.favouriteButton.Icon = L.favouriteButton:CreateTexture(nil, "ARTWORK")
L.favouriteButton.Icon:SetSize(13, 13)
L.favouriteButton.Icon:SetPoint("LEFT", L.favouriteButton, "LEFT", 6, 0)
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

-- What the button beside More is called, and its tooltip.
function L.RemoveLabel(id)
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
    place = L.PlaceText(e) or "",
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
L.frame:HookScript("OnSizeChanged", function() L:FitPage() end)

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
  self.removeButton:SetText((L.RemoveLabel(e.id)))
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
    if registered and not broken then ns.Sheet.ShowFor(id, self.frame) else ns.Sheet.HideViewer() end
  end
end
