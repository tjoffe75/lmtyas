local _, ns = ...

-- Dungeons: the one a story belongs to, by its zones, and what the Library makes of it.
LMTYAS_DB, LMTYAS_CharDB = nil, nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local D, Cat, Lib = ns.Dungeons, ns.Catalog, ns.LibraryUI

local function nameOf(...)
  local d = D.Of({ ... })
  return d and d.name
end

-- ===== Names =====
T.eq(nameOf("Westfall", "The Deadmines"), "The Deadmines", "any of the zones")
T.eq(nameOf(" deadmines "), "The Deadmines", "without The, in any case")
T.eq(nameOf("Stormwind Stockade"), "The Stockade", "by its other name")
T.eq(nameOf("The Temple of Atal'Hakkar"), "Sunken Temple", "the client's name of the temple")
T.eq(nameOf("Westfall"), nil, "a zone is no dungeon")
T.eq(D.Of(nil), nil, "no zones")
T.eq(D.PlaceKey("Stormwind Stockade"), D.PlaceKey("the stockade"), "two names, one key")
T.eq(D.PlaceKey(nil), "", "no name, no key")

-- ===== Nearby =====
local entries = {
  { id = "a", title = "A", zones = { "Westfall" } },
  { id = "b", title = "B", zones = { "Westfall", "The Deadmines" } },
  { id = "c", title = "C", zones = { "Westfall", "Deadmines" } },
}
for _, e in ipairs(entries) do e.dungeon = D.Of(e.zones) end
local function nearby(zone)
  local out = {}
  for _, e in ipairs(Cat.Sort(Cat.InTab(entries, "nearby", { zone = zone }), "nearby")) do out[#out + 1] = e.id end
  return table.concat(out, ",")
end
T.eq(nearby("Westfall"), "b,c,a", "at the door: the dungeon's first, then the zone's")
T.eq(nearby("The Deadmines"), "b,c", "inside: only the dungeon's")

-- ===== The Library =====
WowStub.state.zone = "Westfall"
Lib:Open("b:defias")
Lib:SetTab("nearby")
T.eq(Lib.elements[1].id, "b:defias", "the story of the Deadmines is first in Westfall")
local row = WowStub.InitRows(Lib.list)[1]
T.ok(row.Line2:GetText():find("The Deadmines", 1, true), "its row names the dungeon")
Lib:SetTab("all")
Lib.state.q = "deadmines"
Lib:Refresh(true)
T.ok(Lib.counts.all >= 1, "a search finds a dungeon by its name")
WowStub.state.zone = nil
