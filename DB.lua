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
  self.db = LMTYAS_DB
  -- Per-feature tables: reuse saved ones when they are tables; otherwise create fresh
  -- ones, attached to the saved data only when the schema is not newer than ours.
  local attach = LMTYAS_DB.schema <= SCHEMA
  for _, key in ipairs({ "ui", "minimap" }) do
    local t = LMTYAS_DB[key]
    if type(t) ~= "table" then
      t = {}
      if attach then LMTYAS_DB[key] = t end
    end
    self[key] = t
  end
  ns.Events:Fire("DB_READY")
end
