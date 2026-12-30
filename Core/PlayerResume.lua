local _, ns = ...
local Player, Cursor = ns.Player, ns.Cursor

-- Loads a story, and finds the place where the teller left it, also when the story has changed since.

local function isWhole(v)
  return type(v) == "number" and v == math.floor(v)
end

local function textOrNil(v)
  return v == nil or type(v) == "string"
end

-- Saved answers: a list without gaps, of option numbers that a question can have.
local function validPicks(list)
  if list == nil then return true end
  if type(list) ~= "table" then return false end
  local n = 0
  for k, v in pairs(list) do
    if type(k) ~= "number" or not isWhole(v) or v < 1 or v > ns.Story.MAX_OPTIONS then return false end
    n = n + 1
  end
  return n <= ns.Story.MAX_PICKS and n == #list
end

local function validRecord(r)
  if type(r) ~= "table" then return false end
  if type(r.storyId) ~= "string" or not ns.Library[r.storyId] then return false end
  if type(r.fp) ~= "number" then return false end
  if not isWhole(r.index) or r.index < 1 then return false end
  if not textOrNil(r.kind) or not textOrNil(r.text) or not textOrNil(r.token) then return false end
  if r.kind ~= nil and not (ns.Story.KINDS[r.kind] or r.kind == "choice") then return false end
  return validPicks(r.picks)
end

-- The story is as it was, and the record's row is still one that is told or answered.
local function unchanged(r)
  local i = r.index
  if r.fp ~= Cursor.fingerprint or i > #Cursor.rows + 1 then return false end
  if i == #Cursor.rows + 1 then return true end -- the story was finished
  return Cursor.IsPlace(Cursor.rows[i]) and (r.kind == nil or Cursor.rows[i].kind == r.kind)
end

-- Where the record's line stands in a story that was changed: the nearest row with the same content.
local function findAgain(r)
  local i, best = r.index, nil
  for j, row in ipairs(Cursor.rows) do
    if Cursor.IsPlace(row) and row.kind == r.kind and row.text == r.text and row.token == r.token
      and (not best or math.abs(j - i) < math.abs(best - i)) then
      best = j
    end
  end
  if best then return best end
  -- The line itself was rewritten and nothing else came or went: it still stands where it stood.
  if r.total == #Cursor.rows and Cursor.rows[i] and Cursor.IsPlace(Cursor.rows[i]) and Cursor.rows[i].kind == r.kind then return i end
  return nil
end

-- Loads the record's story and puts the cursor back; remaps by row content when the story
-- changed. Returns "same" | "updated" | "changed". The record must be valid.
local function restore(r)
  local saved = Cursor.CopyList(r.picks or {})
  if Cursor.Load(ns.Library[r.storyId], saved) < #saved then
    -- A saved pick no longer resolves: start from the beginning.
    Cursor.Load(ns.Library[r.storyId], {})
    return "changed"
  end
  if unchanged(r) then
    Cursor.index = r.index
    Cursor.Settle()
    return "same"
  end
  local i = findAgain(r)
  if not i then return "changed" end
  Cursor.index = i
  Cursor.Settle()
  return "updated"
end

local function positionRecord(storyId)
  local cdb = ns.DB and ns.DB.charDb
  local r = cdb and type(cdb.positions) == "table" and cdb.positions[storyId]
  if validRecord(r) and r.storyId == storyId then return r end
  return nil
end

-- Saves and announces where the cursor landed when a story was put on screen.
local function announce(notice, cause)
  local st = Player:State()
  ns.Events:Fire("CURSOR_CHANGED", st, notice and { notice = notice, pos = st.pos } or nil, cause)
  if notice == "updated" or notice == "changed" then
    ns.Events:Fire("RESUME_NOTICE", notice, st.pos)
  end
  return true
end

