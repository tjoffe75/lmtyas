local _, ns = ...

-- Stories for the zone, and favourites (04.6 plan 03).
local GHOST = "u:7" -- saved, but cannot be read this session
LMTYAS_DB = {
  schema = 1, storySeq = 7, stories = { [GHOST] = "damaged" },
  favourites = { ["b:starter"] = true, [GHOST] = true, ["b:gone"] = true, ["u:99"] = true, [5] = true, ["b:hogger"] = "yes" },
}
LMTYAS_CharDB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local Lib, Lists, Cat, C, P = ns.LibraryUI, ns.Lists, ns.Catalog, ns.Copy, ns.Player
local function key(t)
  local out = {}
  for k in pairs(t) do out[#out + 1] = tostring(k) end
  table.sort(out)
  return table.concat(out, " ")
end
local function zone(z, event)
  WowStub.state.zone = z
  WowStub.Fire(event or "ZONE_CHANGED_NEW_AREA")
end
-- { header = { ids } } and the headers in order, as listed on screen
local function listed()
  local headers, by, n, last = {}, {}, {}, nil
  for _, e in ipairs(Lib.elements) do
    if e.header then
      last = e.header
      headers[#headers + 1] = last
      by[last] = {}
    elseif e.id then
      table.insert(by[last], e.id)
      n[e.id] = (n[e.id] or 0) + 1
    end
  end
  return headers, by, n
end
local function rowOf(id)
  for _, row in ipairs(WowStub.InitRows(Lib.list)) do if row.storyId == id then return row end end
end

-- ===== Saved favourites =====
T.eq(key(LMTYAS_DB.favourites), "b:starter " .. GHOST, "sound marks are kept, the rest goes")
T.eq(LMTYAS_DB.schema, 1, "the data format is the same")

-- ===== Here in your zone =====
T.eq(Cat.InZone({ zones = { "Westfall", "Duskwood" } }, " duskwood "), true, "second zone, any case, spaces")
T.eq(Cat.InZone({ zones = { "" } }, ""), false, "no zone name matches nothing")
T.eq(Cat.InZone({}, "Duskwood"), false, "no zones")

do
  local zones = Cat.Zones(Cat.Entries({}))
  T.ok(#zones >= 10, "the bundled stories have zones")
  Lib:Open()
  for _, z in ipairs(zones) do
    zone(z)
    local headers, by = listed()
    T.eq(headers[1], "Here in " .. z, "group for " .. z)
    T.ok(#by[headers[1]] > 0, "stories for " .. z)
  end
end

-- above For you, once each, for every Group by and with filters
WowStub.state.race, WowStub.state.faction = "Human", "Alliance"
local total
for _, g in ipairs({ "source", "zone", "tone", "faction" }) do
  Lib.state.groupBy = g
  zone("Westfall")
  Lib:Refresh()
  local headers, _, n = listed()
  T.eq(headers[1], "Here in Westfall", g .. ": the zone first")
  T.eq(headers[2], C.forYouFmt:format("Human"), g .. ": then For you")
  local count = 0
  for id, times in pairs(n) do
    count = count + 1
    T.eq(times, 1, g .. ": once: " .. id)
  end
  total = total or count
  T.eq(count, total, g .. ": nothing is missing")
end
Lib.state.groupBy = "source"
WowStub.state.race, WowStub.state.faction = nil, nil

-- follows the teller
do
  zone("Westfall")
  local _, by = listed()
  Lib.selectedId = by["Here in Westfall"][1]
  zone("Duskwood", "ZONE_CHANGED")
  T.eq((listed())[1], "Here in Duskwood", "follows the teller")
  T.ok(Lib.selectedId ~= nil, "the selection stays")
  T.eq(Lib.list._retained, true, "and the scroll place")
  local calls = 0
  local real = Lib.Refresh
  Lib.Refresh = function(...) calls = calls + 1 return real(...) end
  zone("Duskwood", "ZONE_CHANGED_INDOORS")
  T.eq(calls, 0, "the same zone does no work")
  Lib.frame:Hide()
  zone("Westfall")
  T.eq(calls, 0, "a closed Library does no work")
  Lib.Refresh = real
  Lib:Open()
  T.eq((listed())[1], "Here in Westfall", "opening reads the zone")
  T.eq(Lib.list._retained, false, "and starts at the top")
  zone("Nowhere")
  T.eq((listed())[1], C.groupOwn, "no story for the place: no group")
  zone("")
  T.eq((listed())[1], C.groupOwn, "no zone name: no group")
  zone("Westfall")
  Lib.searchBox:SetText("zzzz")
  Lib.state.q = "zzzz"
  Lib:Refresh(true)
  T.eq(Lib.elements[1].hint, C.noMatch, "search applies to the group")
  Lib:ClearFilters()
  zone(nil)
end

-- an own story
do
  local _, id = ns.Own.Save("Home", "a", nil, { zones = { "Elwynn Forest", "tanaris" } })
  zone("Tanaris")
  local _, by = listed()
  T.eq(by["Here in Tanaris"] and by["Here in Tanaris"][1], id, "own stories count, with their second zone")
  ns.Own.Delete(id)
  zone(nil)
end

-- ===== Favourites =====
local _, mine = ns.Own.Save("Mine", "a\nb")
local fired = 0
ns.Events:On("LISTS_CHANGED", function() fired = fired + 1 end)

do
  Lib.selectedId = nil
  Lib:Refresh()
  local row = rowOf(mine)
  T.eq(row.Star:IsShown(), false, "no star on a row at rest")
  WowStub.Enter(row)
  T.eq(row.Star:IsShown(), true, "a star under the pointer")
  row.IsMouseOver = function() return true end
  WowStub.Leave(row) -- the pointer went to the star, which is on the row
  T.eq(row.Star:IsShown(), true, "no flicker on the way to it")
  row.IsMouseOver = function() return false end
  WowStub.Leave(row.Star)
  T.eq(row.Star:IsShown(), false, "gone when the pointer leaves")
  WowStub.Enter(row.Star)
  T.eq(GameTooltip.lines[1], "Mark as favourite", "star tooltip")

  WowStub.Click(row.Star)
  T.eq(LMTYAS_DB.favourites[mine], true, "saved at once")
  T.eq(fired, 1, "one event")
  T.eq(Lib.selectedId, nil, "a click on the star does not select")
  T.eq(row.Star:GetScript("OnDoubleClick"), nil, "nor open")
  T.eq(Lib.list._retained, true, "the list stays where it is")
  row = rowOf(mine)
  T.eq(row.Star:IsShown(), true, "a set star always shows")
  T.eq(row.Star.Icon._atlas, "auctionhouse-icon-favorite", "filled")
  WowStub.Enter(row.Star)
  T.eq(GameTooltip.lines[2], "Click to remove the mark.", "tooltip of a set star")
  T.eq(rowOf("b:hogger").Star:IsShown(), false, "others have none")
  Lib.selectedId = "b:hogger"
  row = rowOf("b:hogger")
  T.eq(row.Star:IsShown(), true, "the selected row has one")
  T.eq(row.Star.Icon._atlas, "auctionhouse-icon-favorite-off", "hollow")
  local header = WowStub.InitRows(Lib.list)[1]
  WowStub.Enter(header)
  T.eq(header.Star:IsShown(), false, "headers have none")
  -- a row that is used again for a header
  Lib.view._init(row, { header = "x" })
  T.eq(row.Star:IsShown(), false, "a reused row drops it")
end

-- the filter
do
  Lib.favCheck:SetChecked(true)
  WowStub.Click(Lib.favCheck)
  local _, _, n = listed()
  T.eq(key(n), "b:starter " .. mine, "only favourites, of those that can be listed")
  T.eq(Lib.filterButton:GetText(), "Filter (1)", "counted")
  T.eq(Lib.favLabel:GetText(), "Only favourites", "label")
  Lib.state.tone = "nonsense"
  Lib:Refresh(true)
  T.eq(Lib.elements[1].hint, C.noMatch, "hidden by another filter: the usual text")
  Lib.state.tone = nil
  for _, id in ipairs({ "b:starter", mine, GHOST }) do Lists.ToggleFavourite(id) end
  T.eq(Lib.elements[1].hint, "No favourites yet. Click the star on a story.", "no favourites at all")
  Lib:ClearFilters()
  T.eq(Lib.state.fav, false, "Clear resets it")
  T.eq(Lib.favCheck:GetChecked(), false, "and the box")
end

-- More
do
  local function item(text)
    for _, i in ipairs(WowStub.OpenMenu(Lib.moreButton)) do if i.text == text then return i end end
  end
  Lib.selectedId = nil
  T.eq(item(C.markFavourite).enabled, false, "nothing selected: grey")
  T.eq(item(C.markFavourite).tip()[2], C.tipSelectAny, "with the reason")
  Lib.selectedId = mine
  item(C.markFavourite).pick()
  T.eq(Lists.IsFavourite(mine), true, "marked from More")
  T.eq(item(C.markFavourite), nil, "the item changes")
  item(C.removeFavourite).pick()
  T.eq(Lists.IsFavourite(mine), false, "removed from More")
end

-- stories that go away, are changed or copied
Lists.ToggleFavourite(mine)
ns.Own.Save("Mine", "a\nb\nc", mine)
T.eq(Lists.IsFavourite(mine), true, "an edited story keeps its mark")
ns.Own.Delete(mine)
T.eq(LMTYAS_DB.favourites[mine], nil, "a deleted one loses it")
Lists.ToggleFavourite("b:hogger")
local _, copy = ns.Own.Duplicate("b:hogger", {})
T.eq(Lists.IsFavourite(copy), false, "a copy is not a favourite")
Lists.ToggleFavourite("b:nothing")
T.eq(LMTYAS_DB.favourites["b:nothing"], nil, "an unknown id is not marked")
ns.Own.Delete(copy)

T.ok(P:State() ~= nil and #WowStub.calls == 0, "nothing was sent")
T.eq(#WowStub.errors, 0, "no errors")

return T.failures()
