local _, ns = ...

-- The shelves of the Library: where each story stands, what is open, and what is remembered.
LMTYAS_DB = {
  schema = 1, storySeq = 0, stories = {},
  ui = { shelves = { by = "planet", open = {
    ["region:khazModan"] = true, ["region:nowhere"] = true, ["mood:eerie"] = "yes", [7] = true, ["planet:x"] = true,
  } } },
}
LMTYAS_CharDB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local Lib, Shelves, C = ns.LibraryUI, ns.Shelves, ns.Copy

local function count(t)
  local n = 0
  for _ in pairs(t) do n = n + 1 end
  return n
end

-- ===== Saved data =====
T.eq(Shelves.By(), "region", "an unknown view gives way to the first")
T.eq(count(LMTYAS_DB.ui.shelves.open), 1, "only sound marks are kept")
T.eq(Shelves.IsOpen("region:khazModan"), true, "the sound one")
Shelves.SetOpen("region:khazModan", false)
T.eq(count(LMTYAS_DB.ui.shelves.open), 0, "a closed shelf takes no room")

-- ===== Every story on one shelf =====
local function mk(id, o)
  o.id, o.title, o.suits = id, o.title or id, o.suits or {}
  return o
end
local function on(by, entry)
  local groups = Shelves.Group({ entry }, by)
  T.eq(#groups, 1, "one shelf by " .. by)
  return groups[1].name
end
T.eq(on("region", mk("a", { zone1 = "Westfall" })), "Stormwind and the south", "by the zone")
T.eq(on("region", mk("a", { zone1 = " the barrens" })), "Central Kalimdor", "in any case")
T.eq(on("region", mk("a", { zone1 = "My garden" })), "Elsewhere", "a zone we do not know")
T.eq(on("region", mk("a", {})), "Anywhere", "no zone")
T.eq(on("region", mk("a", { zone1 = "Gnomeregan", dungeon = ns.Dungeons.Of({ "Gnomeregan" }) })),
  "Khaz Modan", "only a dungeon: where its door is")
T.eq(on("dungeon", mk("a", { zone1 = "Westfall" })), "No dungeon", "only a zone")
for name, shelf in pairs({ ["The Deadmines"] = "From level 13 to 28", ["City of Dalaran"] = "From level 13 to 28",
  Gnomeregan = "From level 29 to 40", ["Krol'dok Stronghold"] = "From level 29 to 40",
  Uldaman = "From level 41 to 58", Stratholme = "From level 41 to 58" }) do
  T.eq(on("dungeon", mk("a", { dungeon = ns.Dungeons.Of({ name }) })), shelf, name)
end
T.eq(on("people", mk("a", { suits = { "Horde", "Scourge", "Orc" } })), "Undead", "the first race, not the side")
T.eq(on("people", mk("a", { suits = { "Alliance" } })), "Everyone", "only a side")
T.eq(on("mood", mk("a", { tone = "eerie" })), "Eerie", "mood")
T.eq(on("mood", mk("a", { tone = "odd" })), "Any mood", "a mood we do not know")
for minutes, name in pairs({ [3] = "Short, up to 3 min", [4] = "4 to 7 min", [7] = "4 to 7 min", [8] = "8 min and longer" }) do
  T.eq(on("length", mk("a", { max = math.ceil(minutes * 60 / 13) })), name, minutes .. " minutes")
end
do
  local entries = ns.Catalog.Entries(ns.Voice.Context())
  entries[#entries + 1] = mk("bad", { broken = "?" })
  for _, by in ipairs(Shelves.VIEWS) do
    local seen, n = {}, 0
    for i, g in ipairs(Shelves.Group(entries, by)) do
      if by ~= "title" then
        T.ok(g.name ~= nil and #g.items > 0, "a name and stories: " .. tostring(g.key))
        T.eq(g.name == C.shelfBroken, i == 1, "what needs fixing is first by " .. by)
        T.ok(g.name ~= "Elsewhere", "bundled stories are set in zones we know")
      end
      for _, e in ipairs(g.items) do
        T.eq(seen[e.id], nil, "once: " .. e.id)
        seen[e.id], n = true, n + 1
      end
    end
    T.eq(n, #entries, "all of them by " .. by)
  end
  for by, names in pairs(C.shelves) do
    for shelf in pairs(names) do
      Shelves.SetOpen(by .. ":" .. shelf, true)
    end
  end
  local before = count(LMTYAS_DB.ui.shelves.open)
  ns.DB:Init()
  T.eq(count(LMTYAS_DB.ui.shelves.open), before, "every shelf with a name can be remembered")
  LMTYAS_DB.ui.shelves.open = {}
end

-- ===== The window =====
local function shelf(key)
  for i, e in ipairs(Lib.elements) do
    if e.shelf == key then return e, WowStub.InitRows(Lib.list)[i] end
  end
end
local function listed(id)
  for _, e in ipairs(Lib.elements) do if e.id == id then return true end end
  return false
end
local SOUTH, DWARVES, EAST = "region:south", "region:khazModan", "region:lordaeron"
Lib:Open()
Lib:Select("b:hogger")
do
  local e, row = shelf(SOUTH)
  T.eq(e.open, true, "the shelf of the story on the page is open")
  T.ok(listed("b:hogger") and not listed("b:gnomeregan"), "the others are closed")
  T.eq(row.Text:GetText(), "Stormwind and the south", "its name")
  T.eq(row.Minutes:GetText(), e.count, "and how many stand there")
  T.ok(row.Open:IsShown() and not row.Closed:IsShown(), "the sign of an open one")
  T.eq(count(LMTYAS_DB.ui.shelves.open), 0, "not remembered: the teller did not open it")
  WowStub.Enter(row)
  T.ok(row.Minutes:IsShown() and not row.Star:IsShown(), "no buttons on a shelf")
  WowStub.Leave(row)

  row = select(2, shelf(DWARVES))
  T.ok(row.Closed:IsShown() and not row.Open:IsShown(), "the sign of a closed one")
  WowStub.Click(row)
  T.ok(shelf(DWARVES).open and listed("b:gnomeregan"), "a click opens it")
  T.eq(LMTYAS_DB.ui.shelves.open[DWARVES], true, "which is remembered")
  T.eq(Lib.selectedId, "b:hogger", "the page stays")
  T.eq(Lib.list._retained, true, "and the scroll place")

  WowStub.Click((select(2, shelf(SOUTH))))
  e, row = shelf(SOUTH)
  T.ok(not e.open and not listed("b:hogger"), "a click closes it")
  T.eq(Lib.page.Title:GetText(), "Hogger of the Riverpaw", "the page stays")
  T.eq(e.chosen, true, "the shelf is marked in its place")
  T.eq(shelf(EAST).chosen, false, "only that one")
  row:GetScript("OnDoubleClick")(row)
  T.eq(shelf(SOUTH).open, true, "two quick clicks: open again")
  WowStub.Click((select(2, shelf(SOUTH))))
end

-- What brings a story forward opens its shelf
Lib:Select("b:darrowshire")
T.ok(shelf(EAST).open and listed("b:darrowshire"), "Select")
T.eq(shelf(SOUTH).open, false, "the one closed before stays closed")
T.eq(shelf(DWARVES).open, true, "the one opened by the teller stays open")
do
  local random = math.random
  rawset(math, "random", function(n) return n end)
  Lib:PickForMe()
  rawset(math, "random", random)
  T.ok(listed(Lib.selectedId), "Pick for me")
end

-- A search looks on every shelf
Lib.state.q = "the"
Lib:Refresh(true)
do
  local open, total = 0, 0
  for _, e in ipairs(Lib.elements) do
    if e.shelf then
      open, total = open + (e.open and 1 or 0), total + e.count
    end
  end
  T.ok(open > 2, "all of them open")
  T.eq(total, Lib.counts.all, "their numbers are what was found")
  local _, row = shelf(SOUTH)
  T.ok(not row.Open:IsShown() and not row.Closed:IsShown(), "without the sign that they can be closed")
  WowStub.Click(row)
  T.ok(shelf(SOUTH).open and not Shelves.IsOpen(SOUTH), "a click changes nothing meanwhile")
end
Lib:ClearFilters()

-- Hiding the last story of a shelf: the one above it comes next, not one from another shelf
do
  Lib:Select("b:stalvan")
  local items
  for _, g in ipairs(Lib.groups) do if g.key == SOUTH then items = g.items end end
  local last, above = items[#items].id, items[#items - 1].id
  Lib:Select(last)
  Lib:Remove(last)
  T.eq(Lib.selectedId, above, "the story above")
  ns.Lists.ToggleHidden(last)
end

-- The client calls OnTextChanged also when nothing was typed
do
  local open = Lib.elements[1].open
  Lib:ToggleShelf(Lib.elements[1])
  Lib.searchBox._hooks.OnTextChanged[1](Lib.searchBox)
  T.eq(Lib.elements[1].open, not open, "a shelf stays as the teller left it")
end

-- The views
WowStub.Click(Lib.viewTabs.mood)
T.eq(LMTYAS_DB.ui.shelves.by, "mood", "the view is remembered")
T.ok(Lib.viewTabs.mood.on and not Lib.viewTabs.region.on, "and marked")
T.eq(Lib.elements[1].shelf, "mood:humorous", "its first shelf")
T.ok(listed(Lib.selectedId), "the story on the page is in sight")
WowStub.Click(Lib.viewTabs.title)
T.eq(#Lib.elements, Lib.counts.all, "A-Z has every story and no shelves")
WowStub.Click(Lib.viewTabs.region)
for _, tab in ipairs({ "nearby", "favourites", "own" }) do
  Lib:SetTab(tab)
  T.ok(not Lib.views:IsShown() and Lib.elements[1].shelf == nil, "no shelves on " .. tab)
end
Lib:SetTab("all")
T.eq(Lib.views:IsShown(), true, "back on All")

return T.failures()
