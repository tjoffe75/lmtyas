local _, ns = ...

-- Saved data: LMTYAS_DB (account) and LMTYAS_CharDB (character). The rest of the addon uses the
-- tables below, never the globals, because a session may have to run on a copy.
ns.DB = {}
local DB = ns.DB

-- Raise the number when the format of either table changes, and add a step for both.
-- STEPS.<table>[n] changes data in place from number n to n + 1.
DB.SCHEMA = 1
DB.STEPS = { account = {}, char = {} }

local MESSAGES = {
  newer = "lmtyas: saved data is from a newer version of lmtyas. It is left unchanged, and changes you make now are not saved.",
  newerChar = "lmtyas: this character's reading positions are from a newer version of lmtyas. They are left unchanged, and changes to them are not saved.",
  failed = "lmtyas: saved data could not be updated. It is left unchanged, and changes you make now are not saved.",
}

local function deepCopy(v, seen)
  if type(v) ~= "table" then return v end
  if seen[v] then return seen[v] end
  local out = {}
  seen[v] = out
  for k, x in pairs(v) do out[deepCopy(k, seen)] = deepCopy(x, seen) end
  return out
end

-- A missing or impossible number means the first format.
local function schemaOf(data)
  local n = data.schema
  if type(n) ~= "number" or n ~= n or n < 1 then return 1 end
  return n
end

-- Returns an upgraded copy, or nil and the error. The data passed in is never changed.
function DB.Upgrade(data, target, steps)
  local new = deepCopy(data, {})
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
  if n > DB.SCHEMA then return deepCopy(saved, {}), "newer" end
  if n < DB.SCHEMA then
    local new, err = DB.Upgrade(saved, DB.SCHEMA, steps)
    if new then return new end
    geterrorhandler()(err)
    return deepCopy(saved, {}), "failed"
  end
  saved.schema = n
  return saved
end

function DB:Init()
  local db, why = open(LMTYAS_DB, DB.STEPS.account)
  if not why then LMTYAS_DB = db end
  local charDb, charWhy = open(LMTYAS_CharDB, DB.STEPS.char)
  if not charWhy then LMTYAS_CharDB = charDb end
  self.db, self.charDb = db, charDb
  self.sessionOnly = why ~= nil -- account data is a copy; nothing in it is saved

  if why == "newer" then
    print(MESSAGES.newer)
  elseif charWhy == "newer" then
    print(MESSAGES.newerChar)
  end
  if why == "failed" or charWhy == "failed" then print(MESSAGES.failed) end

  -- Reading position per story, per character (D-23, D-25).
  if type(charDb.positions) ~= "table" then charDb.positions = {} end
  -- "Tell as" voice: auto, neutral or a race token (validated by Voice, D-05).
  if type(charDb.tellAs) ~= "string" then charDb.tellAs = "auto" end
  if db.seenWelcome ~= true then db.seenWelcome = false end
  for _, key in ipairs({ "ui", "minimap", "stories" }) do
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
