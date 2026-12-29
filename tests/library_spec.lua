local _, ns = ...

LMTYAS_DB = nil
LMTYAS_CharDB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local Lib = ns.LibraryUI
local P = ns.Player
local frame = _G.LMTYASLibraryFrame
local function st() return P:State() end

local function inList(name)
  for _, n in ipairs(UISpecialFrames) do
    if n == name then return true end
  end
  return false
end

local function elementIndex(elements, pred)
  for i, e in ipairs(elements) do
    if pred(e) then return i end
  end
  return nil
end

-- An item of the More menu, opened fresh.
local function act(text)
  for _, item in ipairs(WowStub.OpenMenu(Lib.moreButton)) do
    if item.text == text then return item end
  end
end
-- An item of the Filter menu, or of one of its submenus. A submenu's label may say what is chosen.
local function filter(text, choice)
  for _, item in ipairs(WowStub.OpenMenu(Lib.filterButton)) do
    if item.text == text or item.text:find(text .. ": ", 1, true) == 1 then
      if not choice then return item end
      for _, sub in ipairs(item.items) do if sub.text == choice then return sub end end
    end
  end
end
local function fact(key)
  local f = Lib.page.facts[key]
  return f:IsShown() and f:GetText() or nil
end

-- Window basics
T.ok(frame ~= nil and Lib.frame == frame, "library frame exists")
T.ok(inList("LMTYASLibraryFrame"), "library frame closes with Escape")
T.ok(not frame:IsShown(), "library hidden at start")
SlashCmdList["LMTYAS"]("library")
T.ok(frame:IsShown(), "/lmtyas library shows the window")
SlashCmdList["LMTYAS"]("library")
T.ok(not frame:IsShown(), "/lmtyas library toggles")
WowStub.Click(ns.UI.libraryButton)
T.ok(frame:IsShown(), "Library button opens the window")
T.eq(ns.UI.libraryButton:GetText(), "Library", "button text")
WowStub.Click(ns.UI.libraryButton)
T.ok(not frame:IsShown(), "Library button toggles")

