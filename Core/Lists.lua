local _, ns = ...

-- The teller's own order in the Library: favourites, shared by the account (04.6 D-19..D-22).
-- Ids only, no frames and no chat. Every change fires LISTS_CHANGED.
local Lists = {}
ns.Lists = Lists

local function changed()
  ns.Events:Fire("LISTS_CHANGED")
end

function Lists.IsFavourite(id)
  return ns.DB.favourites[id] == true
end

function Lists.HasFavourites()
  return next(ns.DB.favourites) ~= nil
end

function Lists.ToggleFavourite(id)
  if not ns.Player.StoryExists(id) then return end
  local favourites = ns.DB.favourites
  favourites[id] = not favourites[id] or nil
  changed()
end

-- Saved data can be edited by hand: keep what is sound. A story that is there but could not be read
-- this session keeps its mark, as reading positions do.
ns.Events:On("DB_READY", function()
  local favourites = ns.DB.favourites
  for id, on in pairs(favourites) do
    if on ~= true or not ns.Player.StoryExists(id) then favourites[id] = nil end
  end
end)

ns.Events:On("LIBRARY_CHANGED", function(id)
  if id == nil or ns.Player.StoryExists(id) then return end
  if Lists.IsFavourite(id) then
    ns.DB.favourites[id] = nil
    changed()
  end
end)