-- opts.resume: continue where this story was left; a finished story starts over.
function Player:Load(storyId, opts)
  local s = ns.Library[storyId]
  if not s then return false end
  Cursor.EndRehearsal()
  local notice
  local r = opts and opts.resume and positionRecord(storyId)
  if r then
    notice = restore(r)
    if Cursor.index > #Cursor.rows then
      Cursor.Load(s)
      notice = nil
    end
  else
    Cursor.Load(s)
  end
  Cursor.Save()
  return announce(notice, "load")
end

-- The loaded story object was replaced (edited own story): keep the place when possible.
function Player:Reload()
  if not Cursor.story then return false end
  local s = ns.Library[Cursor.story.id]
  if not s then return false end
  Cursor.EndRehearsal()
  local cdb = ns.DB and ns.DB.charDb
  local r = positionRecord(Cursor.story.id)
  if not r and cdb and validRecord(cdb.resume) and cdb.resume.storyId == Cursor.story.id then r = cdb.resume end
  local notice = "none"
  if r then
    notice = restore(r)
  else
    Cursor.Load(s)
  end
  Cursor.Save()
  return announce(notice, "resume")
end

-- { pos, finished } of a story's saved reading position (pos = lines told so far), or nil when it has none.
function Player:PositionOf(id)
  local r = positionRecord(id)
  if not r then return nil end
  local pos = type(r.pos) == "number" and r.pos >= 0 and r.pos or 0
  local finished = r.done == true
  -- The stored ordinal is the line the cursor rests on; lines told are one fewer until the end.
  if not finished then pos = math.max(0, pos - 1) end
  return { pos = pos, finished = finished }
end

-- True for a story that is there, also when it could not be read this session: an own story with
-- a saved record, or a shipped story that failed to register.
function Player:StoryExists(id)
  if type(id) ~= "string" then return false end
  if ns.Library[id] then return true end
  if ns.DB.stories and ns.DB.stories[id] ~= nil then return true end
  for _, f in ipairs(ns.Story.loadFailures) do
    if f.id == id then return true end
  end
  return false
end

-- Restores the saved position. An unreadable story keeps its record: the default story
-- takes its place on screen, but is not saved until the teller moves in it.
function Player:Resume()
  Cursor.EndRehearsal()
  local cdb = ns.DB and ns.DB.charDb
  local r = cdb and cdb.resume
  local notice = "none"
  local unreadable = type(r) == "table" and Player:StoryExists(r.storyId) and not ns.Library[r.storyId]
  if validRecord(r) then
    notice = restore(r)
  else
    local def = ns.Library[ns.DEFAULT_STORY_ID]
    if not def then
      -- Default story missing (failed validation / file removed): show the UI's
      -- "No story loaded" state instead of throwing on every login.
      Cursor.story, Cursor.rows, Cursor.index = nil, {}, 1
      ns.Events:Fire("CURSOR_CHANGED", Player:State(), nil, "resume")
      return false
    end
    Cursor.Load(def)
  end
  if not unreadable then Cursor.Save() end
  return announce(notice, "resume")
end

ns.Events:On("DB_READY", function()
  local cdb = ns.DB.charDb
  if cdb and type(cdb.positions) == "table" then
    for k in pairs(cdb.positions) do
      if not Player:StoryExists(k) then cdb.positions[k] = nil end
    end
  end
  Player:Resume()
end)

-- Library edits. id-less events (login registration) are handled by DB_READY/Resume.
ns.Events:On("LIBRARY_CHANGED", function(id)
  local cdb = ns.DB and ns.DB.charDb
  if id == nil then return end
  if ns.Library[id] == nil and cdb and type(cdb.positions) == "table" then
    cdb.positions[id] = nil
  end
  if not Cursor.story then return end
  if ns.Library[Cursor.story.id] == nil then
    if ns.Library[ns.DEFAULT_STORY_ID] then Player:Load(ns.DEFAULT_STORY_ID) end
  elseif ns.Library[Cursor.story.id] ~= Cursor.story then
    Player:Reload()
  end
end)
