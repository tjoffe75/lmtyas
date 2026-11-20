local _, ns = ...

LMTYAS_DB = nil
LMTYAS_CharDB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local Lib = ns.LibraryUI
local P = ns.Player
local frame = _G.LMTYASLibraryFrame
local function st() return P:State() end

local function inList(name)
  for _, n in ipairs(UISpecialFrames) do
    if n == name then return true end
  end
  return false
end

local function elementIndex(elements, pred)
  for i, e in ipairs(elements) do
    if pred(e) then return i end
  end
  return nil
end

-- Window basics
T.ok(frame ~= nil and Lib.frame == frame, "library frame exists")
T.ok(inList("LMTYASLibraryFrame"), "library frame closes with Escape")
T.ok(not frame:IsShown(), "library hidden at start")
SlashCmdList["LMTYAS"]("library")
T.ok(frame:IsShown(), "/lmtyas library shows the window")
SlashCmdList["LMTYAS"]("library")
T.ok(not frame:IsShown(), "/lmtyas library toggles")
WowStub.Click(ns.UI.libraryButton)
T.ok(frame:IsShown(), "Library button opens the window")
T.eq(ns.UI.libraryButton:GetText(), "Library", "button text")
WowStub.Click(ns.UI.libraryButton)
T.ok(not frame:IsShown(), "Library button toggles")

-- Elements with no own stories
local els = Lib:BuildElements()
T.eq(els[1].header, ns.Copy.groupOwn, "first header")
T.eq(els[2].hint, ns.Copy.emptyOwn, "empty hint row")
T.eq(els[3].header, ns.Copy.groupBundled, "bundled header")
T.eq(ns.Copy.emptyOwn, "No stories yet. Press Import... to add one.", "hint copy")

-- Own stories: Fox Tale older, Drowned Bell newer with a choice
local _, fox = ns.Own.Save("Fox Tale", "f1\nf2\nf3")
local _, bell = ns.Own.Save("Drowned Bell", "d1\n? Which?\n-> Alpha @a\n-> Beta @b\n@a\na1\n@b\nb1")
LMTYAS_DB.stories[bell].modified = LMTYAS_DB.stories[fox].modified + 100
ns.Events:Fire("LIBRARY_CHANGED", bell)
els = Lib:BuildElements()
T.eq(els[1].header, ns.Copy.groupOwn, "own header")
T.eq(els[2].id, bell, "newest own story first")
T.eq(els[3].id, fox, "older own story second")
T.eq(els[4].header, ns.Copy.groupBundled, "bundled header after own")
local starterAt = elementIndex(els, function(e) return e.id == "b:starter" end)
T.ok(starterAt ~= nil and starterAt > 4, "starter in the bundled group")
local devAt = elementIndex(els, function(e) return e.id == "d:long" end)
if devAt then T.ok(devAt < starterAt, "bundled sorted by title (Dev: before Embers)") end

-- Row text
Lib:Open()
local rows = WowStub.InitRows(Lib.list)
local function textOf(id)
  for _, row in ipairs(rows) do
    if row.storyId == id then return row.Text:GetText() end
  end
end
local bellText = textOf(bell)
T.ok(bellText:find("Drowned Bell", 1, true) ~= nil, "row has the title")
T.ok(bellText:find("3 lines", 1, true) ~= nil, "row has the line count from Stats")
T.ok(bellText:find("branch", 1, true) ~= nil, "branching story has the tag")
local foxText = textOf(fox)
T.ok(foxText:find("3 lines", 1, true) ~= nil, "fox has 3 lines")
T.ok(foxText:find("branch", 1, true) == nil, "linear story has no tag")
T.ok(not foxText:find("  line ", 1, true), "no progress text for an untouched story")

-- Progress appears after telling
P:Load(fox)
P.Next(); P.Next()
rows = WowStub.InitRows(Lib.list)
T.ok(textOf(fox):find("line 2", 1, true) ~= nil, "progress shown for a started story")
P:Load("b:starter")
rows = WowStub.InitRows(Lib.list)
T.ok(textOf(fox):find("line 2", 1, true) ~= nil, "progress kept after switching away")

-- Broken own story
LMTYAS_DB.stories["u:50"] = {
  id = "u:50", title = "Cracked", source = "Hi\n-> @nowhere", created = 1, modified = 1,
}
ns.DB:Init()
els = Lib:BuildElements()
local brokenAt = elementIndex(els, function(e) return e.id == "u:50" end)
T.ok(brokenAt ~= nil and els[brokenAt].broken ~= nil, "broken story listed with its error")
Lib:Refresh()
rows = WowStub.InitRows(Lib.list)
T.ok(textOf("u:50"):find(ns.Copy.brokenTag, 1, true) ~= nil, "broken row says needs fixing")
local brokenRow
for _, row in ipairs(rows) do if row.storyId == "u:50" then brokenRow = row end end
T.eq(brokenRow.Text._color.r, RED_FONT_COLOR.r, "broken row is red")
WowStub.Click(brokenRow)
T.eq(Lib.selectedId, "u:50", "broken story can be selected")
T.eq(Lib.tellButton._enabled, false, "broken story cannot be told")
T.eq(Lib.editButton._enabled, true, "broken story can be edited")
T.eq(Lib.deleteButton._enabled, true, "broken story can be deleted")
local before = st().storyId
Lib:Tell("u:50")
T.eq(st().storyId, before, "Tell refuses a broken story")
LMTYAS_DB.stories["u:50"] = nil
ns.DB:Init()

