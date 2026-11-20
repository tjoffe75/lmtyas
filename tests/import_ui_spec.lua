local _, ns = ...

LMTYAS_DB = nil
LMTYAS_CharDB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local I = ns.Import
local ref = "say: Come close, friends.\n*pokes the fire*\n? Which tale do they want?\n"
  .. "-> The drowned bell @bell\n-> The red fox @fox\n\n@bell\nThey say a bell rings...\n-> @ending\n\n"
  .. "@fox\nA fox outwitted a village...\n-> @ending\n\n@ending\n/bow\n"

local function typeSource(text)
  I.box:SetText(text)
  WowStub.FireCallback(I.box, "OnTextChanged", I.box:GetEditBox(), true)
end
local function typeTitle(text)
  I.titleBox:SetText(text)
  I.titleBox._scripts.OnTextChanged(I.titleBox, true)
end
local function summary() return I.summary:GetText() or "" end
local function status() return I.status:GetText() or "" end

-- Structure
T.eq(I.frame, _G.LMTYASImportFrame, "frame is LMTYASImportFrame")
T.eq(I.frame:IsShown(), false, "hidden at creation")
local inSpecial = false
for _, n in ipairs(UISpecialFrames) do if n == "LMTYASImportFrame" then inSpecial = true end end
T.eq(inSpecial, false, "not in UISpecialFrames")
T.eq(I.box:GetEditBox()._maxBytes, ns.Story.MAX_SOURCE_BYTES + 4096, "paste box byte cap")
T.eq(I.titleBox._maxBytes, ns.Story.TITLE_MAX + 1, "title box byte cap")

-- Slash opens an empty window with Save disabled
SlashCmdList.LMTYAS("import")
T.eq(I.frame:IsShown(), true, "/lmtyas import shows the window")
T.eq(I.saveButton:IsEnabled(), false, "Save disabled when empty")
T.ok(summary():find("Paste your story", 1, true) ~= nil, "empty hint")
T.eq(I.editingId, nil, "no editingId on fresh open")

-- Valid text, no title yet
typeSource(ref)
T.ok(summary():find("0 errors", 1, true) ~= nil, "summary 0 errors")
T.ok(summary():find("lines", 1, true) ~= nil, "summary has line count")
T.eq(I.last ~= nil and #I.last.errors, 0, "last parse kept")
T.eq(I.saveButton:IsEnabled(), false, "Save disabled without title")
T.ok(summary():lower():find("title", 1, true) ~= nil, "summary asks for a title")
typeTitle("Drowned Bell")
T.eq(I.saveButton:IsEnabled(), true, "Save enabled with title")

-- Parse error
typeSource("Hi\n\n/dance")
T.ok(summary():find("1 error", 1, true) ~= nil, "summary 1 error")
T.ok(summary():find("line 3:", 1, true) ~= nil, "summary quotes line number")
T.eq(I.saveButton:IsEnabled(), false, "Save disabled with errors")
T.ok(summary():find("|", 1, true) == nil or summary():find("|c", 1, true) ~= nil, "only our colour codes")

-- Save loads the story and sends nothing
typeSource(ref)
local calls = #WowStub.calls
WowStub.Click(I.saveButton)
T.eq(I.frame:IsShown(), false, "window hides after Save")
T.eq(#WowStub.calls, calls, "Save sends no chat")
T.eq(ns.Player:State().storyId, "u:1", "new story loaded into the prompter")
T.eq(ns.UI:IsShown(), true, "prompter shown")
T.ok(ns.Own.Get("u:1") ~= nil, "story stored")
T.eq(ns.Own.Get("u:1").title, "Drowned Bell", "stored title")
T.eq(I.titleBox:GetText(), "", "draft cleared")

-- Title clash refused
SlashCmdList.LMTYAS("import")
typeSource("Hello\n/bow")
typeTitle("  drowned bell ")
WowStub.Click(I.saveButton)
T.eq(status(), "A story with that title already exists.", "clash status")
T.eq(I.frame:IsShown(), true, "window stays open on clash")
local n = 0
for _ in pairs(LMTYAS_DB.stories) do n = n + 1 end
T.eq(n, 1, "nothing stored on clash")

-- Cancel keeps the draft
WowStub.Click(I.cancelButton)
T.eq(I.frame:IsShown(), false, "Cancel hides")
I:Open()
T.eq(I.box:GetText(), "Hello\n/bow", "draft kept after Cancel")
WowStub.Click(I.cancelButton)

-- Edit an existing story replaces it
I:Open("u:1")
T.eq(I.editingId, "u:1", "editingId set")
T.eq(I.titleBox:GetText(), "Drowned Bell", "title prefilled")
T.eq(I.box:GetText(), ref, "source prefilled")
typeSource("Changed line\n/bow")
WowStub.Click(I.saveButton)
T.eq(ns.Own.Get("u:1").source, "Changed line\n/bow", "edit replaced source")
T.eq(ns.Player:State().storyId, "u:1", "edited story loaded, same id")
n = 0
for _ in pairs(LMTYAS_DB.stories) do n = n + 1 end
T.eq(n, 1, "edit did not create a second story")
T.eq(I.editingId, nil, "editingId cleared after save")

return T.failures()
