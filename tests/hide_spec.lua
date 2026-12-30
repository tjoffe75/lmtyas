local _, ns = ...

-- Bundled stories can be hidden from the Library and shown again; own stories are deleted.
local HOGGER, STALVAN = "b:hogger", "b:stalvan"
LMTYAS_DB = {
  schema = 1, storySeq = 1, stories = { ["u:1"] = { id = "u:1", title = "Mine", source = "a", created = 1, modified = 1 } },
  hidden = { [HOGGER] = true, ["b:gone"] = true, ["u:1"] = true, [STALVAN] = "yes", [5] = true },
}
LMTYAS_CharDB = { schema = 1, tonight = { { id = HOGGER }, { id = STALVAN } } }
WowStub.Fire("ADDON_LOADED", "lmtyas")
ns.Shelves.SetBy("title") -- one plain list; tests/shelves_spec.lua has the shelves

local Lib, Lists, C = ns.LibraryUI, ns.Lists, ns.Copy

local function entry(id)
  for i, e in ipairs(Lib.elements) do if e.id == id then return e, i end end
end
local function showHidden()
  for _, item in ipairs(WowStub.OpenMenu(Lib.filterButton)) do
    if item.text == C.showHidden then return item end
  end
end

-- ===== Saved data =====
do
  local ids = {}
  for id in pairs(LMTYAS_DB.hidden) do ids[#ids + 1] = tostring(id) end
  T.eq(table.concat(ids, " "), HOGGER, "sound marks are kept, the rest goes")
  T.eq(#Lists.Tonight(), 1, "a story hidden by another character leaves Tonight")
  T.eq(Lists.Tonight()[1].id, STALVAN, "the others stay")
end

-- ===== Off the list =====
Lib:Open()
T.eq(entry(HOGGER), nil, "a hidden story is not listed")
local shown = Lib.counts.all
Lib.searchBox:SetText("Hogger of the Riverpaw")
Lib.state.q = "Hogger of the Riverpaw"
Lib:Refresh(true)
T.eq(entry(HOGGER), nil, "nor found")
Lib:ClearFilters()

-- ===== The button =====
do
  local _, at = entry(STALVAN)
  local after = Lib.elements[at + 1].id
  Lib:Select(STALVAN)
  Lists.ToggleFavourite(STALVAN)
  T.eq(Lib.removeButton:GetText(), "Hide", "a bundled story can be hidden")
  WowStub.Click(Lib.removeButton)
  T.eq(LMTYAS_DB.hidden[STALVAN], true, "saved at once")
  T.eq(entry(STALVAN), nil, "it leaves the list")
  T.eq(Lib.counts.all, shown - 1, "and the count")
  T.eq(Lib.counts.favourites, 0, "also on the other tabs")
  T.eq(#Lists.Tonight(), 0, "and Tonight")
  T.eq(Lib.selectedId, after, "the story that took its place is chosen")
  T.ok(ns.Library[STALVAN] ~= nil, "the story itself is still there")
end

-- ===== Shown again =====
do
  local item = showHidden()
  T.ok(item ~= nil, "the Filter menu can show hidden stories")
  item.pick()
  local e = entry(STALVAN)
  T.eq(e.hidden, true, "it is listed")
  for _, row in ipairs(WowStub.InitRows(Lib.list)) do
    if row.storyId == STALVAN then T.eq(row.Line2:GetText():find("Hidden", 1, true), 1, "and says so") end
  end
  T.eq(ns.Catalog.Pick({ e }), nil, "Pick for me does not choose it")
  Lib:Select(STALVAN)
  T.eq(Lib.removeButton:GetText(), "Show again", "the button brings it back")
  WowStub.Click(Lib.removeButton)
  T.eq(LMTYAS_DB.hidden[STALVAN], nil, "no longer hidden")
  T.eq(Lib.selectedId, STALVAN, "still chosen")
  T.eq(entry(STALVAN).favourite, true, "its star was kept")
  Lists.AddTonight(HOGGER)
  T.eq(LMTYAS_DB.hidden[HOGGER], nil, "adding it to Tonight also brings it back")
  T.eq(showHidden(), nil, "nothing hidden: the choice is gone")
  T.eq(Lib.state.hidden, false, "and off")
end

-- ===== Own stories are deleted, not hidden =====
do
  Lists.ToggleHidden("u:1")
  T.eq(LMTYAS_DB.hidden["u:1"], nil, "an own story is not hidden")
  Lists.ToggleHidden("b:nothing")
  T.eq(LMTYAS_DB.hidden["b:nothing"], nil, "nor an unknown one")
  Lib:Select("u:1")
  WowStub.Click(Lib.removeButton)
  T.eq(WowStub.popupArgs[#WowStub.popupArgs].name, "LMTYAS_DELETE", "Delete asks first")
  T.ok(ns.Own.Get("u:1") ~= nil, "nothing deleted yet")
  ns.Own.Delete("u:1")
end

-- ===== Selecting a hidden story, and everything hidden =====
do
  Lists.ToggleHidden(HOGGER)
  Lib:Select(HOGGER)
  T.eq(Lib.selectedId, HOGGER, "a hidden story can still be opened by name")
  Lib.state.hidden = false
  for id in pairs(ns.Library) do
    if not Lists.IsHidden(id) then Lists.ToggleHidden(id) end
  end
  T.eq(Lib.elements[1].hint, C.allHidden, "an empty Library says where the stories are")
  T.eq(Lib.removeButton:IsShown(), false, "nothing to hide")
  T.eq(#WowStub.calls, 0, "nothing was sent")
end

T.eq(#WowStub.errors, 0, "no errors")

return T.failures()
