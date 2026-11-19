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
  self.db = LMTYAS_DB
  ns.Events:Fire("DB_READY")
end
