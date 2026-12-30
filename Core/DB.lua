local _, ns = ...

-- Saved data: LMTYAS_DB (account) and LMTYAS_CharDB (character). The rest of the addon uses the
-- tables below, never the globals, because a session may have to run on a copy.
ns.DB = {}
local DB = ns.DB

-- Raise the number when the format of either table changes, and add a step for both.
-- STEPS.<table>[n] changes data in place from number n to n + 1.
DB.SCHEMA = 1
DB.STEPS = { account = {}, char = {} }

local deepCopy = ns.Util.DeepCopy

-- A missing or impossible number means the first format.
local function schemaOf(data)
  local n = data.schema
  if type(n) ~= "number" or n ~= n or n < 1 then return 1 end
  return n
end

-- Returns an upgraded copy, or nil and the error. The data passed in is never changed.
function DB.Upgrade(data, target, steps)
  local new = deepCopy(data)
  for n = schemaOf(data), target - 1 do
    if not steps[n] then return nil, "no upgrade step from " .. tostring(n) end
    local ok, err = pcall(steps[n], new)
    if not ok then return nil, err end
    new.schema = n + 1
  end
  return new
end

-- Returns the table to use and, when it is only a copy for this session, why: "newer" | "failed".
local function open(saved, steps)
  -- SavedVariables are user-editable: never trust their shape.
  if type(saved) ~= "table" then return { schema = DB.SCHEMA } end
  local n = schemaOf(saved)
  if n > DB.SCHEMA then return deepCopy(saved), "newer" end
  if n < DB.SCHEMA then
    local new, err = DB.Upgrade(saved, DB.SCHEMA, steps)
    if new then return new end
    geterrorhandler()(err)
    return deepCopy(saved), "failed"
  end
  saved.schema = n
  return saved
end

-- Tells the teller when a table is only a copy for this session.
local function warn(why, charWhy)
  if why == "newer" then
    ns.Print(ns.Copy.dataNewer)
  elseif charWhy == "newer" then
    ns.Print(ns.Copy.dataNewerChar)
  end
  if why == "failed" or charWhy == "failed" then ns.Print(ns.Copy.dataFailed) end
end

local function fillChar(charDb)
  -- Reading position per story, per character.
  if type(charDb.positions) ~= "table" then charDb.positions = {} end
  -- Tonight: this character's list of stories for the evening, { { id, told }, ... }.
  if type(charDb.tonight) ~= "table" then charDb.tonight = {} end
  -- "Tell as" voice: auto, neutral or a race token (validated by Voice).
  if type(charDb.tellAs) ~= "string" then charDb.tellAs = "auto" end
end

function DB:Init()
  local db, why = open(LMTYAS_DB, DB.STEPS.account)
  if not why then LMTYAS_DB = db end
  local charDb, charWhy = open(LMTYAS_CharDB, DB.STEPS.char)
  if not charWhy then LMTYAS_CharDB = charDb end
  self.db, self.charDb = db, charDb
  self.sessionOnly = why ~= nil -- account data is a copy; nothing in it is saved
  warn(why, charWhy)

  fillChar(charDb)
  if db.seenWelcome ~= true then db.seenWelcome = false end
  for _, key in ipairs({ "ui", "minimap", "stories", "favourites", "hidden" }) do
    if type(db[key]) ~= "table" then db[key] = {} end
    self[key] = db[key]
  end
  -- Id allocator for own stories (u:<n>); must be a non-negative integer.
  local seq = db.storySeq
  if type(seq) ~= "number" or seq ~= seq or seq < 0 or seq ~= math.floor(seq) or seq == math.huge then
    db.storySeq = 0
  end
  ns.Events:Fire("DB_READY")
end
