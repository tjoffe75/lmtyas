local _, ns = ...
local Import = ns.Import
local trim = ns.Util.Trim

-- What Write holds and has not saved. The window has one set of fields, so the unsaved new story and
-- unsaved edits of own stories are set aside while another story is shown. They are saved at logout
-- and /reload.
Import.newDraft = nil
Import.editDrafts = {} -- own story id -> fields
local FIELDS = { "title", "source", "zone", "tags", "suits", "summary", "tone", "faction" }

-- The raw box texts, so half-typed values survive too. literal is no field: it goes with source.
function Import.CaptureFields()
  return {
    literal = Import.literal,
    title = Import.titleBox:GetText() or "",
    source = Import.box:GetText() or "",
    zone = Import.zoneBox:GetText() or "",
    tags = Import.tagsBox:GetText() or "",
    suits = Import.suitsBox:GetText() or "",
    summary = Import.aboutBox:GetText() or "",
    tone = Import.meta.tone,
    faction = Import.meta.faction,
  }
end

function Import.RecordFields(record)
  local fields = ns.Share.Fields(record.meta)
  fields.title, fields.source, fields.literal = record.title, record.source, ns.Share.FirstLine(record.source)
  return fields
end

function Import.SameFields(a, b)
  if not a or not b then return false end
  for _, k in ipairs(FIELDS) do
    if a[k] ~= b[k] then return false end
  end
  return true
end

-- nil empties every field.
function Import.ApplyFields(f)
  f = f or {}
  Import.literal = f.literal
  Import.titleBox:SetText(f.title or "")
  Import.box:SetText(f.source or "")
  Import.zoneBox:SetText(f.zone or "")
  Import.tagsBox:SetText(f.tags or "")
  Import.suitsBox:SetText(f.suits or "")
  Import.aboutBox:SetText(f.summary or "")
  Import.meta.tone = f.tone
  Import.meta.faction = f.faction
  if Import.toneDropdown.GenerateMenu then Import.toneDropdown:GenerateMenu() end
  if Import.factionDropdown.GenerateMenu then Import.factionDropdown:GenerateMenu() end
  Import:UpdateDetails()
end

-- Sets aside what the page holds before another story takes its place. Also when it is hidden: only
-- Cancel throws an edit away.
function Import.SetAside()
  local id = Import.editingId
  if id == nil then
    Import.newDraft = Import.CaptureFields()
  else
    local record, now = ns.Own.Get(id), Import.CaptureFields()
    if record and not Import.SameFields(now, Import.RecordFields(record)) then Import.editDrafts[id] = now end
  end
end

-- SavedVariables are user-editable: a draft keeps only what its fields can hold.
local function cleanDraft(raw)
  if type(raw) ~= "table" then return nil end
  local fields = {}
  for _, k in ipairs(FIELDS) do
    local v = raw[k]
    if type(v) == "string" and #v <= Import.BOX_BYTES and trim(v) ~= "" then fields[k] = v end
  end
  if not ns.Story.TONE_SET[fields.tone or ""] then fields.tone = nil end
  if not ns.Story.FACTION_SET[fields.faction or ""] then fields.faction = nil end
  if next(fields) == nil then return nil end
  fields.literal = type(raw.literal) == "string" and raw.literal or nil
  for _, k in ipairs({ "title", "source", "zone", "tags", "suits", "summary" }) do fields[k] = fields[k] or "" end
  return fields
end

ns.RegisterEvent("PLAYER_LOGOUT", function()
  if not ns.DB.db then return end
  Import.SetAside()
  ns.DB.db.drafts = { new = cleanDraft(Import.newDraft), edits = Import.editDrafts }
end)

ns.Events:On("DB_READY", function()
  local saved = type(ns.DB.db.drafts) == "table" and ns.DB.db.drafts or {}
  Import.newDraft, Import.editDrafts = cleanDraft(saved.new), {}
  for id, raw in pairs(type(saved.edits) == "table" and saved.edits or {}) do
    if ns.Own.Get(id) then Import.editDrafts[id] = cleanDraft(raw) end
  end
  Import.editingId, Import.title = nil, nil
  Import.ApplyFields(Import.newDraft)
end)
