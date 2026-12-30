local _, ns = ...
local Copy = ns.Copy
local Import = ns.Import
local trim = ns.Util.Trim

-- Saves what Write holds: one story, or all the stories of a backup.

-- The text is "%s" and the caller passes the finished sentence, so titles can never inject
-- format codes.
StaticPopupDialogs["LMTYAS_TITLE_CLASH"] = {
  text = "%s",
  button1 = Copy.replaceLabel,
  button2 = Copy.cancelLabel,
  button3 = Copy.saveAsNewLabel,
  OnAccept = function(_, data) Import:Commit("replace", data) end,
  OnAlt = function(_, data) Import:Commit("new", data) end,
  timeout = 0, whileDead = true, hideOnEscape = true,
}

-- Also returns the suits that are no race or faction, or nil when all are known.
function Import:CollectMeta()
  return ns.Share.Meta({
    zone = self.zoneBox:GetText(), tone = self.meta.tone, faction = self.meta.faction,
    suits = self.suitsBox:GetText(), tags = self.tagsBox:GetText(), summary = self.aboutBox:GetText(),
  })
end

local function store(mode, data)
  if mode == "replace" then return ns.Own.Save(data.title, data.source, data.otherId, data.meta) end
  if mode == "new" then return ns.Own.Save(ns.Own.UniqueTitle(data.title), data.source, nil, data.meta) end
  return ns.Own.Save(data.title, data.source, data.editingId, data.meta)
end

-- Drops the drafts that were just saved. The title question can be answered after the window moved on
-- to another story or the text was changed: only a draft that is exactly what was saved is dropped.
local function dropDrafts(data, savedId)
  if data.editingId == nil then
    if Import.SameFields(Import.newDraft, data.fields) then Import.newDraft = nil end
  elseif Import.SameFields(Import.editDrafts[data.editingId], data.fields) then
    Import.editDrafts[data.editingId] = nil
  end
  Import.editDrafts[savedId] = nil -- its text was just replaced, so an older unsaved edit is obsolete
end

function Import:Commit(mode, data)
  if type(data) ~= "table" then return end
  local ok, result = store(mode, data)
  if not ok then
    self.status:SetText(ns.Story.Sanitize(tostring(result[1] or Copy.importSaveFailed)))
    return
  end
  local record = ns.Own.Get(result)
  dropDrafts(data, result)
  -- The window is closed and emptied on the same condition.
  if self.editingId == data.editingId and Import.SameFields(Import.CaptureFields(), data.fields) then
    self.editingId, self.title = nil, nil
    Import.ApplyFields(data.editingId ~= nil and self.newDraft or nil)
    ns.LibraryUI:Open(result)
  end
  ns.Print(Copy.importSaved:format(ns.Story.Sanitize(record and record.title or data.title)))
  -- In chat, because the window has just closed.
  if data.unknownSuits then ns.Print(Copy.importSuitsUnknown:format(data.unknownSuits)) end
  self:UpdateInsertState()
end

-- Saves every story of the backup that can be saved. The plan was made again just now, because the
-- Library may have changed since it was shown. No id is passed, so nothing is ever replaced.
function Import:SaveAll()
  local first, saved, total = nil, 0, #self.plan
  for _, item in ipairs(self.plan) do
    if item.saveAs then
      local ok, id = ns.Own.Save(item.saveAs, item.source, nil, item.meta)
      if ok then
        first = first or id
        saved = saved + 1
      end
    end
  end
  if saved == 0 then return self:Refresh() end
  if self.editingId == nil then self.newDraft = nil end
  self.editingId, self.title = nil, nil
  Import.ApplyFields(self.newDraft)
  self:SetPlan(nil)
  ns.Print(saved == 1 and Copy.importManySavedOne:format(total - 1) or Copy.importManySaved:format(saved, total - saved))
  ns.LibraryUI:Open(first)
end

function Import:Save()
  local shown = self.plan and self.planSource
  self:Refresh()
  if self.plan then
    -- A text that was pasted a moment ago is shown first.
    if shown == self.planSource then self:SaveAll() end
    return
  end
  local res = self.last
  local title = trim(self.titleBox:GetText() or "")
  local source = self.box:GetText() or ""
  if not res or #res.errors > 0 or title == "" then return end
  local meta, unknownSuits = self:CollectMeta()
  local data = { title = title, source = source, meta = meta, unknownSuits = unknownSuits,
    editingId = self.editingId, fields = Import.CaptureFields() }
  local other = ns.Own.FindByTitle(title)
  if other and other ~= self.editingId then
    data.otherId = other
    ns.Util.Ask("LMTYAS_TITLE_CLASH", Copy.titleClash:format(ns.Story.Sanitize(title)), nil, data)
    return
  end
  self:Commit("direct", data)
end