-- The tab for own stories while there are none
Lib:Open()
WowStub.Click(Lib.tabs.own)
T.eq(#Lib.elements, 1, "one element")
T.eq(Lib.elements[1].hint, "No stories of your own yet.", "which says so")
T.eq(Lib.emptyImport:IsShown(), true, "with a way to get one")
T.eq(Lib.selectedId, nil, "nothing to show on the page")
T.eq(Lib.page.Summary:GetText(), ns.Copy.detailEmpty, "the page says what to do")
T.eq(Lib.backgroundButton:IsShown(), false, "without buttons for a story")
WowStub.Click(Lib.emptyImport)
T.ok(ns.Import.frame:IsShown() and not frame:IsShown(), "it opens Write in its place")
Lib:Open()

-- Own stories: Fox Tale older, Drowned Bell newer with a choice
local _, fox = ns.Own.Save("Fox Tale", "f1\nf2\nf3")
local _, bell = ns.Own.Save("Drowned Bell", "d1\n? Which?\n-> Alpha @a\n-> Beta @b\n@a\na1\n@b\nb1")
LMTYAS_DB.stories[bell].modified = LMTYAS_DB.stories[fox].modified + 100
ns.Events:Fire("LIBRARY_CHANGED", bell)
T.eq(Lib.elements[1].id .. Lib.elements[2].id, bell .. fox, "newest own story first")

-- Search: words in any order, also from the page and, from four letters, from the lines
local function found(q)
  Lib.state.q = q
  Lib:Refresh(true)
  return #Lib.elements == 1 and Lib.elements[1].id or Lib.elements[1].hint or #Lib.elements
end
T.eq(found("tale fox"), fox, "words in any order")
T.eq(found("alpha"), bell, "an answer in the story")
T.eq(found("a1"), Lib.counts.all > 0 and ns.Copy.noMatchHereFmt:format(Lib.counts.all) or ns.Copy.noMatch, "short words only on the page")
T.eq(found("embers roads"), ns.Copy.noMatchHereFmt:format(1), "says when another tab has it")
T.eq(Lib.tabs.all:GetText(), "All " .. ns.Style.DIM_CODE .. "1|r", "the tabs count what matches")
found("")
T.eq(Lib.emptyImport:IsShown(), false, "no longer empty")
T.eq(Lib.tabs.own:GetText(), "Yours " .. ns.Style.DIM_CODE .. "2|r", "the tab counts them")
T.eq(Lib.tabs.favourites:GetText(), "Favourites", "a zero is not shown")
T.eq(Lib.tabs.own.on, true, "the chosen tab is marked")
T.eq(Lib.tabs.all.on, false, "and only that")
WowStub.Click(Lib.tabs.all)
local els = Lib.elements
do
  local count, before = 0, nil
  for _, e in ipairs(els) do
    T.ok(e.id ~= nil, "All is a plain list")
    T.ok(not before or before <= e.title:lower(), "by title: " .. e.title)
    before, count = e.title:lower(), count + 1
  end
  T.eq(Lib.tabs.all:GetText(), "All " .. ns.Style.DIM_CODE .. count .. "|r", "All has every story")
end

-- Row text
local rows = WowStub.InitRows(Lib.list)
local function rowFor(id)
  for _, row in ipairs(rows) do if row.storyId == id then return row end end
end
T.eq(rowFor(bell).Text:GetText(), "Drowned Bell", "row has the title and nothing more")
T.eq(rowFor(bell).Minutes:GetText(), "1 min", "minutes to the right")
T.eq(rowFor(bell).Line2:GetText(), "", "no line for a story without details")
T.eq(select(5, rowFor(bell).Text:GetPoint(1)), -13, "the title alone is in the middle")
T.eq(select(5, rowFor("b:hogger").Text:GetPoint(1)), -6, "above its line")

-- Progress appears after telling
P:Load(fox)
P:Next(); P:Next()
rows = WowStub.InitRows(Lib.list)
T.eq(rowFor(fox).Line2:GetText(), "line 3", "progress shown for a started story")
P:Load("b:starter")
rows = WowStub.InitRows(Lib.list)
T.eq(rowFor(fox).Line2:GetText(), "line 3", "progress kept after switching away")
Lib:Select(fox)
T.eq(fact("place"), "line 3", "and on the page")

-- Broken own story
LMTYAS_DB.stories["u:50"] = {
  id = "u:50", title = "Cracked", source = "Hi\n-> @nowhere", created = 1, modified = 1,
}
ns.DB:Init()
els = Lib:BuildElements()
local brokenAt = elementIndex(els, function(e) return e.id == "u:50" end)
T.ok(brokenAt ~= nil and els[brokenAt].broken ~= nil, "broken story listed with its error")
Lib:Refresh()
rows = WowStub.InitRows(Lib.list)
local brokenRow = rowFor("u:50")
T.eq(brokenRow.Line2:GetText():find(ns.Copy.brokenTag .. ": ", 1, true), 1, "broken row says needs fixing")
T.eq(brokenRow.Text._color.r, RED_FONT_COLOR.r, "broken row is red")
WowStub.Click(brokenRow)
T.eq(Lib.selectedId, "u:50", "broken story can be selected")
T.eq(Lib.page.Title:GetText(), "Cracked", "its page has the title")
T.eq(Lib.page.Summary:GetText(), brokenRow.Line2:GetText(), "and what is wrong")
T.eq(fact("suits"), nil, "but no facts")
T.eq(Lib.tellButton._enabled, false, "broken story cannot be told")
T.eq(act("Edit text").enabled, true, "broken story can be edited")
T.eq(act("Delete").enabled, true, "broken story can be deleted")
local before = st().storyId
frame:Show()
Lib:Tell("u:50")
T.eq(st().storyId, before, "Tell refuses a broken story")
T.ok(frame:IsShown(), "a refused Tell leaves the library open")
LMTYAS_DB.stories["u:50"] = nil
ns.DB:Init()

-- Selection and button states
Lib:Refresh()
T.eq(Lib.selectedId, "b:starter", "a story that is gone gives way to the one in the prompter")
Lib.selectedId = nil
Lib:UpdateButtons()
T.eq(Lib.tellButton._enabled, false, "nothing selected: Tell off")
T.eq(act("Edit text").enabled, false, "nothing selected: Edit off")
T.eq(act("Delete").enabled, false, "nothing selected: Delete off")
rows = WowStub.InitRows(Lib.list)
WowStub.Click(rowFor("b:starter"))
T.eq(Lib.selectedId, "b:starter", "click selects a bundled story")
T.eq(Lib.tellButton._enabled, true, "bundled: Tell on")
T.eq(act("Edit text").enabled, false, "bundled: Edit off")
T.eq(act("Delete").enabled, false, "bundled: Delete off")
rows = WowStub.InitRows(Lib.list)
WowStub.Click(rowFor(bell))
T.eq(Lib.selectedId, bell, "click selects an own story")
T.eq(Lib.tellButton._enabled, true, "own: Tell on")
T.eq(act("Edit text").enabled, true, "own: Edit on")
T.eq(act("Delete").enabled, true, "own: Delete on")

-- Tell
local calls = #WowStub.calls
ns.UI:Hide()
P:Load("b:starter")
WowStub.Click(Lib.tellButton)
T.eq(st().storyId, bell, "Tell loads the selected story")
T.ok(ns.UI:IsShown(), "Tell shows the prompter")
T.ok(not frame:IsShown(), "Tell closes the library")
Lib:Open()
T.eq(#WowStub.calls, calls, "Tell sends nothing")

-- Progress refresh on CURSOR_CHANGED
rows = WowStub.InitRows(Lib.list)
local beforeText = rowFor(bell).Line2:GetText()
P:Next()
P:Choose(1)
rows = WowStub.InitRows(Lib.list)
T.ok(rowFor(bell).Line2:GetText() ~= beforeText, "list refreshes after a send")

-- The page never shows a story that is gone
Lib.selectedId = fox
Lib:Refresh()
ns.Own.Delete(fox)
T.eq(Lib.selectedId, bell, "a deleted story gives way to the one in the prompter")
T.eq(elementIndex(Lib.elements, function(e) return e.id == fox end), nil, "deleted story gone from the list")

-- Geometry
T.eq(frame._bounds[1], 620, "min width")
T.eq(frame._bounds[2], 520, "min height")
frame:SetSize(700, 540)
frame._scripts.OnDragStop(frame)
local store = ns.DB.ui.library
T.eq(type(store), "table", "geometry store created")
T.eq(store.w, 700, "saved w")
T.eq(store.h, 540, "saved h")
T.eq(type(store.point), "string", "saved point")
T.eq(type(store.x), "number", "saved x")
T.eq(type(store.y), "number", "saved y")
LMTYAS_DB = { schema = 1, ui = { library = { point = "NOWHERE", relPoint = "CENTER", x = 0 / 0, y = 1, w = "big", h = 99999 } } }
ns.DB:Init()
T.eq(frame:GetWidth(), 760, "garbage w falls back to default")
T.eq(frame:GetHeight(), 1080, "huge h clamps to the screen")
local p, _, _, x = frame:GetPoint(1)
T.eq(p, "CENTER", "garbage anchor falls back to center")
T.eq(x, 0, "garbage x falls back")
LMTYAS_DB = { schema = 1, ui = { library = { point = "TOPLEFT", relPoint = "TOPLEFT", x = 30, y = -40, w = 660, h = 540 } } }
ns.DB:Init()
T.eq(frame:GetWidth(), 660, "valid w restored")
p, _, _, x = frame:GetPoint(1)
T.eq(p, "TOPLEFT", "valid anchor restored")
T.eq(x, 30, "valid x restored")
LMTYAS_DB = { schema = 1, ui = { library = { point = "CENTER", relPoint = "CENTER", x = 0, y = 0, w = 480, h = 420 } } }
ns.DB:Init()
T.eq(frame:GetWidth() .. "x" .. frame:GetHeight(), "620x520", "a size from before the two pages grows to the least one")

-- Only the one explicit Player.Next above sent anything
T.eq(#WowStub.calls, calls + 1, "library itself never sends chat")

-- ===== Switch confirm, Edit text, Delete =====
do
  local function lastPopup() return WowStub.popupArgs[#WowStub.popupArgs] end
  local function pickRow(id)
    Lib:Refresh()
    local rs = WowStub.InitRows(Lib.list)
    for _, row in ipairs(rs) do
      if row.storyId == id then WowStub.Click(row) return end
    end
  end
  local sendsBefore = #WowStub.calls
  local _, tale = ns.Own.Save("Tale", "t1\nt2\nt3\nt4")
  local _, other = ns.Own.Save("Other", "o1\no2")

  -- mid-story: confirm first
  P:Load(tale)
  P:Next()
  T.eq(P:IsMidStory(), true, "mid-story before switching")
  local popups = #WowStub.popupArgs
  pickRow(other)
  WowStub.Click(Lib.tellButton)
  T.eq(#WowStub.popupArgs, popups + 1, "switch popup shown")
  T.eq(lastPopup().name, "LMTYAS_SWITCH", "switch popup name")
  T.eq(lastPopup().text_arg1, "Switch story? You're on line 2 of Tale.", "switch popup text")
  T.eq(lastPopup().data.id, other, "switch popup carries the target id")
  T.eq(st().storyId, tale, "nothing loads before accepting")
  T.eq(st().pos, 2, "position unchanged before accepting")
  T.ok(frame:IsShown(), "library stays open while the switch question waits")
  StaticPopupDialogs["LMTYAS_SWITCH"].OnAccept({}, lastPopup().data)
  T.eq(st().storyId, other, "accepting loads the target")
  T.ok(not frame:IsShown(), "an accepted switch closes the library")
  T.ok(ns.UI:IsShown(), "an accepted switch shows the prompter")
  Lib:Open()
  T.eq(StaticPopupDialogs["LMTYAS_SWITCH"].text, "%s", "popup text is a plain %s")

  -- switching back resumes
  P:Load(tale, { resume = true })
  T.eq(st().pos, 2, "resumed on line 2 of Tale")

  -- already loaded: just show
  ns.UI:Hide()
  popups = #WowStub.popupArgs
  pickRow(tale)
  WowStub.Click(Lib.tellButton)
  T.eq(#WowStub.popupArgs, popups, "no popup for the loaded story")
  T.ok(ns.UI:IsShown(), "loaded story just shows the prompter")
  T.eq(st().pos, 2, "loaded story not reloaded")
  T.ok(not frame:IsShown(), "telling the loaded story closes the library")
  Lib:Open()

  -- not mid-story: no confirm
  P:Load(other)
  popups = #WowStub.popupArgs
  pickRow(tale)
  WowStub.Click(Lib.tellButton)
  T.eq(#WowStub.popupArgs, popups, "no popup when not mid-story")
  T.eq(st().storyId, tale, "loaded directly when not mid-story")
  T.ok(not frame:IsShown(), "a direct Tell closes the library")
  Lib:Open()

  -- Edit text
  pickRow(tale)
  act("Edit text").pick()
  T.ok(ns.Import.frame:IsShown(), "import window opened")
  T.eq(ns.Import.editingId, tale, "import edits the selected story")
  T.eq(ns.Import.titleBox:GetText(), "Tale", "import shows the title")
  T.eq(ns.Import.box:GetText(), "t1\nt2\nt3\nt4", "import shows the source")
  Lib:Open()

  -- Bundled: handlers do nothing
  pickRow("b:starter")
  T.eq(act("Edit text").enabled, false, "bundled Edit disabled")
  T.eq(act("Delete").enabled, false, "bundled Delete disabled")
  ns.Import.frame:Hide()
  popups = #WowStub.popupArgs
  Lib:Edit("b:starter")
  Lib:Delete("b:starter")
  T.ok(not ns.Import.frame:IsShown(), "Edit on bundled does nothing")
  T.eq(#WowStub.popupArgs, popups, "Delete on bundled does nothing")
  StaticPopupDialogs["LMTYAS_DELETE"].OnAccept({}, { id = "b:starter" })
  T.ok(ns.Library["b:starter"] ~= nil, "delete accept refuses bundled ids")

  -- Delete with confirm
  pickRow(other)
  act("Delete").pick()
  T.eq(lastPopup().name, "LMTYAS_DELETE", "delete popup shown")
  T.eq(lastPopup().text_arg1, "Delete \"Other\"? This cannot be undone.", "delete popup text")
  T.ok(ns.Own.Get(other) ~= nil, "nothing deleted before accepting")
  StaticPopupDialogs["LMTYAS_DELETE"].OnAccept({}, lastPopup().data)
  T.eq(ns.Own.Get(other), nil, "accepting deletes the story")
  T.eq(ns.Import.editingId, tale, "Write keeps its own")
  T.ok(Lib.selectedId ~= other, "row gone, and another story on the page")

  -- Deleting the loaded story leaves the starter loaded
  P:Load(tale)
  Lib:Delete(tale)
  StaticPopupDialogs["LMTYAS_DELETE"].OnAccept({}, lastPopup().data)
  T.eq(st().storyId, "b:starter", "deleting the loaded story falls back to the starter")

  -- Titles cannot inject format codes
  local _, odd = ns.Own.Save("100%s done", "x1")
  Lib:Delete(odd)
  T.eq(lastPopup().text_arg1, "Delete \"100%s done\"? This cannot be undone.", "title with percent signs is safe")
  T.eq(#WowStub.calls, sendsBefore + 1, "popups and buttons sent no chat")
end

-- ===== Search, filters, grouping, Pick for me, Tell as =====
do
  -- Shipped lore stories would change these counts: set them aside for this block.
  local hiddenLore = {}
  for id, story in pairs(ns.Library) do
    if id:sub(1, 2) == "b:" and id ~= "b:starter" and not (story.meta and story.meta.starter) then
      hiddenLore[id] = story
    end
  end
  for id in pairs(hiddenLore) do ns.Library[id] = nil end
  local function storyIds(elements)
    local out = {}
    for _, e in ipairs(elements) do
      if e.id then out[#out + 1] = e.id end
    end
    return out
  end
  local function has(list, id)
    for _, v in ipairs(list) do if v == id then return true end end
    return false
  end
  local function headers()
    local out = {}
    for _, e in ipairs(Lib.elements) do if e.header then out[#out + 1] = e.header end end
    return table.concat(out, ",")
  end

  Lib:Open()
  Lib:SetTab("all")
  Lib:ClearFilters()
  T.eq(Lib.state.groupBy, "none", "no grouping by default")
  T.eq(headers(), "", "and so no headers")
  T.eq(Lib.clearButton:IsShown(), false, "nothing to clear")

  -- search
  Lib.searchBox._text = "embers"
  Lib.searchBox._hooks.OnTextChanged[1](Lib.searchBox)
  T.eq(Lib.state.q, "embers", "search box updates the state")
  T.eq(table.concat(storyIds(Lib.elements), ","), "b:starter", "search finds Embers and Roads")
  T.eq(Lib.selectedId, "b:starter", "and shows it")
  T.ok(Lib.pickButton._enabled, "pick enabled with a match")
  T.eq(Lib.clearButton:IsShown(), true, "Clear shows")
  T.eq(Lib.filterButton:GetText(), "Filter", "a search is not counted as a filter")

  -- no match
  Lib:ClearFilters()
  filter("Tone", "Eerie").pick()
  T.eq(Lib.state.tone, "eerie", "chosen from the menu")
  T.eq(Lib.filterButton:GetText(), "Filter (1)", "counted on the button")
  T.eq(filter("Tone").text, "Tone: Eerie", "and named in the menu")
  T.eq(#Lib.elements, 1, "no match: single element")
  T.eq(Lib.elements[1].hint, "No stories match. Press Clear.", "no match hint")
  T.eq(Lib.emptyImport:IsShown(), false, "no import button for that")
  T.eq(Lib.pickButton._enabled, false, "pick disabled without a match")
  Lib:PickForMe()
  T.eq(Lib.lastPickId, nil, "pick with no match does nothing")

  -- clear
  Lib.state.q, Lib.state.zone, Lib.state.faction, Lib.state.mine, Lib.state.groupBy = "x", "Z", "Horde", true, "zone"
  Lib.searchBox._text = "x"
  Lib:UpdateFilterLabel()
  T.eq(Lib.filterButton:GetText(), "Filter (4)", "all four counted")
  WowStub.Click(Lib.clearButton)
  local s = Lib.state
  T.ok(s.q == "" and s.zone == nil and s.tone == nil and s.faction == nil and s.mine == false, "Clear resets search and filters")
  T.eq(s.groupBy, "zone", "clear keeps groupBy")
  T.eq(Lib.searchBox:GetText(), "", "clear empties the search box")
  T.eq(Lib.clearButton:IsShown(), false, "and Clear goes")
  T.ok(#storyIds(Lib.elements) > 1, "clear restores the full list")
  filter("Group by", "None").pick()

  -- filters and grouping with real metadata
  ns.Story.Register({
    id = "b:t-eerie", schema = 1, rev = 1, title = "Zed Ghost", start = "main",
    meta = { zones = { "Duskwood" }, tone = "eerie", faction = "Alliance", suits = { "Dwarf" } },
    nodes = { main = { lines = { { kind = "say", text = "a" }, { kind = "say", text = "b" } } } },
  })
  ns.Story.Register({
    id = "b:t-plain", schema = 1, rev = 1, title = "Able Road", start = "main",
    meta = { zones = { "Westfall" }, tone = "heroic", faction = "Neutral" },
    nodes = { main = { lines = { { kind = "say", text = "a" }, { kind = "say", text = "b" } } } },
  })
  for _, f in ipairs({ { "Zone", "Duskwood" }, { "Tone", "Eerie" }, { "Faction", "Alliance" } }) do
    filter(f[1], f[2]).pick()
    T.eq(table.concat(storyIds(Lib.elements), ","), "b:t-eerie", f[1] .. " keeps one story")
    Lib:ClearFilters()
  end
  local total = #storyIds(Lib.elements)
  for _, g in ipairs({ { "Zone", "Duskwood,Westfall," }, { "Tone", "Eerie," }, { "Faction", "Alliance,Neutral," } }) do
    filter("Group by", g[1]).pick()
    T.eq(#storyIds(Lib.elements), total, "every story appears once by " .. g[1])
    if g[1] == "Zone" then
      T.ok(headers():find("Duskwood", 1, true) and headers():find("Westfall", 1, true), "zones as headers")
    end
    T.ok(headers():find(ns.Copy.unspecified, 1, true), "and Unspecified by " .. g[1])
  end
  filter("Group by", "None").pick()

  -- only for my race or faction
  WowStub.state.race, WowStub.state.raceName, WowStub.state.faction = "Dwarf", "Dwarf", "Alliance"
  filter(ns.Copy.onlyMine).pick()
  T.eq(Lib.state.mine, true, "ticked")
  T.ok(has(storyIds(Lib.elements), "b:t-eerie"), "mine keeps the matching story")
  WowStub.state.race, WowStub.state.raceName, WowStub.state.faction = "Orc", "Orc", "Horde"
  Lib:Refresh()
  T.ok(not has(storyIds(Lib.elements), "b:t-eerie"), "mine drops stories for other races")
  WowStub.state.race, WowStub.state.raceName, WowStub.state.faction = nil, nil, nil
  Lib:ClearFilters()

  -- Pick for me
  local realRandom = math.random
  rawset(math, "random", function() return 1 end)
  Lib.lastPickId = nil
  Lib:PickForMe()
  local first = Lib.selectedId
  T.ok(first ~= nil and ns.Library[first] ~= nil, "pick selects a story")
  T.eq(Lib.lastPickId, first, "pick remembers the last id")
  T.ok(Lib.elements[Lib.list._scrollTo.index].id == first, "scroll index points at the story")
  Lib:PickForMe()
  T.ok(Lib.selectedId ~= first, "second pick avoids the immediate repeat")
  Lib.state.tone = "heroic"
  Lib:Refresh()
  Lib.lastPickId = nil
  Lib:PickForMe()
  T.eq(Lib.selectedId, "b:t-plain", "pick respects the filter")
  rawset(math, "random", realRandom)

  -- Select: a story that the tab or a filter hides is still found
  Lib:SetTab("favourites")
  Lib:Select("b:starter")
  T.eq(Lib.selectedId .. Lib.state.tab, "b:starterall", "goes to All with no filters")
  T.eq(Lib.state.tone, nil, "filter cleared")
  Lib:SetTab("own")
  T.ok(Lib.selectedId == nil or ns.Own.IsOwnId(Lib.selectedId), "a tab shows one of its own")
  Lib:SetTab("all")

  -- session-only state (D-18)
  Lib.state.q, Lib.state.zone, Lib.state.tone, Lib.state.groupBy = "keep", "Duskwood", "eerie", "tone"
  local function leaks(t, depth)
    if type(t) ~= "table" or depth > 4 then return false end
    for k, v in pairs(t) do
      if k == "q" or k == "zone" or k == "tone" or k == "groupBy" or k == "mine" or k == "tab" then return true end
      if leaks(v, depth + 1) then return true end
    end
    return false
  end
  ns.Events:Fire("LIBRARY_CHANGED")
  Lib:Refresh()
  T.ok(not leaks(LMTYAS_DB, 0), "filter state is not in LMTYAS_DB")
  T.ok(not leaks(LMTYAS_CharDB, 0), "filter state is not in LMTYAS_CharDB")
  Lib.state.groupBy = "none"
  Lib:ClearFilters()

  -- Tell as
  T.eq(Lib:SetTellAs("Orc"), "reloaded", "Tell as Orc applies when idle")
  T.eq(LMTYAS_CharDB.tellAs, "Orc", "Tell as is stored per character")
  P:Load("b:starter")
  P:Next()
  local printed = #WowStub.printed
  T.eq(Lib:SetTellAs("Tauren"), "deferred", "mid-story Tell as is deferred")
  T.eq(LMTYAS_CharDB.tellAs, "Tauren", "deferred value is still saved")
  T.ok(WowStub.printed[printed + 1]:find(ns.Copy.tellAsDeferred, 1, true) ~= nil, "deferred message shown")
  T.eq(Lib:SetTellAs("Bogus"), "invalid", "invalid Tell as rejected")
  T.eq(LMTYAS_CharDB.tellAs, "Tauren", "invalid value not stored")
  Lib:SetTellAs("auto")
  T.eq(LMTYAS_CharDB.tellAs, "auto", "Tell as back to auto")
  T.eq(ns.Copy.tellAsAuto:format("Dwarf"), "Auto (my race: Dwarf)", "auto label copy")
  for id, story in pairs(hiddenLore) do ns.Library[id] = story end
end

-- ===== Rows and the page =====
do
  local lines = {}
  for i = 1, 6 do lines[i] = { kind = "say", text = "l" .. i } end
  ns.Story.Register({
    id = "b:det", schema = 1, rev = 1, title = "Detail Tale", start = "main",
    meta = {
      zones = { "Duskwood", "Westfall" }, faction = "Alliance", tone = "eerie", tags = { "ghost", "grief" },
      suits = { "Human", "Alliance" }, author = "Hukos", summary = "A lantern in the dark.",
    },
    background = { { heading = "Sources", text = "https://warcraft.wiki.gg/wiki/A\nhttps://warcraft.wiki.gg/wiki/B\nhttps://warcraft.wiki.gg/wiki/C" } },
    nodes = {
      main = { lines = { lines[1], lines[2] }, choice = { prompt = "Which?", options = {
        { label = "Left", target = "left" }, { label = "Right", target = "right" } } } },
      left = { lines = { lines[3], lines[4], lines[5] } },
      right = { lines = { lines[6] } },
    },
  })
  ns.Library["b:pipe"] = {
    id = "b:pipe", schema = 1, rev = 1, title = "Pi|pe Tale", start = "main",
    meta = { zones = { "Zo|ne" }, tags = { "t|ag" }, tone = "ee|rie", author = "au|thor", summary = "su|mmary" },
    nodes = { main = { lines = { { kind = "say", text = "x" } } } },
  }
  P:Load("b:starter")
  Lib:Open()
  Lib:ClearFilters()

  -- rows
  local rs = WowStub.InitRows(Lib.list)
  local byId = {}
  for _, row in ipairs(rs) do byId[row.storyId] = row end
  local det = byId["b:det"]
  T.eq(det.Text:GetText(), "Detail Tale", "row title")
  T.eq(det.Line2:GetText(), "Duskwood \194\183 Eerie", "first zone and tone under it")
  T.eq(byId["b:starter"].Line2:GetText():find("nil", 1, true), nil, "row without a zone shows no nil")
  T.eq(byId["b:pipe"].Text:GetText():find("|", 1, true), nil, "row text has no raw pipe")
  T.eq(byId["b:pipe"].Line2:GetText():find("|", 1, true), nil, "nor its line")
  T.eq(det.Highlight:IsShown(), false, "not chosen")

  -- the page of a bundled story
  WowStub.Click(det)
  T.eq(Lib.selectedId, "b:det", "bundled story selected")
  Lib.view._init(det, det.entry)
  T.eq(det.Highlight:IsShown(), true, "chosen: marked")
  T.eq(det.Text._color.g, NORMAL_FONT_COLOR.g, "in gold")
  local page = Lib.page
  T.eq(page.Title:GetText(), "Detail Tale", "title")
  T.eq(page.Length:GetText(), "1 min \194\183 3-5 lines \194\183 branching \194\183 by Hukos", "length and author")
  T.eq(page.Summary:GetText(), "A lantern in the dark.", "summary")
  T.eq(fact("where"), "Duskwood, Westfall", "all zones")
  T.eq(fact("mood"), "Eerie, ghost, grief", "tone and tags")
  T.eq(fact("side"), "Alliance", "faction")
  T.eq(fact("suits"), "Human, Alliance", "suits")
  T.eq(fact("sources"), "3", "number of sources")
  T.eq(fact("place"), nil, "not started")
  T.eq(Lib.tellButton._enabled, true, "bundled: Tell on")
  T.eq(act("Edit text").enabled, false, "bundled story: Edit text off")
  T.eq(act("Delete").enabled, false, "bundled story: Delete off")

  -- no raw pipes from story data
  Lib:Select("b:pipe")
  for _, fs in ipairs({ page.Title, page.Length, page.Summary, page.facts.where, page.facts.mood }) do
    T.eq(fs:GetText():find("|", 1, true), nil, "page text has no raw pipe")
  end

  -- marks from the page
  Lib:Select("b:det")
  T.eq(Lib.tonightButton:GetText(), "+ Tonight", "not on the list")
  WowStub.Click(Lib.tonightButton)
  T.ok(ns.Lists.PlaceInTonight("b:det"), "added")
  T.eq(Lib.tonightButton:GetText(), "- Tonight", "and can be removed")
  WowStub.Enter(Lib.tonightButton)
  T.eq(GameTooltip.lines[1], ns.Copy.removeTonight, "in full words in the tooltip")
  WowStub.Click(Lib.tonightButton)
  T.eq(ns.Lists.PlaceInTonight("b:det"), nil, "removed")
  T.eq(Lib.favouriteButton.Icon._atlas, "auctionhouse-icon-favorite-off", "hollow star")
  WowStub.Click(Lib.favouriteButton)
  T.eq(ns.Lists.IsFavourite("b:det"), true, "marked")
  T.eq(Lib.favouriteButton.Icon._atlas, "auctionhouse-icon-favorite", "filled star")
  WowStub.Click(Lib.favouriteButton)
  T.eq(ns.Lists.IsFavourite("b:det"), false, "unmarked")

  -- a page with too much on it: the summary gives way, line by line
  do
    local shown
    page.Summary.SetMaxLines = function(_, n) shown = n end
    Lib.tellButton.GetTop = function() return 100 end
    Lib.tonightButton.GetBottom = function() return 160 - 15 * shown end
    Lib:FitPage()
    T.eq(shown, 4, "as many lines as fit")
    Lib.tonightButton.GetBottom = function() return 200 end
    Lib:FitPage()
    T.eq(shown, 6, "all of them when there is room")
    Lib.tonightButton.GetBottom = function() return 0 end
    Lib:FitPage()
    T.eq(shown, 1, "never none")
    page.Summary.SetMaxLines, Lib.tellButton.GetTop, Lib.tonightButton.GetBottom = nil, nil, nil
  end

  -- own story: what is not known is left out
  local _, mine = ns.Own.Save("Mine Tale", "m1\nm2")
  Lib:Select(mine)
  T.eq(Lib.tellButton._enabled, true, "own: Tell on")
  T.eq(act("Edit text").enabled, true, "own: Edit text on")
  T.eq(act("Delete").enabled, true, "own: Delete on")
  T.eq(page.Title:GetText(), "Mine Tale", "own title")
  T.eq(page.Length:GetText(), "1 min \194\183 2 lines", "own length without author")
  for _, k in ipairs({ "where", "mood", "side", "sources" }) do T.eq(fact(k), nil, "no " .. k) end
  T.eq(fact("suits"), "Anyone", "suits anyone")
  ns.Own.Delete(mine)
end

-- Telling as, row heights, double-click, tooltips
do
  local C = ns.Copy
  Lib:Open()
  Lib:ClearFilters()
  Lib:SetTellAs("neutral")
  T.eq(Lib.tellingAsText:GetText(), C.tellingAsFmt:format(C.tellAsNeutral), "telling as neutral")
  Lib:SetTellAs("auto")
  T.ok(Lib.tellingAsText:GetText():find(C.tellingAsAuto, 1, true) ~= nil, "telling as auto marker")

  -- rows
  Lib.state.groupBy = "zone"
  Lib:Refresh()
  local spyCalls = 0
  local realSet = Lib.list.SetDataProvider
  Lib.list.SetDataProvider = function(...) spyCalls = spyCalls + 1 return realSet(...) end
  local rs = WowStub.InitRows(Lib.list)
  for i, row in ipairs(rs) do
    local header = Lib.elements[i].header ~= nil
    T.eq(WowStub.Extent(Lib.list, i), header and 26 or 40, "row height")
    if header then
      local was = Lib.selectedId
      T.eq(row.Line2:GetText(), "", "header has no line 2")
      WowStub.Click(row)
      T.eq(Lib.selectedId, was, "headers are not selectable")
    end
  end
  T.ok(Lib.elements[1].header ~= nil, "there were headers")
  local reinitBefore = Lib.list._reinit or 0
  for _, row in ipairs(rs) do
    if row.storyId == "b:starter" then
      WowStub.Click(row)
      T.eq(Lib.selectedId, "b:starter", "click selects")
      T.eq(spyCalls, 0, "click does not re-provide data")
      local dbl = row:GetScript("OnDoubleClick")
      local n = #WowStub.popups
      P:Load("b:det")
      frame:Show()
      dbl(row)
      T.ok(not frame:IsShown(), "double-click closes the library")
      frame:Show()
      T.eq(st().storyId, "b:starter", "double-click tells when idle")
      T.eq(#WowStub.popups, n, "no popup when idle")
    end
  end
  T.ok((Lib.list._reinit or 0) > reinitBefore, "click reinitialises rows")
  Lib.list.SetDataProvider = realSet
  P:Load("b:starter")
  P:Next()
  for _, row in ipairs(rs) do
    if row.storyId == "b:det" then
      local n = #WowStub.popups
      row:GetScript("OnDoubleClick")(row)
      T.eq(WowStub.popupArgs[#WowStub.popupArgs].name, "LMTYAS_SWITCH", "mid-story double-click asks")
      T.eq(WowStub.popupArgs[#WowStub.popupArgs].data.id, "b:det", "switch popup data")
      T.eq(#WowStub.popups, n + 1, "one popup")
    end
  end
  local hdrRow = rs[1]
  hdrRow.isHeaderOrHint = true
  local n = #WowStub.popups
  hdrRow:GetScript("OnDoubleClick")(hdrRow)
  T.eq(#WowStub.popups, n, "header double-click does nothing")
  Lib.state.groupBy = "none"

  -- tooltips
  local function tipBody(btn)
    GameTooltip:SetOwner(UIParent)
    WowStub.Enter(btn)
    return GameTooltip.lines[#GameTooltip.lines]
  end
  Lib.selectedId = "b:starter"
  Lib:UpdateButtons()
  T.eq(act("Edit text").tip()[2], C.tipEditBundled, "edit bundled reason")
  T.eq(act("Delete").tip()[2], C.tipDeleteBundled, "delete bundled reason")
  Lib.selectedId = nil
  Lib:UpdateButtons()
  T.eq(act("Edit text").tip()[2], C.tipSelectAny, "edit none reason")
  T.eq(tipBody(Lib.tellButton), C.tipTellNone, "tell none reason")
  T.eq(act("Duplicate").tip()[2], C.tipSelectAny, "duplicate none reason")
  local _, ownId = ns.Own.Save("Tip Own", "m1\nm2")
  Lib.selectedId = ownId
  Lib:UpdateButtons()
  T.eq(act("Duplicate").tip()[2], C.tipDuplicateOwn, "duplicate own reason")
  ns.Own.Delete(ownId)
  Lib.selectedId = nil
end

-- The More menu as a whole (04.4)
do
  local C = ns.Copy
  local function menu()
    local out = {}
    -- The marks above these three are covered in lists_spec.
    for i, item in ipairs(WowStub.OpenMenu(Lib.moreButton)) do
      if i > 2 then out[#out + 1] = item.text .. (item.enabled and "+" or "-") .. " " .. item.tip()[2] end
    end
    return table.concat(out, "\n")
  end
  local function expect(label, ...) T.eq(menu(), table.concat({ ... }, "\n"), label) end
  for _, k in ipairs({ "editButton", "duplicateButton", "deleteButton" }) do T.eq(rawget(Lib, k), nil, k .. " is gone") end
  T.eq(Lib.moreButton:GetText(), "More", "More label")
  local a = Lib.moreButton._menuAnchor
  T.ok(a[1] == "BOTTOMLEFT" and a[2] == Lib.moreButton and a[3] == "TOPLEFT", "the menu opens above the button")

  Lib:Open()
  Lib.selectedId = nil
  Lib:UpdateButtons()
  T.eq(Lib.moreButton:IsEnabled(), true, "More is always enabled")
  expect("nothing selected", "Edit text- " .. C.tipSelectAny, "Duplicate- " .. C.tipSelectAny,
    "Copy as text- " .. C.tipSelectAny, "Copy all my stories+ " .. C.tipCopyAll, "Delete- " .. C.tipSelectAny)
  Lib.selectedId = "b:starter"
  Lib:Refresh()
  expect("bundled", "Edit text- " .. C.tipEditBundled, "Duplicate+ " .. C.tipDuplicateBody,
    "Copy as text- " .. C.tipCopyBundled, "Copy all my stories+ " .. C.tipCopyAll, "Delete- " .. C.tipDeleteBundled)
  local real = Lib.filteredEntries
  Lib.filteredEntries = { { id = "b:starter", broken = "x" } }
  expect("broken bundled", "Edit text- " .. C.tipEditBundled, "Duplicate- " .. C.tipDuplicateBroken,
    "Copy as text- " .. C.tipCopyBundled, "Copy all my stories+ " .. C.tipCopyAll, "Delete- " .. C.tipDeleteBundled)
  Lib.filteredEntries = real
  local _, one = ns.Own.Save("More One", "a")
  local _, two = ns.Own.Save("More Two", "b")
  Lib.selectedId = one
  Lib:Refresh()
  local ownMenu = { "Edit text+ " .. C.tipEditTextBody, "Duplicate- " .. C.tipDuplicateOwn,
    "Copy as text+ " .. C.tipCopyAsText, "Copy all my stories+ " .. C.tipCopyAll, "Delete+ " .. C.tipDeleteBody }
  expect("own", unpack(ownMenu))

  -- a grey item does nothing; the menu keeps the story it was opened for; Delete asks first
  local asked = #WowStub.popupArgs
  act("Duplicate").pick()
  T.eq(ns.Own.FindByTitle("More One (copy)"), nil, "grey Duplicate does nothing")
  local del = act("Delete")
  Lib.selectedId = two
  del.pick()
  T.eq(#WowStub.popupArgs, asked + 1, "Delete asks")
  T.eq(WowStub.popupArgs[#WowStub.popupArgs].data.id, one, "about the story the menu was opened for")
  T.ok(ns.Own.Get(one) ~= nil, "nothing deleted yet")

  -- a broken own story is selected, so no reason may say that nothing is
  LMTYAS_DB.stories["u:51"] = { id = "u:51", title = "Cracked", source = "Hi\n-> @nowhere", created = 1, modified = 1 }
  ns.DB:Init()
  Lib.selectedId = "u:51"
  Lib:Refresh()
  expect("broken own", unpack(ownMenu))
  WowStub.Enter(Lib.tellButton)
  T.eq(GameTooltip.lines[2], C.tipTellBroken, "Tell says what is wrong")
  WowStub.Enter(Lib.backgroundButton)
  T.eq(GameTooltip.lines[2], C.tipBackgroundBroken, "Background says what is wrong")
  LMTYAS_DB.stories["u:51"] = nil
  ns.DB:Init()
  ns.Own.Delete(one)
  ns.Own.Delete(two)
  Lib.selectedId = nil
  frame:Hide()
end

-- Duplicate and Background (04-05)
do
  -- The links on the page fit beside each other at the least window width
  local pageW = 620 - math.floor(620 * 0.48) - 1 - 2 * 20
  local links = Lib.tonightButton:GetWidth() + Lib.favouriteButton:GetWidth() + Lib.backgroundButton:GetWidth()
  T.ok(links - 7 <= pageW, "links fit: " .. links .. " of " .. pageW)
  local Sheet = ns.Sheet
  local viewer = _G.LMTYASLibrarySheetFrame
  T.eq(viewer, nil, "no viewer frame before first use")
  Lib:Open()
  Lib.selectedId = nil
  Lib:UpdateButtons()
  T.eq(act("Duplicate").enabled, false, "no selection: Duplicate off")
  T.eq(Lib.backgroundButton._enabled, false, "no selection: Background off")
  Lib.selectedId = "b:starter"
  Lib:Refresh()
  T.eq(act("Duplicate").enabled, true, "bundled: Duplicate on")
  T.eq(Lib.backgroundButton._enabled, true, "bundled: Background on")
  local _, own = ns.Own.Save("Dup Own", "m1\nm2")
  Lib.selectedId = own
  Lib:Refresh()
  T.eq(act("Duplicate").enabled, false, "own: Duplicate off")
  T.eq(Lib.backgroundButton._enabled, true, "own: Background on")

  -- Background while a telling is in progress
  P:Load("b:starter", { resume = true })
  local told = st()
  local sid, pos = told.storyId, told.pos
  Sheet:Render(sid)
  local renderedBefore = Sheet.renderedId
  Lib.selectedId = own
  Lib:Refresh()
  WowStub.Click(Lib.backgroundButton)
  viewer = _G.LMTYASLibrarySheetFrame
  T.ok(viewer ~= nil and viewer:IsShown(), "Background shows the viewer")
  T.eq(Sheet.viewerEdit:GetText(), Sheet.EMPTY, "story without background shows EMPTY")
  T.eq(Sheet.renderedId, renderedBefore, "prompter sheet renderedId untouched")
  T.eq(st().storyId, sid, "Background keeps the loaded story")
  T.eq(st().pos, pos, "Background keeps the position")
  WowStub.Click(Lib.backgroundButton)
  T.ok(not viewer:IsShown(), "second click hides the viewer")
  WowStub.Click(Lib.backgroundButton)
  T.ok(viewer:IsShown(), "third click shows it again")
  Lib.selectedId = "b:starter"
  Lib:Refresh()
  T.ok(viewer:IsShown(), "viewer stays open on selection change")
  T.eq(Sheet.viewerId, "b:starter", "viewer follows the selection")
  T.eq(Sheet.viewerEdit:GetText(), Sheet.Format(ns.Library["b:starter"].background), "viewer shows the selected background")
  T.eq(Sheet.renderedId, renderedBefore, "renderedId still untouched")
  frame:Hide()
  T.ok(not viewer:IsShown(), "hiding the Library hides the viewer")

  -- Duplicate
  Lib:Open()
  WowStub.state.race, WowStub.state.raceName, WowStub.state.faction = "Dwarf", "Dwarf", "Alliance"
  Lib.selectedId = "b:starter"
  Lib:Refresh()
  local opened
  local realOpen = ns.Import.Open
  ns.Import.Open = function(self, id, opts) opened = id; return realOpen(self, id, opts) end
  act("Duplicate").pick()
  ns.Import.Open = realOpen
  local newId = ns.Own.FindByTitle("Embers and Roads (copy)")
  T.ok(newId ~= nil, "copy exists as own story")
  T.eq(opened, newId, "Import:Open called with the copy")
  T.eq(ns.Import.frame:IsShown(), true, "import window shown")
  T.eq(ns.Import.frame.TitleText:GetText(), "Edit your copy", "the window says it is a copy")
  T.eq(ns.Import.titleBox:GetText(), "Embers and Roads (copy)", "title box holds the copy title")
  T.eq(Lib.selectedId, newId, "selection moves to the copy")
  T.eq(st().storyId, sid, "Duplicate keeps the loaded story")
  T.eq(st().pos, pos, "Duplicate keeps the position")
  WowStub.Click(ns.Import.cancelButton)

  -- Failure path
  local realDup = ns.Own.Duplicate
  ns.Own.Duplicate = function() return false, { "too many |cffff0000x" } end
  local printed = {}
  local realPrint = print
  rawset(_G, "print", function(...) printed[#printed + 1] = table.concat({ ... }, " ") end)
  Lib.selectedId = "b:starter"
  Lib:Refresh()
  act("Duplicate").pick()
  rawset(_G, "print", realPrint)
  ns.Own.Duplicate = realDup
  T.ok(printed[1] ~= nil and printed[1]:find("Could not duplicate", 1, true) ~= nil, "failure message printed")
  T.ok(printed[1] ~= nil and printed[1]:find("|c", 1, true) == nil, "failure message sanitized")
  T.eq(ns.Import.frame:IsShown(), false, "import window not opened on failure")
  ns.Own.Delete(newId)
  ns.Own.Delete(own)
end

-- Tell on the loaded story: goes on where it is, but a finished one starts over, as every other story does.
do
  local _, id = ns.Own.Save("Again", "one\ntwo")
  P:Load(id)
  P:Skip()
  Lib:Tell(id)
  T.eq(P:State().index, 2, "Tell keeps the place in the loaded story")
  P:Skip()
  T.eq(P:State().finished, true, "finished")
  local sent = #WowStub.calls
  Lib:Tell(id)
  T.eq(P:State().index, 1, "Tell on the finished story starts it over")
  T.ok(ns.UI:IsShown(), "in the prompter")
  T.eq(#WowStub.calls, sent, "nothing is sent")
end