-- Selection and button states
Lib:Refresh()
Lib.selectedId = nil
Lib:UpdateButtons()
T.eq(Lib.tellButton._enabled, false, "nothing selected: Tell off")
T.eq(Lib.editButton._enabled, false, "nothing selected: Edit off")
T.eq(Lib.deleteButton._enabled, false, "nothing selected: Delete off")
rows = WowStub.InitRows(Lib.list)
local function rowFor(id)
  for _, row in ipairs(rows) do if row.storyId == id then return row end end
end
local headerRow = rows[1]
WowStub.Click(headerRow)
T.eq(Lib.selectedId, nil, "headers are not selectable")
WowStub.Click(rowFor("b:starter"))
T.eq(Lib.selectedId, "b:starter", "click selects a bundled story")
T.eq(Lib.tellButton._enabled, true, "bundled: Tell on")
T.eq(Lib.editButton._enabled, false, "bundled: Edit off")
T.eq(Lib.deleteButton._enabled, false, "bundled: Delete off")
rows = WowStub.InitRows(Lib.list)
WowStub.Click(rowFor(bell))
T.eq(Lib.selectedId, bell, "click selects an own story")
T.eq(Lib.tellButton._enabled, true, "own: Tell on")
T.eq(Lib.editButton._enabled, true, "own: Edit on")
T.eq(Lib.deleteButton._enabled, true, "own: Delete on")

