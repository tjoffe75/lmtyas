local _, ns = ...

LMTYAS_DB = nil
LMTYAS_CharDB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local I = ns.Import
local ref = "say: Come close, friends.\n*pokes the fire*\n? Which tale do they want?\n"
  .. "-> The drowned bell @bell\n-> The red fox @fox\n\n@bell\nThey say a bell rings...\n-> @ending\n\n"
  .. "@fox\nA fox outwitted a village...\n-> @ending\n\n@ending\n/bow\n"

local function rawType(text)
  I.box:SetText(text)
  WowStub.FireCallback(I.box, "OnTextChanged", I.box:GetEditBox(), true)
end
local function typeSource(text)
  rawType(text)
  WowStub.RunTimers()
end
local function typeTitle(text)
  I.titleBox:SetText(text)
  I.titleBox._scripts.OnTextChanged(I.titleBox, true)
end
local function summary() return I.summary:GetText() or "" end
local function status() return I.status:GetText() or "" end
local function countStories()
  local n = 0
  for _ in pairs(LMTYAS_DB.stories) do n = n + 1 end
  return n
end

-- Structure
T.eq(I.frame, _G.LMTYASImportFrame, "frame is LMTYASImportFrame")
T.eq(I.frame:IsShown(), false, "hidden at creation")
local inSpecial = false
for _, n in ipairs(UISpecialFrames) do if n == "LMTYASImportFrame" then inSpecial = true end end
T.eq(inSpecial, true, "Escape closes it: nothing is lost")
T.eq(I.box:GetEditBox()._maxBytes, 70000, "paste box byte cap")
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
typeSource("Hi\n\n/moonwalk")
T.ok(summary():find("1 error", 1, true) ~= nil, "summary 1 error")
T.eq(I.preview._dp.elements[#I.preview._dp.elements].line, 3, "error shown on its line in the preview")
T.eq(I.saveButton:IsEnabled(), false, "Save disabled with errors")
T.ok(summary():find("|", 1, true) == nil, "summary has no colour codes")

-- Save shows the story in the Library and sends nothing
typeSource(ref)
local calls = #WowStub.calls
WowStub.Click(I.saveButton)
T.eq(I.frame:IsShown(), false, "window hides after Save")
T.eq(#WowStub.calls, calls, "Save sends no chat")
T.eq(ns.LibraryUI.frame:IsShown(), true, "the Library shows instead")
T.eq(ns.LibraryUI.selectedId, "u:1", "with the new story chosen")
T.eq(ns.UI:IsShown(), false, "Tell opens the prompter, not Save")
T.ok(ns.Own.Get("u:1") ~= nil, "story stored")
T.eq(ns.Own.Get("u:1").title, "Drowned Bell", "stored title")
T.eq(I.titleBox:GetText(), "", "draft cleared")

-- Title clash asks Replace or Save as new
SlashCmdList.LMTYAS("import")
typeSource("Hello\n/bow")
typeTitle("  drowned bell ")
WowStub.Click(I.saveButton)
local pa = WowStub.popupArgs[#WowStub.popupArgs]
T.eq(pa.name, "LMTYAS_TITLE_CLASH", "clash popup shown")
T.ok(pa.text_arg1:find("drowned bell", 1, true) ~= nil, "popup names the title")
T.eq(I.frame:IsShown(), true, "window stays open on clash")
T.eq(countStories(), 1, "nothing stored before the choice")
local dlg = StaticPopupDialogs["LMTYAS_TITLE_CLASH"]
T.eq(dlg.button1, "Replace", "button1 Replace")
T.eq(dlg.button2, "Cancel", "button2 Cancel")
T.eq(dlg.button3, "Save as new", "button3 Save as new")
T.eq(dlg.text, "%s", "popup text is a plain %s")
T.eq(ns.Own.Get("u:1").source, ref, "cancel leaves the story alone")
T.eq(I.box:GetText(), "Hello\n/bow", "draft kept while the popup is open")

-- Save as new
local c2 = #WowStub.calls
dlg.OnAlt(nil, pa.data)
T.eq(ns.Own.Get("u:2").title, "drowned bell (2)", "Save as new suffixes the title")
T.eq(ns.LibraryUI.selectedId, "u:2", "new copy is chosen")
T.eq(#WowStub.calls, c2, "save flow sends no chat")

-- Replace
SlashCmdList.LMTYAS("import")
typeSource("Brand new\n/bow")
typeTitle("Drowned Bell")
WowStub.Click(I.saveButton)
pa = WowStub.popupArgs[#WowStub.popupArgs]
dlg.OnAccept(nil, pa.data)
T.eq(ns.Own.Get("u:1").source, "Brand new\n/bow", "Replace keeps the id, swaps the source")
T.eq(ns.LibraryUI.selectedId, "u:1", "replaced story is chosen")
T.eq(countStories(), 2, "replace added no story")

-- Bundled title does not clash
SlashCmdList.LMTYAS("import")
typeSource("Hi\n/bow")
typeTitle("Embers and Roads")
local pops = #WowStub.popups
WowStub.Click(I.saveButton)
T.eq(#WowStub.popups, pops, "bundled title never clashes")
T.eq(I.frame:IsShown(), false, "saved directly")
ns.Own.Delete("u:3")

-- Cancel keeps the draft
SlashCmdList.LMTYAS("import")
typeSource("Hello\n/bow")
WowStub.Click(I.cancelButton)
T.eq(I.frame:IsShown(), false, "Cancel hides")
I:Open()
T.eq(I.box:GetText(), "Hello\n/bow", "draft kept after Cancel")
WowStub.Click(I.cancelButton)

-- Edit an existing story replaces it (same title: no popup)
ns.Own.Save("Drowned Bell", ref, "u:1")
I:Open("u:1")
T.eq(I.editingId, "u:1", "editingId set")
T.eq(I.titleBox:GetText(), "Drowned Bell", "title prefilled")
T.eq(I.box:GetText(), ref, "source prefilled")
typeSource("Changed line\n/bow")
pops = #WowStub.popups
WowStub.Click(I.saveButton)
T.eq(#WowStub.popups, pops, "no popup when editing under the same title")
T.eq(ns.Own.Get("u:1").source, "Changed line\n/bow", "edit replaced source")
T.eq(ns.LibraryUI.selectedId, "u:1", "edited story is chosen, same id")
T.eq(countStories(), 2, "edit did not create another story")
T.eq(I.editingId, nil, "editingId cleared after save")

-- Rename while editing
I:Open("u:1")
typeTitle("Renamed Tale")
pops = #WowStub.popups
WowStub.Click(I.saveButton)
T.eq(ns.Own.Get("u:1").title, "Renamed Tale", "rename replaces in place")
T.eq(#WowStub.popups, pops, "no popup for an unused title")

-- Preview contents
local els = I:BuildPreview(ns.Parse.Run(ref))
local badges = {}
for _, e in ipairs(els) do badges[#badges + 1] = e.badge end
T.eq(table.concat(badges, ","), "SAY,EMOTE,CHOICE,OPTION,OPTION,SECTION,SAY,GOTO,SECTION,SAY,GOTO,SECTION,ANIM",
  "reference example badges in order")
els = I:BuildPreview(ns.Parse.Run("say: " .. string.rep("a", 300)))
T.eq(els[1].parts, 2, "long line has two parts")
T.ok(els[1].flag ~= nil and els[1].flag:find("part 1/2", 1, true) ~= nil, "byte flag label")
els = I:BuildPreview(ns.Parse.Run("Hi\n/moonwalk"))
T.eq(els[2].badge, "ERROR", "error badge")
T.eq(els[2].kind, "error", "error kind")
T.ok(els[2].text:find("/moonwalk is not a storyteller animation", 1, true) ~= nil, "error message")
els = I:BuildPreview(ns.Parse.Run("Hi |cffff0000there|r\n/bow"))
local warned = false
for _, e in ipairs(els) do
  T.ok(e.text:find("|", 1, true) == nil, "no pipe in element text")
  if #e.msgs > 0 and e.msgs[1].sev == "warning" then warned = true end
end
T.ok(warned, "warning attached to its line")
els = I:BuildPreview(ns.Parse.Run(string.rep("x", 40000)))
T.eq(els[1].kind, "error", "story-level message leads")
T.eq(els[1].line, nil, "story-level element has no line")

-- Preview rows render coloured problems
SlashCmdList.LMTYAS("import")
typeSource("Hi\n/moonwalk")
local rows = WowStub.InitRows(I.preview)
T.eq(#rows, 2, "one row per element")
T.eq(rows[2].Text._color.r, RED_FONT_COLOR.r, "error row is red")

-- Debounce
typeSource("")
T.ok(summary():find("Paste your story", 1, true) ~= nil, "empty hint after clearing")
WowStub.timerDelays = {}
rawType("One\n/bow")
T.ok(summary():find("Paste your story", 1, true) ~= nil, "no parse before the timer")
T.eq(WowStub.timerDelays[1], 0.3, "debounce delay is 0.3 s")
rawType("One\nTwo\n/bow")
rawType("One\nTwo\nThree\n/bow")
local parses = 0
local origRun = ns.Parse.Run
ns.Parse.Run = function(...) parses = parses + 1; return origRun(...) end
WowStub.RunTimers()
ns.Parse.Run = origRun
T.eq(parses, 1, "three changes parse once")
T.ok(summary():find("0 errors, 0 warnings", 1, true) ~= nil, "summary counts after the timer")
T.eq(#I.preview._dp.elements, 4, "preview has one row per line")
typeSource("Hi\n/moonwalk")
T.ok(summary():find("1 error, 0 warnings", 1, true) ~= nil, "singular error")

-- Save forces a fresh parse
typeTitle("Forced")
rawType("Hello there\n/bow")
WowStub.Click(I.saveButton)
T.ok(ns.Own.FindByTitle("Forced") ~= nil, "Save used the latest text without waiting")
T.eq(ns.Own.Get(ns.Own.FindByTitle("Forced")).source, "Hello there\n/bow", "saved text is the latest")
WowStub.RunTimers()

-- Geometry persists and the window is resizable
T.eq(I.frame._bounds[1], 620, "min width")
T.eq(I.frame._bounds[2], 520, "min height")
I.frame:SetSize(800, 500)
I.frame._scripts.OnDragStop(I.frame)
T.eq(LMTYAS_DB.ui.library.w, 800, "geometry saved")
T.eq(ns.LibraryUI.frame:GetWidth(), 800, "and shared with the other pages")
T.ok(status() == "" or status() ~= nil, "status readable")

-- The send path works while a debounce timer is pending, and a timer never sends
rawType("Pending text\n/bow")
local before = #WowStub.calls
T.ok(pcall(LMTYAS_SendNext), "send works with a debounce timer pending")
WowStub.RunTimers()
T.ok(#WowStub.calls <= before + 1, "running the debounce timer sends nothing")

-- Edit-replace keeps the teller's place
ns.Own.Save("Place Tale", "One\nTwo\nThree\n/bow", nil)
local pid = ns.Own.FindByTitle("Place Tale")
ns.Player:Load(pid)
LMTYAS_SendNext()
LMTYAS_SendNext()
local at = ns.Player:State().pos
local notices = {}
ns.Events:On("RESUME_NOTICE", function(k) notices[#notices + 1] = k end)
I:Open(pid)
rawType("One\nTwo\nThree\nFour\n/bow")
WowStub.Click(I.saveButton)
T.eq(ns.Player:State().storyId, pid, "same story still loaded")
T.eq(ns.Player:State().pos, at, "cursor kept on the same line")
T.ok(notices[#notices] ~= "changed", "place survived the edit")
I:Open(pid)
rawType("Alpha\nBeta\n/bow")
WowStub.Click(I.saveButton)
T.eq(ns.Player:State().pos, 1, "cursor restarted when its line is gone")
T.eq(notices[#notices], "changed", "changed notice fired")

-- Metadata fields (D-11, D-13)
do
  local function pickTone(v) I.meta.tone = v end
  SlashCmdList.LMTYAS("import")
  I:Open()
  T.eq(I.zoneBox:GetText(), "", "zone empty on fresh open")
  T.eq(I.suitsBox:GetText(), "", "suits empty on fresh open")
  T.eq(I.tagsBox:GetText(), "", "tags empty on fresh open")
  T.eq(I.meta.tone, nil, "tone nil on fresh open")
  T.eq(I.meta.faction, nil, "faction nil on fresh open")
  typeSource("Hello there\n/bow")
  typeTitle("Meta Tale")
  I.zoneBox:SetText("Duskwood, Westfall")
  pickTone("eerie")
  I.meta.faction = "Alliance"
  I.suitsBox:SetText("human, Night Elf, Murloc")
  I.tagsBox:SetText("Ghost, love")
  local cm, unknown = I:CollectMeta()
  T.eq(#cm.zones, 2, "CollectMeta zones")
  T.eq(cm.suits[2], "NightElf", "CollectMeta suits canonical")
  T.eq(unknown, "Murloc", "CollectMeta names the unknown suit")
  WowStub.Click(I.saveButton)
  local mid = ns.Own.FindByTitle("Meta Tale")
  local rec = ns.Own.Get(mid)
  T.eq(rec.source, "Hello there\n/bow", "source untouched by fields")
  T.eq(rec.meta.zones[1], "Duskwood", "meta zone saved")
  T.eq(rec.meta.zones[2], "Westfall", "meta zone 2 saved")
  T.eq(rec.meta.tone, "eerie", "meta tone saved")
  T.eq(rec.meta.faction, "Alliance", "meta faction saved")
  T.eq(rec.meta.suits[1], "Human", "meta suit 1")
  T.eq(rec.meta.suits[2], "NightElf", "meta suit 2")
  T.eq(#rec.meta.suits, 2, "unknown suit dropped")
  T.eq(rec.meta.tags[1], "ghost", "tags lowercased")
  T.eq(rec.meta.tags[2], "love", "tags 2")
  I:Open(mid)
  T.eq(I.zoneBox:GetText(), "Duskwood, Westfall", "zones refilled")
  T.eq(I.tagsBox:GetText(), "ghost, love", "tags refilled")
  T.eq(I.suitsBox:GetText(), ns.Voice.FormatSuits({ "Human", "NightElf" }), "suits refilled")
  T.eq(I.meta.tone, "eerie", "tone refilled")
  T.eq(I.meta.faction, "Alliance", "faction refilled")
  WowStub.Click(I.cancelButton)
  -- phase 3 story without meta opens empty
  ns.Own.Save("Plain Tale", "Hi\n/bow", nil, nil)
  local plainId = ns.Own.FindByTitle("Plain Tale")
  I:Open(plainId)
  T.eq(I.zoneBox:GetText(), "", "no-meta story: zone empty")
  T.eq(I.meta.tone, nil, "no-meta story: tone nil")
  WowStub.Click(I.cancelButton)
  -- clash path carries meta
  I:Open()
  typeSource("Other\n/bow")
  typeTitle("plain tale")
  I.zoneBox:SetText("Elwynn")
  I.meta.tone = "heroic"
  WowStub.Click(I.saveButton)
  local cpa = WowStub.popupArgs[#WowStub.popupArgs]
  T.eq(cpa.name, "LMTYAS_TITLE_CLASH", "clash popup for meta save")
  T.eq(cpa.data.meta.zones[1], "Elwynn", "popup data carries meta")
  StaticPopupDialogs["LMTYAS_TITLE_CLASH"].OnAccept(nil, cpa.data)
  T.eq(ns.Own.Get(plainId).meta.tone, "heroic", "Replace stores meta")
  I:Open()
  typeSource("Third\n/bow")
  typeTitle("plain tale")
  I.meta.tone = "tragic"
  WowStub.Click(I.saveButton)
  cpa = WowStub.popupArgs[#WowStub.popupArgs]
  StaticPopupDialogs["LMTYAS_TITLE_CLASH"].OnAlt(nil, cpa.data)
  local nid = ns.Own.FindByTitle("plain tale (2)")
  T.ok(nid ~= nil and ns.Own.Get(nid).meta ~= nil, "Save as new stores meta")
  T.eq(I.zoneBox:GetText(), "", "fields cleared after save")
end

-- Insert example (D-06..D-08) and Save reasons (D-16)
do
  local function tip(btn)
    WowStub.Enter(btn)
    return GameTooltip.lines
  end
  I:Open()
  I.box:SetText("")
  I:UpdateInsertState()
  T.eq(I.insertButton:IsEnabled(), true, "Insert enabled on empty box")
  T.eq(tip(I.saveButton)[2], ns.Copy.importEmpty, "Save tooltip: empty box")
  T.eq(tip(I.insertButton)[2], ns.Copy.tipInsertBody, "Insert tooltip when enabled")
  local titleBefore = I.titleBox:GetText()
  WowStub.Click(I.insertButton)
  T.eq(I.box:GetText(), ns.Copy.importExample, "example inserted")
  T.eq(I.titleBox:GetText(), titleBefore, "title untouched")
  T.eq(I.insertButton:IsEnabled(), false, "Insert disabled once the box has text")
  T.eq(tip(I.insertButton)[2], ns.Copy.tipInsertDisabled, "disabled Insert says to clear first")
  T.ok(summary():find("0 errors, 0 warnings", 1, true) ~= nil, "example summary refreshed without timers")
  T.eq(tip(I.saveButton)[2], ns.Copy.importNeedTitle, "Save tooltip: needs a title")
  -- user text is never overwritten
  rawType("My own text\n/bow")
  T.eq(I.insertButton:IsEnabled(), false, "disabled immediately on typing")
  I.insertButton._scripts.OnClick(I.insertButton)
  T.eq(I.box:GetText(), "My own text\n/bow", "click on non-empty box changes nothing")
  typeSource("Hi\n/moonwalk")
  T.eq(tip(I.saveButton)[2], ns.Copy.importFixErrors, "Save tooltip: errors")
  rawType("")
  T.eq(I.insertButton:IsEnabled(), true, "Insert enabled again after clearing")
  WowStub.Click(I.cancelButton)
end

-- Saving never disturbs the telling
do
  local _, a = ns.Own.Save("Telling A", "a1\na2\na3\na4")
  I:Open()
  typeSource("b1\nb2\n/bow")
  typeTitle("Telling C")
  ns.Player:Load(a)
  ns.Player:Next()
  local pos, popups = ns.Player:State().pos, #WowStub.popupArgs
  WowStub.Click(I.saveButton)
  T.eq(ns.LibraryUI.selectedId, ns.Own.FindByTitle("Telling C"), "saved and chosen")
  T.eq(#WowStub.popupArgs, popups, "no question")
  T.eq(ns.Player:State().storyId, a, "A is still told")
  T.eq(ns.Player:State().pos, pos, "from the same line")

  -- replacing the loaded story: no popup
  local cid = ns.Own.FindByTitle("Telling C")
  ns.Player:Load(cid)
  ns.Player:Next()
  I:Open(cid)
  rawType("c1\nc2\nc3\n/bow")
  popups = #WowStub.popupArgs
  WowStub.Click(I.saveButton)
  T.eq(#WowStub.popupArgs, popups, "no popup when replacing the loaded story")
  T.eq(ns.Player:State().storyId, cid, "replaced story stays loaded")
end

-- Drafts are kept apart from edits (04.3 D-03, D-04)
do
  local function put(f)
    typeSource(f.source)
    typeTitle(f.title)
    I.zoneBox:SetText(f.zone)
    I.suitsBox:SetText(f.suits)
    I.tagsBox:SetText(f.tags)
    I.aboutBox:SetText(f.summary)
    I.meta.tone, I.meta.faction = f.tone, f.faction
  end
  local function check(f, label)
    T.eq(I.titleBox:GetText(), f.title, label .. ": title")
    T.eq(I.box:GetText(), f.source, label .. ": source")
    T.eq(I.zoneBox:GetText(), f.zone, label .. ": zone")
    T.eq(I.suitsBox:GetText(), f.suits, label .. ": suits")
    T.eq(I.tagsBox:GetText(), f.tags, label .. ": tags")
    T.eq(I.aboutBox:GetText(), f.summary, label .. ": about")
    T.eq(I.meta.tone, f.tone, label .. ": tone")
    T.eq(I.meta.faction, f.faction, label .. ": faction")
  end
  local EMPTY = { title = "", source = "", zone = "", suits = "", tags = "", summary = "" }
  -- Half-typed details must survive as typed.
  local DRAFT = { title = "My draft", source = "d1\nd2\n/bow", zone = "Duskwood, ", suits = "human", tags = "Ghost", summary = "A lost ",
    tone = "eerie", faction = "Alliance" }
  local _, one = ns.Own.Save("Draft One", "one\n/bow", nil, { zones = { "Elwynn" }, tone = "heroic" })
  local _, two = ns.Own.Save("Draft Two", "two\n/bow")
  ns.Player:Load("b:starter")
  local function dialog() return StaticPopupDialogs["LMTYAS_TITLE_CLASH"] end
  local function lastData() return WowStub.popupArgs[#WowStub.popupArgs].data end

  I:Open()
  put(EMPTY)
  WowStub.Click(I.cancelButton)

  -- no draft: an edit leaves nothing behind
  I:Open(one)
  T.eq(I.zoneBox:GetText(), "Elwynn", "edit shows the story's details")
  WowStub.Click(I.cancelButton)
  I:Open()
  check(EMPTY, "no draft after a cancelled edit")

  -- cancel keeps the draft with its details
  put(DRAFT)
  WowStub.Click(I.cancelButton)
  I:Open()
  check(DRAFT, "draft after Cancel")

  -- editing, from an open or a closed window
  I:Open(one)
  T.eq(I.titleBox:GetText(), "Draft One", "edit replaces the shown draft")
  WowStub.Click(I.cancelButton)
  I:Open()
  check(DRAFT, "draft after a cancelled edit")
  WowStub.Click(I.cancelButton)
  I:Open(one)
  rawType("one changed\n/bow")
  WowStub.Click(I.saveButton)
  T.eq(ns.Own.Get(one).source, "one changed\n/bow", "edit saved")
  I:Open()
  check(DRAFT, "draft after a saved edit")

  -- Duplicate
  ns.LibraryUI:Duplicate("b:starter")
  T.ok(I.editingId ~= nil, "Duplicate opens the copy")
  WowStub.Click(I.cancelButton)
  I:Open()
  check(DRAFT, "draft after Duplicate")

  -- unsaved edits
  I:Open(one)
  rawType("one unsaved\n/bow")
  I:Open(one)
  T.eq(I.box:GetText(), "one unsaved\n/bow", "opening the same story again keeps the changes")
  I:Open(two)
  T.eq(I.box:GetText(), "two\n/bow", "the other story is shown")
  I:Open()
  check(DRAFT, "draft after two edits")
  I:Open(one)
  T.eq(I.box:GetText(), "one unsaved\n/bow", "unsaved edit comes back")
  -- only Cancel throws an edit away
  ns.Main.Open("library")
  T.eq(I.frame:IsShown(), false, "another page")
  ns.Main.Open("write")
  T.eq(I.box:GetText(), "one unsaved\n/bow", "still there when the page is opened again")
  WowStub.Click(I.frame.CloseButton)
  I:Open(one)
  T.eq(I.box:GetText(), "one unsaved\n/bow", "also when the window was closed")
  I:Open(two)
  I:Open(one)
  T.eq(I.newButton:IsShown(), true, "a way to a new story")
  WowStub.Click(I.cancelButton)
  I:Open(one)
  T.eq(I.box:GetText(), "one changed\n/bow", "Cancel discards the edit")
  local _, gone = ns.Own.Save("Soon gone", "x\n/bow")
  I:Open(gone)
  ns.Main.Open("library")
  ns.Own.Delete(gone)
  ns.Main.Open("write")
  T.eq(I.editingId, nil, "a deleted story is not changed any longer")
  check(DRAFT, "draft after a deleted story")
  I:Open(one)
  WowStub.Click(I.cancelButton)

  -- the title question answered after the window moved on
  I:Open()
  typeTitle("Draft Two")
  WowStub.Click(I.saveButton)
  local data = lastData()
  I:Open(one)
  rawType("one in progress\n/bow")
  dialog().OnAlt(nil, data)
  local copyId = ns.Own.FindByTitle("Draft Two (2)")
  T.ok(copyId ~= nil, "late answer saves the draft")
  T.eq(ns.Own.Get(one).source, "one changed\n/bow", "late answer leaves the shown story alone")
  T.eq(I.frame:IsShown(), true, "window stays open")
  T.eq(I.box:GetText(), "one in progress\n/bow", "shown edit untouched")
  WowStub.Click(I.cancelButton)
  I:Open()
  check(EMPTY, "saved draft is gone")

  -- the draft was changed while the question waited
  put(DRAFT)
  typeTitle("Draft Two")
  WowStub.Click(I.saveButton)
  data = lastData()
  rawType("newer text\n/bow")
  dialog().OnAlt(nil, data)
  T.eq(I.box:GetText(), "newer text\n/bow", "newer text is not thrown away")

  -- a late Replace drops the replaced story's older unsaved edit
  typeTitle("Draft Two")
  WowStub.Click(I.saveButton)
  data = lastData()
  I:Open(two)
  rawType("two unsaved\n/bow")
  I:Open(one)
  dialog().OnAccept(nil, data)
  T.eq(ns.Own.Get(two).source, "newer text\n/bow", "late Replace stores the draft")
  I:Open(two)
  T.eq(I.box:GetText(), "newer text\n/bow", "no obsolete edit after Replace")
  WowStub.Click(I.cancelButton)
  I:Open()
  check(EMPTY, "draft used by Replace is gone")
  put(DRAFT)

  -- a saved draft is gone
  typeTitle("Draft Three")
  WowStub.Click(I.saveButton)
  T.eq(I.frame:IsShown(), false, "saved and closed")
  I:Open()
  check(EMPTY, "empty after saving the draft")
  WowStub.Click(I.cancelButton)
end

-- Drafts and unsaved edits are there again after a logout or /reload
do
  local function relog()
    WowStub.Fire("PLAYER_LOGOUT")
    ns.DB:Init()
  end
  local _, id = ns.Own.Save("Kept over night", "one\n/bow", nil, { summary = "A night watch." })
  I:Open()
  typeSource("half a st")
  typeTitle("Tomorrow")
  I.aboutBox:SetText("About tomorrow")
  I.meta.tone = "eerie"
  I:Open(id)
  T.eq(I.aboutBox:GetText(), "A night watch.", "what it is about is shown")
  rawType("one and a half\n/bow")
  relog()
  I:Open()
  T.eq(I.titleBox:GetText() .. "/" .. I.box:GetText() .. "/" .. I.aboutBox:GetText() .. "/" .. I.meta.tone,
    "Tomorrow/half a st/About tomorrow/eerie", "the new story is as it was left")
  I:Open(id)
  T.eq(I.box:GetText(), "one and a half\n/bow", "and so is the changed one")
  WowStub.Click(I.cancelButton)
  relog()
  I:Open(id)
  T.eq(I.box:GetText(), "one\n/bow", "Cancel threw the change away for good")
  WowStub.Click(I.cancelButton)
  I:Open()
  typeSource("")
  typeTitle("")
  I.aboutBox:SetText("")
  I.meta.tone = nil
  relog()
  T.eq(LMTYAS_DB.drafts.new, nil, "nothing is kept of an empty page")
  for _, bad in ipairs({ 5, { new = 5, edits = "x" }, { new = { title = {}, source = 7, tone = "loud" }, edits = { [id] = 1, ["u:999"] = { title = "x" }, [3] = {} } } }) do
    LMTYAS_DB.drafts = bad
    ns.DB:Init()
    T.eq(I.newDraft, nil, "damaged drafts are dropped")
    T.eq(next(I.editDrafts), nil, "and damaged edits")
  end
  ns.Own.Delete(id)
end

-- Foldable details (04.4 D-11 to D-13)
do
  local C = ns.Copy
  local btn = I.detailsButton
  local function layout(open, label)
    T.eq(I.details:IsShown(), open, label .. ": the fields")
    for _, k in ipairs({ "preview", "previewBar", "summary" }) do T.eq(I[k]:IsShown(), not open, label .. ": " .. k) end
    T.eq(btn.on, open, label .. ": Details is lit")
    T.eq(I.previewButton.on, not open, label .. ": Preview is lit")
    for k, y in pairs({ box = -76, summary = -76, preview = -126 }) do
      T.eq(select(5, I[k]:GetPoint(1)), y, label .. ": " .. k .. " does not move")
      T.eq(#I[k]._points, 2, label .. ": " .. k .. " anchors")
    end
  end
  local function fold() WowStub.Click(I.previewButton) end
  local function counted(n) return "Details " .. ns.Style.DIM_CODE .. n .. "|r" end
  local function type(box, text)
    box:SetText(text)
    box._scripts.OnTextChanged(box, true)
  end
  local function pick(dropdown, text)
    for _, item in ipairs(WowStub.OpenMenu(dropdown)) do if item.text == text then item.pick() end end
  end
  local function tip()
    WowStub.Enter(btn)
    return GameTooltip.lines[2]
  end

  I:Open()
  layout(false, "opened")
  T.eq(btn:GetText(), "Details", "no values")
  T.eq(tip(), C.tipDetailsEmpty, "tooltip without values")
  WowStub.Click(btn)
  layout(true, "unfolded")

  -- the count follows typing and both menus
  type(I.zoneBox, "Westfall")
  T.eq(btn:GetText(), counted(1), "zone counts")
  type(I.tagsBox, "ghost, love, |cffff0000war")
  T.eq(btn:GetText(), counted(2), "tags count as one")
  type(I.suitsBox, " , ")
  T.eq(btn:GetText(), counted(2), "blanks do not count")
  pick(I.toneDropdown, "eerie")
  T.eq(btn:GetText(), counted(3), "tone counts")
  pick(I.factionDropdown, "Alliance")
  T.eq(btn:GetText(), counted(4), "faction counts")
  T.eq(tip(), "Zone: Westfall\nTone: eerie\nFaction: Alliance\nTags: " .. ns.Story.Sanitize("ghost, love, |cffff0000war"), "tooltip lists filled fields")
  T.ok(not tip():find("|c", 1, true), "tooltip has no colour codes")
  pick(I.factionDropdown, C.anyFaction)
  T.eq(btn:GetText(), counted(3), "cleared faction no longer counts")
  pick(I.factionDropdown, "Alliance")
  type(I.tagsBox, "ghost, love")
  type(I.suitsBox, "Human")

  -- opening what is already shown keeps the state and the text
  I:Open()
  layout(true, "opened again")
  T.eq(I.zoneBox:GetText(), "Westfall", "typed zone kept")

  -- folded values are saved
  fold()
  layout(false, "folded")
  T.eq(btn:GetText(), counted(5), "folded values are announced")
  typeSource("f1\n/bow")
  typeTitle("Folded Tale")
  WowStub.Click(I.saveButton)
  local id = ns.Own.FindByTitle("Folded Tale")
  local m = ns.Own.Get(id).meta
  T.eq(table.concat({ m.zones[1], m.tone, m.faction, m.suits[1], m.tags[1], m.tags[2] }, " "),
    "Westfall eerie Alliance Human ghost love", "all five saved while folded")

  -- another story folds and counts its own fields
  I:Open()
  T.eq(btn:GetText(), "Details", "nothing left after saving")
  WowStub.Click(btn)
  I:Open(id)
  layout(false, "another story")
  T.eq(btn:GetText(), counted(5), "the story's fields are counted")
  WowStub.Click(btn)
  I:Open(id)
  layout(true, "same story again")
  I:Open()
  layout(false, "back to the new story")
  WowStub.Click(btn)
  WowStub.Click(I.cancelButton)
  I:Open()
  layout(false, "opened after Cancel")
  WowStub.Click(I.cancelButton)
end

-- Window titles and unknown suits (04.4 D-10, D-14)
do
  local function title() return I.frame.TitleText:GetText() end
  local function saveNew(name, suits)
    I:Open()
    typeSource("s1\n/bow")
    typeTitle(name)
    I.suitsBox:SetText(suits)
    WowStub.printed = {}
    WowStub.Click(I.saveButton)
  end
  local function said() return table.concat(WowStub.printed, "\n") end
  local function lastData() return WowStub.popupArgs[#WowStub.popupArgs].data end
  local saved, ignored = "lmtyas: Saved \"%s\".", "\nlmtyas: Suits: not a race or faction, ignored: "
  ns.Player:Load("b:starter")

  I:Open()
  T.eq(title(), "New story", "title: new")
  typeTitle("Kept draft")
  ns.LibraryUI:Duplicate("b:starter")
  local id = I.editingId
  T.eq(title(), "Edit your copy", "title: copy")
  I:Open()
  T.eq(title(), "New story", "title: new again")
  T.eq(I.titleBox:GetText(), "Kept draft", "with the new-story draft")
  I:Open(id)
  T.eq(title(), "Edit story", "title: a copy opened later")
  WowStub.Click(I.cancelButton)

  saveNew("Suits A", "human, Murloc, |cffff0000Gnoll")
  T.eq(said(), saved:format("Suits A") .. ignored .. ns.Story.Sanitize("Murloc, |cffff0000Gnoll"), "unknown suits named after Saved")
  T.ok(not said():find("|c", 1, true), "no colour codes in chat")
  local suitsId = ns.Own.FindByTitle("Suits A")
  T.eq(table.concat(ns.Own.Get(suitsId).meta.suits, ","), "Human", "known suit kept")
  saveNew("Suits B", "human")
  T.eq(said(), saved:format("Suits B"), "nothing to report for known suits")

  -- the title question
  saveNew("Suits B", "Murloc")
  T.eq(said(), "", "nothing is said while the question waits, or after Cancel")
  StaticPopupDialogs["LMTYAS_TITLE_CLASH"].OnAccept(nil, lastData())
  T.eq(said(), saved:format("Suits B") .. ignored .. "Murloc", "Replace reports it")
  saveNew("Suits B", "Gnoll")
  StaticPopupDialogs["LMTYAS_TITLE_CLASH"].OnAlt(nil, lastData())
  T.eq(said(), saved:format("Suits B (2)") .. ignored .. "Gnoll", "Save as new reports it")

  -- a failed save
  local realSave = ns.Own.Save
  ns.Own.Save = function() return false, { "no room" } end
  saveNew("Suits C", "Murloc")
  ns.Own.Save = realSave
  T.eq(said(), "", "a failed save reports no suits")
  T.eq(status(), "no room", "the failure stays in the window")
  T.eq(I.frame:IsShown(), true, "window stays open")
  WowStub.Click(I.cancelButton)
end

-- Copied stories and backups (04.7 plan 03) ------------------------------------------------
do
  local C, Own, Share = ns.Copy, ns.Own, ns.Share
  if I.frame:IsShown() then I.frame:Hide() end
  for id in pairs(LMTYAS_DB.stories) do Own.Delete(id) end
  I.newDraft, I.editDrafts = nil, {}
  local eb = I.box:GetEditBox()
  local cursor
  eb.GetCursorPosition = function() return cursor or #I.box:GetText() end
  eb.SetCursorPosition = function(_, p) cursor = p end
  local function fields()
    return table.concat({ I.titleBox:GetText(), I.zoneBox:GetText(), tostring(I.meta.tone), tostring(I.meta.faction),
      I.suitsBox:GetText(), I.tagsBox:GetText() }, "|")
  end
  local function paste(text)
    cursor = nil
    typeSource(text)
    WowStub.RunTimers()
  end

  -- one copied story
  I:Open()
  paste("")
  typeTitle("Left over")
  I.tagsBox:SetText("old")
  local fox = "[Story] The Fox\n[Zone] Westfall\n[Tone] eerie\n[Faction] horde\n[Suits] Orc, Murloc\n\nHello\n/bow"
  paste(fox)
  T.eq(fields(), "The Fox|Westfall|eerie|Horde|Orc, Murloc|", "title and details are filled, the rest is emptied")
  T.eq(I.box:GetText(), "Hello\n/bow", "only the story stays in the box")
  T.eq(cursor, #"Hello\n/bow", "the cursor stays at the end")
  T.eq(I.titleBox:IsShown(), true, "one story: the title is shown")
  T.eq(I.saveButton:IsEnabled(), true, "Save is on")
  T.eq(Own.Count(), 0, "nothing saved before Save")
  local printed = #WowStub.printed
  WowStub.Click(I.saveButton)
  local id = Own.FindByTitle("The Fox")
  T.eq(Share.Text(Own.Get(id)), "[Story] The Fox\n[Zone] Westfall\n[Tone] eerie\n[Faction] Horde\n[Suits] Orc\n\nHello\n/bow", "saved with its details")
  T.ok(table.concat(WowStub.printed, "\n", printed + 1):find("Murloc", 1, true), "an unknown suit is told")

  -- typed by hand: nothing moves before there is a story
  I:Open()
  for _, text in ipairs({ "[Story] X", "[Story] X\n[Zone] Y", "[Story] X\n[Zone] Y\n\n" }) do
    paste(text)
    T.eq(I.box:GetText(), text, "left alone while it is typed")
  end
  paste("[Story] X\n[Zone] Y\n\nO")
  T.eq(I.box:GetText() .. "|" .. I.titleBox:GetText(), "O|X", "moved when the story starts")

  -- a story that itself starts with [Story]
  paste("[Story] Odd\n\n\\[Story] of old\n\nbody")
  T.eq(I.titleBox:GetText() .. "|" .. I.box:GetText(), "Odd|[Story] of old\n\nbody", "the inner line is text")
  I:Refresh()
  T.eq(I.titleBox:GetText(), "Odd", "also at the next look")
  WowStub.Click(I.saveButton)
  local odd = Own.FindByTitle("Odd")
  I:Open(odd)
  T.eq(I.box:GetText(), "[Story] of old\n\nbody", "and when it is edited")
  paste("[Story] of old\n\nbody more")
  T.eq(I.titleBox:GetText(), "Odd", "typing further down changes nothing else")

  -- during an edit: the fields change, the saved story does not until Save
  paste(fox)
  T.eq(I.titleBox:GetText(), "The Fox", "a copied story fills the fields")
  T.eq(Own.Get(odd).title, "Odd", "the edited story is untouched")
  I.frame:Hide()

  -- a backup
  I:Open()
  paste("draft of mine")
  I:SetDetailsOpen(true)
  local text = "[Story] The Fox\n\nanother fox\n\n[Story] New one\n[Tags] a\n\nx\n\n[Story] Bad\n\n-> @no\n\n[Story] Odd\n\n\\[Story] of old\n\nbody"
  I:Open(odd)
  I:SetDetailsOpen(true)
  paste(text)
  T.eq(I.frame.TitleText:GetText(), C.importMany, "window title")
  T.eq(summary(), "4 stories in this text. 2 will be saved.", "summary")
  T.eq(I.saveButton:GetText(), "Save 2 stories", "the button says how many")
  for name, w in pairs({ title = I.titleBox, details = I.detailsButton, preview = I.previewButton, fields = I.details, example = I.insertButton }) do
    T.eq(w:IsShown(), false, name .. " is away")
  end
  local shown = {}
  for i, row in ipairs(WowStub.InitRows(I.preview)) do
    shown[i] = row.Num:GetText() .. " " .. row.Badge:GetText() .. " " .. row.Text:GetText() .. " / " .. row.Msg:GetText()
  end
  T.eq(table.concat(shown, "\n"), '1 STORY The Fox / Saved as "The Fox (2)"\n2 STORY New one / New\n3 STORY Bad / Needs fixing, skipped\n'
    .. "4 STORY Odd / Already here, skipped", "every story with its result")
  T.eq(I.preview._dp.elements[3].msgColor, ORANGE_FONT_COLOR, "orange for the one that needs fixing")
  WowStub.Enter(I.saveButton)
  T.eq(GameTooltip.lines[2], C.tipSaveMany, "tooltip")

  -- opening Import again keeps the title of what is shown
  I:Open(odd)
  T.eq(I.frame.TitleText:GetText(), C.importMany, "still a backup")

  -- emptied: everything is back
  paste("")
  T.eq(I.frame.TitleText:GetText(), C.importEdit, "the title is back")
  T.eq(I.saveButton:GetText(), C.saveLabel, "Save is back")
  T.ok(I.titleBox:IsShown() and I.zoneBox:IsShown() and I.insertButton:IsShown(), "the fields are back, details still open")

  -- a text pasted just before the press is shown first
  rawType(text)
  WowStub.Click(I.saveButton)
  T.eq(Own.Count(), 2, "nothing is saved unseen")
  -- the library changes between paste and press
  Own.Save("New one", "taken")
  local sent, lines = #WowStub.calls, #WowStub.printed
  WowStub.Click(I.saveButton)
  T.eq(Own.Count(), 5, "two saved")
  T.ok(Own.FindByTitle("New one (2)") ~= nil, "the plan was made again")
  T.eq(Own.Get(Own.FindByTitle("New one")).source, "taken", "nothing is replaced")
  T.eq(Own.Get(odd).source, "[Story] of old\n\nbody", "not the edited story either")
  T.eq(WowStub.printed[lines + 1], C.prefix .. "Saved 2 stories. Skipped 2.", "chat says how it went")
  T.eq(#WowStub.calls, sent, "nothing is sent")
  T.eq(I.frame:IsShown(), false, "Import closes")
  T.eq(ns.LibraryUI.frame:IsShown(), true, "the Library is open")
  T.eq(ns.LibraryUI.selectedId, Own.FindByTitle("The Fox (2)"), "with the first saved story selected")

  -- once more: nothing new
  I:Open()
  T.eq(I.box:GetText(), "draft of mine", "the draft of a new story is still there")
  paste(text)
  T.eq(I.saveButton:IsEnabled(), false, "nothing to save")
  T.eq(summary(), "4 stories in this text. There is nothing new to save.", "and it says so")
  WowStub.Click(I.saveButton)
  T.eq(Own.Count(), 5, "a press saves nothing")
  paste("[Story] P\n\n1\n\n[Story] The Fox\n\nanother fox")
  T.eq(I.saveButton:GetText(), "Save 1 story", "one story")
  lines = #WowStub.printed
  WowStub.Click(I.saveButton)
  T.eq(WowStub.printed[lines + 1], C.prefix .. "Saved 1 story. Skipped 1.", "one saved")
  I:Open()
  T.eq(I.box:GetText() .. I.frame.TitleText:GetText() .. I.saveButton:GetText(), "New storySave", "an empty window afterwards")

  -- more than the box takes
  paste("[Story] R\n\n1\n\n[Story] S\n\n" .. ("words\n"):rep(5000) .. "\n[Story] U\n\n" .. ("words\n"):rep(5000) .. "\n[Story] V\n\n" .. ("w\n"):rep(4980))
  T.ok(#I.box:GetText() >= 69996, "the box is full")
  T.ok(summary():find(C.importManyCut, 1, true), "it says that the text is cut")
  T.eq(I.preview._dp.elements[4].msgs[1].msg, C.planBroken, "and does not save half a story")
  paste("")
  I.frame:Hide()
end

return T.failures()
