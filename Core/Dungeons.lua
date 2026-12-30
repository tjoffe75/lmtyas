local _, ns = ...

-- The dungeons of WoW: Forever: which there are, where their door is and for what level. A story belongs
-- to a dungeon when it names it among its zones, so a teller's own story needs nothing more than that.
local Dungeons = {}
ns.Dungeons = Dungeons

-- { name, the zone of its door, the level it starts at, another name of it }
local LIST = {
  { "Hall of Thanes", "Ironforge", 13 },
  { "Ragefire Chasm", "Orgrimmar", 13 },
  { "Ruins of Lordaeron", "Tirisfal Glades", 15 },
  { "Wailing Caverns", "The Barrens", 17 },
  { "The Deadmines", "Westfall", 17 },
  { "Shadowfang Keep", "Silverpine Forest", 22 },
  { "Excavation Site: Wetlands", "Wetlands", 24, "Excavation Site" },
  { "Blackfathom Deeps", "Ashenvale", 24 },
  { "The Stockade", "Stormwind City", 24, "Stormwind Stockade" },
  { "City of Dalaran", "Alterac Mountains", 28 },
  { "Gnomeregan", "Dun Morogh", 29 },
  { "Razorfen Kraul", "The Barrens", 29 },
  { "Scarlet Monastery", "Tirisfal Glades", 33 },
  { "The Drowned City", "Stranglethorn Vale", 35 },
  { "Razorfen Downs", "The Barrens", 37 },
  { "Krol'dok Stronghold", "Riverglades", 40 },
  { "Uldaman", "Badlands", 41 },
  { "Zul'Farrak", "Tanaris", 44 },
  { "Maraudon", "Desolace", 46 },
  { "Alcaz Prison", "Dustwallow Marsh", 48 },
  { "Sunken Temple", "Swamp of Sorrows", 50, "The Temple of Atal'Hakkar" },
  { "Blackrock Depths", "Burning Steppes", 52 },
  { "Blackmaw Hold", "Azshara", 55 },
  { "Blackrock Spire", "Burning Steppes", 55 },
  { "Dire Maul", "Feralas", 55 },
  { "Scholomance", "Western Plaguelands", 58 },
  { "Shaper's Terrace", "Un'Goro Crater", 58 },
  { "Stratholme", "Eastern Plaguelands", 58 },
}

-- A place's name as it is compared: in any case, and "The Deadmines" is also "Deadmines".
local function plain(name)
  return (ns.Util.Trim(tostring(name or "")):lower():gsub("^the%s+", ""))
end

local byKey, otherNames = {}, {}
for i, d in ipairs(LIST) do
  local key = plain(d[1])
  byKey[key] = { name = d[1], zone = d[2], level = d[3], order = i }
  if d[4] then otherNames[plain(d[4])] = key end
end

-- The key of any place, a zone or a dungeon. Two names of one dungeon have the same.
function Dungeons.PlaceKey(name)
  local key = plain(name)
  return otherNames[key] or key
end

-- The first dungeon among a story's zones: { name, zone, level, order }, or nil. Never change it.
function Dungeons.Of(zones)
  for _, zone in ipairs(zones or {}) do
    local d = byKey[Dungeons.PlaceKey(zone)]
    if d then return d end
  end
end
