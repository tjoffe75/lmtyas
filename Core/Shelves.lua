local _, ns = ...

-- The shelves of the Library: which one each story stands on, and which ones the teller has open.
-- No frames and no chat. Every story stands on exactly one shelf in each view.
local Shelves = {}
ns.Shelves = Shelves

local contains = ns.Util.Contains

-- Zones by the part of the world they are in. The keys are saved; their names are in Copy.
local REGIONS = {
  south = { "Stormwind City", "Stormwind", "Elwynn Forest", "Westfall", "Redridge Mountains", "Duskwood",
    "Stranglethorn Vale", "Deadwind Pass", "Swamp of Sorrows", "Blasted Lands" },
  khazModan = { "Ironforge", "Dun Morogh", "Loch Modan", "Wetlands", "Badlands", "Searing Gorge",
    "Burning Steppes", "Riverglades" },
  lordaeron = { "Undercity", "Tirisfal Glades", "Silverpine Forest", "Hillsbrad Foothills",
    "Alterac Mountains", "Arathi Highlands", "The Hinterlands", "Western Plaguelands", "Eastern Plaguelands" },
  northKalimdor = { "Darnassus", "Teldrassil", "Darkshore", "Ashenvale", "Azshara", "Felwood", "Moonglade",
    "Winterspring" },
  midKalimdor = { "Orgrimmar", "Thunder Bluff", "Durotar", "Mulgore", "The Barrens", "Stonetalon Mountains",
    "Desolace", "Dustwallow Marsh" },
  southKalimdor = { "Thousand Needles", "Feralas", "Tanaris", "Un'Goro Crater", "Silithus" },
}
local regionOf = {}
for region, zones in pairs(REGIONS) do
  for _, zone in ipairs(zones) do regionOf[ns.Dungeons.PlaceKey(zone)] = region end
end

-- A teller's own story may name only the dungeon.
local function regionFor(e)
  return regionOf[ns.Dungeons.PlaceKey(e.zone1)] or e.dungeon and regionOf[ns.Dungeons.PlaceKey(e.dungeon.zone)]
end

local LOW, MIDDLE = 29, 41 -- the levels where the next shelf of dungeons begins; their names say the same
local SHORT, MEDIUM = 3, 7 -- minutes; the names of the shelves say the same

-- shelfOf(entry) names one of `order`. Anything else goes on the last one.
local VIEWS = {
  region = {
    order = { "south", "khazModan", "lordaeron", "northKalimdor", "midKalimdor", "southKalimdor", "elsewhere", "any" },
    shelfOf = function(e) return e.zone1 and (regionFor(e) or "elsewhere") end,
  },
  dungeon = {
    order = { "low", "middle", "high", "none" },
    shelfOf = function(e)
      if not e.dungeon then return "none" end
      return e.dungeon.level < LOW and "low" or e.dungeon.level < MIDDLE and "middle" or "high"
    end,
  },
  -- The race a story suits first is the one it is about.
  people = {
    order = { "Human", "Dwarf", "Gnome", "NightElf", "Orc", "Troll", "Tauren", "Scourge", "Skyborne", "any" },
    shelfOf = function(e)
      for _, suit in ipairs(e.suits) do
        if ns.Voice.RACE_SET[suit] then return suit end
      end
    end,
  },
  mood = {
    order = { "humorous", "heroic", "mythic", "eerie", "tragic", "any" },
    shelfOf = function(e) return e.tone end,
  },
  length = {
    order = { "short", "medium", "long" },
    shelfOf = function(e)
      local minutes = ns.Catalog.Minutes(e.max or 0)
      return minutes <= SHORT and "short" or minutes <= MEDIUM and "medium" or "long"
    end,
  },
}
local BROKEN = "broken" -- before the others in every view

-- The views in the order the Library offers them. The last has no shelves: all stories by title.
Shelves.VIEWS = { "region", "dungeon", "people", "mood", "length", "title" }

-- { { key, name, items }, ... } without the empty ones, or one group with items only.
function Shelves.Group(entries, by)
  local view = VIEWS[by]
  if not view then return { { items = ns.Catalog.Sort(entries) } } end
  local known, items = { [BROKEN] = true }, {}
  for _, shelf in ipairs(view.order) do known[shelf] = true end
  for _, e in ipairs(entries) do
    local shelf = e.broken and BROKEN or view.shelfOf(e)
    if not known[shelf] then shelf = view.order[#view.order] end
    items[shelf] = items[shelf] or {}
    table.insert(items[shelf], e)
  end
  local groups = {}
  local function add(shelf, name)
    if items[shelf] then
      groups[#groups + 1] = { key = by .. ":" .. shelf, name = name, items = ns.Catalog.Sort(items[shelf]) }
    end
  end
  add(BROKEN, ns.Copy.shelfBroken)
  for _, shelf in ipairs(view.order) do add(shelf, ns.Copy.shelves[by][shelf]) end
  return groups
end

-- What the teller chose, shared by the account: { by = view, open = { [key] = true } }.
local function saved()
  return ns.DB.ui.shelves
end

function Shelves.By()
  return saved().by
end

function Shelves.SetBy(by)
  saved().by = by
end

function Shelves.IsOpen(key)
  return saved().open[key] == true
end

function Shelves.SetOpen(key, open)
  saved().open[key] = open or nil
end

local function isShelf(key)
  local by, shelf = tostring(key):match("^(%a+):(%a+)$")
  if not VIEWS[by] then return false end
  return shelf == BROKEN or contains(VIEWS[by].order, shelf)
end

-- Saved data can be edited by hand: keep what is sound.
ns.Events:On("DB_READY", function()
  local ui = ns.DB.ui
  local old = type(ui.shelves) == "table" and ui.shelves or {}
  local new = { by = contains(Shelves.VIEWS, old.by) and old.by or Shelves.VIEWS[1], open = {} }
  for key, open in pairs(type(old.open) == "table" and old.open or {}) do
    if open == true and isShelf(key) then new.open[key] = true end
  end
  ui.shelves = new
end)
