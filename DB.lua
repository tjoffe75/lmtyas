local _, ns = ...

ns.DB = {}

local SCHEMA = 1

function ns.DB:Init()
  -- SavedVariables are user-editable: never trust their shape.
  if type(LMTYAS_DB) ~= "table" then
    LMTYAS_DB = {}
  end
  if type(LMTYAS_DB.schema) ~= "number" then
    LMTYAS_DB.schema = SCHEMA
  end
  if LMTYAS_DB.schema > SCHEMA then
    print("lmtyas: saved data is from a newer version; it was left unchanged.")
  end
  if type(LMTYAS_CharDB) ~= "table" then
    LMTYAS_CharDB = {}
  end
  self.charDb = LMTYAS_CharDB
  -- Reading position per story, per character (D-23, D-25).
  if type(LMTYAS_CharDB.positions) ~= "table" then
    LMTYAS_CharDB.positions = {}
  end
  -- "Tell as" voice: auto, neutral or a race token (validated by Voice, D-05).
  if type(LMTYAS_CharDB.tellAs) ~= "string" then
    LMTYAS_CharDB.tellAs = "auto"
  end
  self.db = LMTYAS_DB
  -- Per-feature tables: reuse saved ones when they are tables; otherwise create fresh
  -- ones, attached to the saved data only when the schema is not newer than ours.
  local attach = LMTYAS_DB.schema <= SCHEMA
  if attach and LMTYAS_DB.seenWelcome ~= true then LMTYAS_DB.seenWelcome = false end
  for _, key in ipairs({ "ui", "minimap", "stories" }) do
    local t = LMTYAS_DB[key]
    if type(t) ~= "table" then
      t = {}
      if attach then LMTYAS_DB[key] = t end
    end
    self[key] = t
  end
  -- Id allocator for own stories (u:<n>); must be a non-negative integer.
  local seq = LMTYAS_DB.storySeq
  if attach and (type(seq) ~= "number" or seq ~= seq or seq < 0 or seq ~= math.floor(seq) or seq == math.huge) then
    LMTYAS_DB.storySeq = 0
  end
  ns.Events:Fire("DB_READY")
end
