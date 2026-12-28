local _, ns = ...

-- Own-story store: account-wide records in LMTYAS_DB.stories keyed "u:<n>". Only the source
-- text is saved; the story graph is re-parsed and validated at every login (D-19, D-25).
local Own = {}
ns.Own = Own

Own.MAX_STORIES = 100
Own.broken = {} -- [id] = first error of a saved story that no longer parses

local trim = ns.Util.Trim

local finite = ns.Util.Finite

function Own.IsOwnId(id)
  return type(id) == "string" and id:match("^u:%d+$") ~= nil
end

-- SavedVariables are user-editable: check every field of a record before trusting it.
local function validShape(id, r)
  local S = ns.Story
  return type(r) == "table" and Own.IsOwnId(id) and r.id == id
    and type(r.title) == "string" and #r.title >= 1 and #r.title <= S.TITLE_MAX
    and type(r.source) == "string" and #r.source <= S.MAX_SOURCE_BYTES
    and finite(r.created) and finite(r.modified)
end

local function sortedIds()
  local ids = {}
  for k in pairs(ns.DB.stories) do
    if type(k) == "string" then ids[#ids + 1] = k end
  end
  table.sort(ids)
  return ids
end

local function firstOf(list)
  return ns.Story.Sanitize(tostring(list and list[1] or "unknown error"))
end

function Own.RegisterAll()
  local S = ns.Story
  for id in pairs(ns.Library) do
    if Own.IsOwnId(id) then ns.Library[id] = nil end
  end
  Own.broken = {}
  local skipped = 0
  for k in pairs(ns.DB.stories) do
    if type(k) ~= "string" then skipped = skipped + 1 end
  end
  for _, id in ipairs(sortedIds()) do
    local r = ns.DB.stories[id]
    if validShape(id, r) then
      r.meta = S.CleanMeta(r.meta) -- tampered metadata is cleaned in place, never an error
      local story, errs = ns.Parse.ToStory(r)
      local verrs
      if story then
        local ok
        ok, verrs = S.Validate(story)
        if ok then
          story.title = S.Sanitize(story.title)
          ns.Library[id] = story
        else
          story = nil
        end
      end
      if not story then Own.broken[id] = firstOf(errs or verrs) end
    else
      skipped = skipped + 1
    end
  end
  if skipped > 0 then
    ns.Print(ns.Copy.storiesSkipped:format(skipped))
  end
  ns.Events:Fire("LIBRARY_CHANGED", nil)
end
ns.Events:On("DB_READY", Own.RegisterAll)

function Own.Get(id)
  if not Own.IsOwnId(id) then return nil end
  local r = ns.DB.stories[id]
  if validShape(id, r) then return r end
  return nil
end

function Own.List()
  local out = {}
  for _, id in ipairs(sortedIds()) do
    local r = ns.DB.stories[id]
    if validShape(id, r) then
      out[#out + 1] = { id = id, title = ns.Story.Sanitize(r.title), modified = r.modified, broken = Own.broken[id] }
    end
  end
  table.sort(out, function(a, b)
    if a.modified ~= b.modified then return a.modified > b.modified end
    return a.id < b.id
  end)
  return out
end

-- Titles are the same when they differ only in case or in space around them.
function Own.TitleKey(title)
  return trim(tostring(title)):lower()
end
local key = Own.TitleKey

function Own.FindByTitle(title)
  local want = key(title)
  for _, id in ipairs(sortedIds()) do
    local r = ns.DB.stories[id]
    if validShape(id, r) and key(r.title) == want then return id end
  end
  return nil
end

-- taken: a set of title keys to look in instead of the saved stories.
function Own.UniqueTitle(title, taken)
  local function used(t)
    if taken then return taken[key(t)] end
    return Own.FindByTitle(t)
  end
  local base = trim(ns.Story.Sanitize(title))
  if not used(base) then return base end
  local n = 2
  while true do
    local suffix = " (" .. n .. ")"
    local candidate = ns.Util.CutBytes(base, ns.Story.TITLE_MAX - #suffix) .. suffix
    if not used(candidate) then return candidate end
    n = n + 1
  end
end

-- How many saved stories count towards the limit; damaged ones do too.
function Own.Count()
  local count = 0
  for _ in pairs(ns.DB.stories) do count = count + 1 end
  return count
end

-- Returns true, id on success; false, { message... } when nothing was stored.
-- meta nil clears metadata on replace, because the import window always passes its current fields.
function Own.Save(title, source, replaceId, meta)
  local S = ns.Story
  if type(title) ~= "string" then title = "" end
  title = trim(S.Sanitize(title))
  if title == "" then return false, { "Give the story a title." } end
  if #title > S.TITLE_MAX then
    return false, { "The title is too long (" .. S.TITLE_MAX .. " bytes max)." }
  end
  if type(source) ~= "string" then return false, { "There is no story text." } end
  local res = ns.Parse.Run(source)
  if #res.errors > 0 then return false, ns.Parse.FormatErrors(res) end

  local stories = ns.DB.stories
  local old = Own.IsOwnId(replaceId) and type(stories[replaceId]) == "table" and stories[replaceId] or nil
  local id = old and replaceId or nil
  if not id then
    if Own.Count() >= Own.MAX_STORIES then
      return false, { "You have " .. Own.MAX_STORIES .. " stories; delete one first." }
    end
    local db = ns.DB.db
    local n = (finite(db.storySeq) and db.storySeq or 0) + 1
    while stories["u:" .. n] ~= nil do n = n + 1 end
    id = "u:" .. n
    db.storySeq = n
  end

  local now = time()
  local record = {
    id = id, title = title, source = source,
    created = old and finite(old.created) and old.created or now,
    modified = math.max(now, (old and finite(old.modified) and old.modified or 0) + 1),
    meta = S.CleanMeta(meta),
  }
  local story, errs = ns.Parse.ToStory(record)
  if not story then return false, errs end
  stories[id] = record
  ns.Library[id] = story
  Own.broken[id] = nil
  ns.Events:Fire("LIBRARY_CHANGED", id)
  return true, id
end

Own.COPY_SUFFIX = " (copy)"

-- Copies a bundled story into the teller's own stories as editable markup, frozen to ctx's voice.
-- Reads the bundled story only; never mutates it.
function Own.Duplicate(id, ctx)
  if type(id) ~= "string" or Own.IsOwnId(id) or type(ns.Library[id]) ~= "table" then
    return false, { "Only bundled stories can be duplicated." }
  end
  local story = ns.Library[id]
  local src = ns.Parse.Serialize(story, ctx)
  local title = Own.UniqueTitle(story.title .. Own.COPY_SUFFIX)
  return Own.Save(title, src, nil, ns.Parse.MetaFields(story.meta))
end

function Own.Delete(id)
  if not Own.IsOwnId(id) or ns.DB.stories[id] == nil then return false end
  ns.DB.stories[id] = nil
  ns.Library[id] = nil
  Own.broken[id] = nil
  ns.Events:Fire("LIBRARY_CHANGED", id)
  return true
end
