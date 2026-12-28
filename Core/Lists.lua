local _, ns = ...

-- The teller's own order in the Library: favourites, shared by the account, and Tonight, the list for
-- the evening, one per character (04.6 D-16..D-23). Ids only and no frames: nothing here loads or
-- sends a story. Every change fires LISTS_CHANGED.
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

Lists.TONIGHT_MAX = 50

-- { { id, told }, ... } in the teller's order. Read only.
function Lists.Tonight()
  return ns.DB.charDb.tonight
end

local function placeOf(id)
  for i, item in ipairs(Lists.Tonight()) do
    if item.id == id then return i, item end
  end
end
Lists.PlaceInTonight = placeOf

function Lists.AddTonight(id)
  if placeOf(id) or not ns.Player.StoryExists(id) then return end
  local list = Lists.Tonight()
  if #list >= Lists.TONIGHT_MAX then
    ns.Print(ns.Copy.tonightFull:format(Lists.TONIGHT_MAX))
    return
  end
  list[#list + 1] = { id = id }
  changed()
end

function Lists.RemoveTonight(id)
  local i = placeOf(id)
  if not i then return end
  table.remove(Lists.Tonight(), i)
  changed()
end

-- by: -1 is up, 1 is down.
function Lists.MoveTonight(id, by)
  local list = Lists.Tonight()
  local i = placeOf(id)
  if not i or not list[i + by] then return end
  list[i], list[i + by] = list[i + by], list[i]
  changed()
end

function Lists.ClearTonight()
  ns.DB.charDb.tonight = {}
  changed()
end

-- The first story still to tell that can be read, never the one that is loaded.
function Lists.NextTonight(loadedId)
  for _, item in ipairs(Lists.Tonight()) do
    if not item.told and item.id ~= loadedId and ns.Library[item.id] then return item.id end
  end
end

-- A tick is taken back only by the telling that set it: a story told earlier tonight stays told.
local tickedNow
ns.Events:On("STORY_TOLD", function(id, told)
  local _, item = placeOf(id)
  if not item then return end
  if told and not item.told then
    item.told, tickedNow = true, id
  elseif not told and tickedNow == id then
    item.told, tickedNow = nil, nil
  else
    tickedNow = nil
    return
  end
  changed()
end)

-- Saved data can be edited by hand: keep what is sound. A story that is there but could not be read
-- this session keeps its mark, as reading positions do. This file loads before Player, which draws the
-- prompter at login: the lists must be clean by then.
ns.Events:On("DB_READY", function()
  local favourites = ns.DB.favourites
  for id, on in pairs(favourites) do
    if on ~= true or not ns.Player.StoryExists(id) then favourites[id] = nil end
  end
  local good, seen = {}, {}
  for _, item in ipairs(Lists.Tonight()) do
    local id = type(item) == "table" and item.id
    if id and not seen[id] and #good < Lists.TONIGHT_MAX and ns.Player.StoryExists(id) then
      seen[id] = true
      good[#good + 1] = { id = id, told = item.told == true or nil }
    end
  end
  ns.DB.charDb.tonight = good
end)

ns.Events:On("LIBRARY_CHANGED", function(id)
  if id == nil or ns.Player.StoryExists(id) then return end
  if Lists.IsFavourite(id) then
    ns.DB.favourites[id] = nil
    changed()
  end
  Lists.RemoveTonight(id)
end)
