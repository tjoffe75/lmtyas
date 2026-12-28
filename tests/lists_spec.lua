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
-- the ids on screen, sorted
local function listed()
  local out = {}
  for _, e in ipairs(Lib.elements) do out[#out + 1] = e.id end
  table.sort(out)
  return table.concat(out, " ")
end
local function rowOf(id)
  for _, row in ipairs(WowStub.InitRows(Lib.list)) do if row.storyId == id then return row end end
end

-- ===== Saved favourites =====
T.eq(key(LMTYAS_DB.favourites), "b:starter " .. GHOST, "sound marks are kept, the rest goes")
T.eq(LMTYAS_DB.schema, 1, "the data format is the same")

-- ===== The Nearby tab =====
T.eq(Cat.InZone({ zones = { "Westfall", "Duskwood" } }, " duskwood "), true, "second zone, any case, spaces")
T.eq(Cat.InZone({ zones = { "" } }, ""), false, "no zone name matches nothing")
T.eq(Cat.InZone({}, "Duskwood"), false, "no zones")

do
  local entries = Cat.Entries({})
  local zones = Cat.Zones(entries)
  T.ok(#zones >= 10, "the bundled stories have zones")
  Lib:Open()
  WowStub.Click(Lib.tabs.nearby)
  for _, z in ipairs(zones) do
    zone(z)
    local want = {}
    for _, e in ipairs(entries) do if Cat.InZone(e, z) then want[#want + 1] = e.id end end
    table.sort(want)
    T.eq(listed(), table.concat(want, " "), "stories for " .. z)
    T.eq(Lib.tabs.nearby:GetText(), "Nearby " .. ns.Style.DIM_CODE .. #want .. "|r", "counted for " .. z)
  end
end

-- follows the teller
do
  zone("Westfall")
  local west = listed()
  zone("Duskwood", "ZONE_CHANGED")
  T.ok(listed() ~= west, "follows the teller")
  T.eq(Lib.list._retained, true, "and keeps the scroll place")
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
  T.eq(listed(), west, "opening reads the zone, on the same tab")
  T.eq(Lib.list._retained, false, "and starts at the top")
  zone("Nowhere")
  T.eq(Lib.elements[1].hint, "No stories for Nowhere.", "no story for the place")
  zone("")
  T.eq(Lib.elements[1].hint, C.noNearby, "no zone name")
  zone("Westfall")
  Lib.searchBox:SetText("zzzz")
  Lib.state.q = "zzzz"
  Lib:Refresh(true)
  T.eq(Lib.elements[1].hint, C.noMatch, "search applies on the tab")
  Lib:ClearFilters()
end

-- an own story
do
  local _, id = ns.Own.Save("Home", "a", nil, { zones = { "Elwynn Forest", "tanaris" } })
  zone("Tanaris")
  T.ok((" " .. listed() .. " "):find(" " .. id .. " ", 1, true), "own stories count, with their second zone")
  ns.Own.Delete(id)
  zone(nil)
  Lib:SetTab("all")
end

-- ===== Favourites =====
local _, mine = ns.Own.Save("Mine", "a\nb")
local fired = 0
ns.Events:On("LISTS_CHANGED", function() fired = fired + 1 end)

do
  Lib.selectedId = "b:defias"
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
  T.eq(Lib.selectedId, "b:defias", "a click on the star does not select")
  T.eq(row.Star:GetScript("OnDoubleClick"), nil, "nor open")
  T.eq(Lib.list._retained, true, "the list stays where it is")
  row = rowOf(mine)
  T.eq(row.Star:IsShown(), true, "a set star always shows")
  T.eq(row.Star.Icon._atlas, "auctionhouse-icon-favorite", "filled")
  WowStub.Enter(row.Star)
  T.eq(GameTooltip.lines[2], "Click to remove the mark.", "tooltip of a set star")
  T.eq(rowOf("b:hogger").Star:IsShown(), false, "others have none")
  Lib.selectedId = "b:hogger"
  T.eq(rowOf("b:hogger").Star:IsShown(), false, "nor the chosen one: its page has a star")
  row = rowOf("b:hogger")
  WowStub.Enter(row)
  T.eq(row.Star.Icon._atlas, "auctionhouse-icon-favorite-off", "hollow")
  T.eq(row.Minutes:IsShown(), false, "in place of the minutes")
  WowStub.Leave(row)
  T.eq(row.Minutes:IsShown(), true, "which come back")
  Lib.state.groupBy = "zone"
  Lib:Refresh()
  local header = WowStub.InitRows(Lib.list)[1]
  WowStub.Enter(header)
  T.eq(header.Star:IsShown(), false, "headers have none")
  -- a row that is used again for a header
  Lib.view._init(row, { header = "x" })
  T.eq(row.Star:IsShown(), false, "a reused row drops it")
  T.eq(row.Minutes:IsShown(), false, "and the minutes")
  Lib.state.groupBy = "none"
  Lib:Refresh()
end

-- the tab
do
  WowStub.Click(Lib.tabs.favourites)
  T.eq(listed(), "b:starter " .. mine, "only favourites, of those that can be listed")
  Lib.state.tone = "nonsense"
  Lib:Refresh(true)
  T.eq(Lib.elements[1].hint, C.noMatch, "hidden by a filter: the usual text")
  Lib.state.tone = nil
  for _, id in ipairs({ "b:starter", mine, GHOST }) do Lists.ToggleFavourite(id) end
  T.eq(Lib.elements[1].hint, C.noFavourites, "no favourites at all")
  Lib:SetTab("all")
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