-- Tell
local calls = #WowStub.calls
ns.UI:Hide()
P:Load("b:starter")
WowStub.Click(Lib.tellButton)
T.eq(st().storyId, bell, "Tell loads the selected story")
T.ok(ns.UI:IsShown(), "Tell shows the prompter")
T.eq(#WowStub.calls, calls, "Tell sends nothing")

-- Progress refresh on CURSOR_CHANGED
rows = WowStub.InitRows(Lib.list)
local beforeText = textOf(bell)
P.Next()
P:Choose(1)
rows = WowStub.InitRows(Lib.list)
T.ok(textOf(bell) ~= beforeText, "list refreshes after a send")

-- Selection cleared when the story disappears
Lib.selectedId = fox
Lib:Refresh()
ns.Own.Delete(fox)
T.eq(Lib.selectedId, nil, "selection cleared when the story is deleted")
els = Lib:BuildElements()
T.eq(elementIndex(els, function(e) return e.id == fox end), nil, "deleted story gone from the list")

-- Geometry
T.eq(frame._bounds[1], 360, "min width")
T.eq(frame._bounds[2], 300, "min height")
frame:SetSize(500, 420)
frame._scripts.OnDragStop(frame)
local store = ns.DB.ui.library
T.eq(type(store), "table", "geometry store created")
T.eq(store.w, 500, "saved w")
T.eq(store.h, 420, "saved h")
T.eq(type(store.point), "string", "saved point")
T.eq(type(store.x), "number", "saved x")
T.eq(type(store.y), "number", "saved y")
LMTYAS_DB = { schema = 1, ui = { library = { point = "NOWHERE", relPoint = "CENTER", x = 0 / 0, y = 1, w = "big", h = 99999 } } }
ns.DB:Init()
T.eq(frame:GetWidth(), 440, "garbage w falls back to default")
T.eq(frame:GetHeight(), 1080, "huge h clamps to the screen")
local p, _, _, x = frame:GetPoint(1)
T.eq(p, "CENTER", "garbage anchor falls back to center")
T.eq(x, 0, "garbage x falls back")
LMTYAS_DB = { schema = 1, ui = { library = { point = "TOPLEFT", relPoint = "TOPLEFT", x = 30, y = -40, w = 380, h = 320 } } }
ns.DB:Init()
T.eq(frame:GetWidth(), 380, "valid w restored")
p, _, _, x = frame:GetPoint(1)
T.eq(p, "TOPLEFT", "valid anchor restored")
T.eq(x, 30, "valid x restored")

-- Only the one explicit Player.Next above sent anything
T.eq(#WowStub.calls, calls + 1, "library itself never sends chat")

-- ===== Switch confirm, Edit text, Delete =====
do
  local function lastPopup() return WowStub.popupArgs[#WowStub.popupArgs] end
  local function pickRow(id)
    Lib:Refresh()
    local rs = WowStub.InitRows(Lib.list)
    for _, row in ipairs(rs) do
      if row.storyId == id then WowStub.Click(row) return end
    end
  end
  local sendsBefore = #WowStub.calls
  local _, tale = ns.Own.Save("Tale", "t1\nt2\nt3\nt4")
  local _, other = ns.Own.Save("Other", "o1\no2")

  -- mid-story: confirm first
  P:Load(tale)
  P.Next()
  T.eq(P:IsMidStory(), true, "mid-story before switching")
  local popups = #WowStub.popupArgs
  pickRow(other)
  WowStub.Click(Lib.tellButton)
  T.eq(#WowStub.popupArgs, popups + 1, "switch popup shown")
  T.eq(lastPopup().name, "LMTYAS_SWITCH", "switch popup name")
  T.eq(lastPopup().text_arg1, "Switch story? You're on line 2 of Tale.", "switch popup text")
  T.eq(lastPopup().data.id, other, "switch popup carries the target id")
  T.eq(st().storyId, tale, "nothing loads before accepting")
  StaticPopupDialogs["LMTYAS_SWITCH"].OnAccept({}, lastPopup().data)
  T.eq(st().storyId, other, "accepting loads the target")
  T.eq(StaticPopupDialogs["LMTYAS_SWITCH"].text, "%s", "popup text is a plain %s")

  -- switching back resumes
  P:Load(tale, { resume = true })
  T.eq(st().pos, 2, "resumed on line 2 of Tale")

  -- already loaded: just show
  ns.UI:Hide()
  popups = #WowStub.popupArgs
  pickRow(tale)
  WowStub.Click(Lib.tellButton)
  T.eq(#WowStub.popupArgs, popups, "no popup for the loaded story")
  T.ok(ns.UI:IsShown(), "loaded story just shows the prompter")
  T.eq(st().pos, 2, "loaded story not reloaded")

  -- not mid-story: no confirm
  P:Load(other)
  popups = #WowStub.popupArgs
  pickRow(tale)
  WowStub.Click(Lib.tellButton)
  T.eq(#WowStub.popupArgs, popups, "no popup when not mid-story")
  T.eq(st().storyId, tale, "loaded directly when not mid-story")

  -- Edit text
  pickRow(tale)
  WowStub.Click(Lib.editButton)
  T.ok(ns.Import.frame:IsShown(), "import window opened")
  T.eq(ns.Import.editingId, tale, "import edits the selected story")
  T.eq(ns.Import.titleBox:GetText(), "Tale", "import shows the title")
  T.eq(ns.Import.box:GetText(), "t1\nt2\nt3\nt4", "import shows the source")
  ns.Import.frame:Hide()

  -- Bundled: handlers do nothing
  pickRow("b:starter")
  T.eq(Lib.editButton._enabled, false, "bundled Edit disabled")
  T.eq(Lib.deleteButton._enabled, false, "bundled Delete disabled")
  ns.Import.frame:Hide()
  popups = #WowStub.popupArgs
  Lib:Edit("b:starter")
  Lib:Delete("b:starter")
  T.ok(not ns.Import.frame:IsShown(), "Edit on bundled does nothing")
  T.eq(#WowStub.popupArgs, popups, "Delete on bundled does nothing")
  StaticPopupDialogs["LMTYAS_DELETE"].OnAccept({}, { id = "b:starter" })
  T.ok(ns.Library["b:starter"] ~= nil, "delete accept refuses bundled ids")

  -- Delete with confirm
  pickRow(other)
  WowStub.Click(Lib.deleteButton)
  T.eq(lastPopup().name, "LMTYAS_DELETE", "delete popup shown")
  T.eq(lastPopup().text_arg1, "Delete \"Other\"? This cannot be undone.", "delete popup text")
  T.ok(ns.Own.Get(other) ~= nil, "nothing deleted before accepting")
  StaticPopupDialogs["LMTYAS_DELETE"].OnAccept({}, lastPopup().data)
  T.eq(ns.Own.Get(other), nil, "accepting deletes the story")
  T.eq(Lib.selectedId, nil, "row gone and selection cleared")

  -- Deleting the loaded story leaves the starter loaded
  P:Load(tale)
  Lib:Delete(tale)
  StaticPopupDialogs["LMTYAS_DELETE"].OnAccept({}, lastPopup().data)
  T.eq(st().storyId, "b:starter", "deleting the loaded story falls back to the starter")

  -- Titles cannot inject format codes
  local _, odd = ns.Own.Save("100%s done", "x1")
  Lib:Delete(odd)
  T.eq(lastPopup().text_arg1, "Delete \"100%s done\"? This cannot be undone.", "title with percent signs is safe")
  T.eq(#WowStub.calls, sendsBefore + 1, "popups and buttons sent no chat")
end
