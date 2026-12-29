local _, ns = ...

LMTYAS_DB = nil
WowStub.Fire("ADDON_LOADED", "lmtyas")

local P = ns.Player
local function idx() return P:State().index end
local function lastCall() return WowStub.calls[#WowStub.calls] end

local edits = 0
ns.Events:On("EDIT_CHANGED", function() edits = edits + 1 end)

-- ===== Overrides =====
-- starter rows: 1 note, 2 emote, 3 say, 4 anim, 5 say, 6 emote, 7 say, 8 note, 9 say ...
local libText = ns.Library["b:starter"].nodes.main.lines[3].text
P:JumpTo(3)
T.eq(P:RowPhase(3), "current", "row 3 current")
local before = #WowStub.calls
local ok = P:SetOverride(3, "Hello there, friends.")
T.ok(ok, "override on say ok")
T.eq(edits, 1, "EDIT_CHANGED once on set")
T.eq(#WowStub.calls, before, "no chat call from SetOverride")
T.eq(P:GetOverride(3), "Hello there, friends.", "GetOverride")
T.eq(P:State().overrides[3], "Hello there, friends.", "State().overrides")
local r = P:Next()
T.ok(r.ok, "send ok")
T.eq(lastCall().fn, "SendChatMessage", "say fn")
T.eq(lastCall().args[1], "Hello there, friends.", "override sent")
T.eq(lastCall().args[2], "SAY", "kind stays say")
T.eq(P:GetOverride(3), nil, "override cleared after send")
T.eq(ns.Library["b:starter"].nodes.main.lines[3].text, libText, "library text unchanged")

-- survives navigation
P:JumpTo(5)
P:SetOverride(5, "A road nobody drew.")
P:Skip()
P:Prev()
T.eq(idx(), 5, "back on 5")
T.eq(P:GetOverride(5), "A road nobody drew.", "override survives nav")
P:Next()
T.eq(lastCall().args[1], "A road nobody drew.", "surviving override sent")

-- Restart / Load clear
P:JumpTo(7)
P:SetOverride(7, "x lantern")
P:Restart()
T.eq(P:GetOverride(7), nil, "restart clears")
P:SetOverride(7, "x lantern")
P:Load("b:starter")
T.eq(P:GetOverride(7), nil, "load clears")

-- emote keeps kind
P:JumpTo(2)
T.eq(P:RowPhase(2), "current", "row 2 current")
T.ok(P:SetOverride(2, "grins at the fire."), "emote override ok")
P:Next()
T.eq(lastCall().args[2], "EMOTE", "emote kind stays")
T.eq(lastCall().args[1], "grins at the fire.", "emote text")

-- not editable
local okA, reasonA = P:SetOverride(4, "x")
T.eq(okA, false, "anim refused")
T.eq(reasonA, "not_editable", "anim reason")
local okN, reasonN = P:SetOverride(1, "x")
T.eq(okN, false, "note refused")
T.eq(reasonN, "not_editable", "note reason")

-- validation
P:JumpTo(3)
local okE, reasonE = P:SetOverride(3, "  |\1  ")
T.eq(okE, false, "empty refused")
T.eq(reasonE, "empty", "empty reason")
local okL, reasonL = P:SetOverride(3, string.rep("a", 256))
T.eq(okL, false, "long refused")
T.eq(reasonL, "too_long", "too_long reason")
T.ok(P:SetOverride(3, "temp"), "set temp")
edits = 0
T.ok(P:SetOverride(3, P:State().rows[3].text), "equal to original ok")
T.eq(P:GetOverride(3), nil, "equal clears override")
T.eq(edits, 1, "EDIT_CHANGED once on equal-clear")
P:SetOverride(3, "temp")
edits = 0
P:SetOverride(3, P:State().rows[3].text)
T.eq(edits, 1, "EDIT_CHANGED once on clear")
T.eq(P:GetOverride(3), nil, "cleared")

-- ===== UI inline edit =====
local UI = ns.UI
local Copy = ns.Copy
local function rowsFor() return WowStub.InitRows(UI.list) end
P:Restart()
P:JumpTo(3)
UI:Show()
local R = rowsFor()
T.eq(R[3].EditButton:IsShown(), true, "edit button on current say")
T.eq(R[2].EditButton:IsShown(), false, "hidden on passed row")
T.eq(R[5].EditButton:IsShown(), false, "hidden on upcoming")
P:JumpTo(4)
R = rowsFor()
T.eq(R[4].EditButton:IsShown(), false, "hidden on anim current")
T.eq(R[1].EditButton:IsShown(), false, "hidden on note")

P:JumpTo(3)
R = rowsFor()
local calls0 = #WowStub.calls
local reinit0 = rawget(UI.list, "_reinit") or 0
WowStub.Click(R[3].EditButton)
T.eq(UI.editingIndex, 3, "editingIndex set")
-- In the real client FullUpdate does not re-run initializers; BeginEdit must reinitialize
-- the shown rows or the EditBox is never placed (UAT bug: Edit did nothing).
T.ok((rawget(UI.list, "_reinit") or 0) > reinit0, "BeginEdit reinitializes rows")
T.eq(UI.editBox:GetText(), P:State().rows[3].text, "editbox seeded with row text")
T.eq(WowStub.Extent(UI.list, 3), UI.EDIT_EXTENT, "edit extent")

local function typeText(s)
  UI.editBox:SetText(s)
  UI.editBox._scripts.OnTextChanged(UI.editBox)
end
typeText("short")
T.eq(UI.editCounter:GetText(), "5 / 255", "counter")
T.eq(UI.editCounter._color.b, HIGHLIGHT_FONT_COLOR.b, "white below warn")
typeText(string.rep("a", 200))
T.eq(UI.editCounter._color.g, ORANGE_FONT_COLOR.g, "orange at 200")
typeText(string.rep("a", 256))
T.eq(UI.editCounter._color.g, RED_FONT_COLOR.g, "red above 255")

-- too long: refused, stays open
UI.editBox._scripts.OnEnterPressed(UI.editBox)
T.eq(UI.editingIndex, 3, "stays open when too long")
T.eq(UI.statusText:GetText(), Copy.editTooLong:format(1), "too long status")
T.eq(UI.statusText._color.g, RED_FONT_COLOR.g, "too long in error colour")

-- Esc cancels
local reinitEsc = rawget(UI.list, "_reinit") or 0
UI.editBox._scripts.OnEscapePressed(UI.editBox)
T.eq(UI.editingIndex, nil, "esc ends edit")
T.ok((rawget(UI.list, "_reinit") or 0) > reinitEsc, "EndEdit reinitializes rows")
T.eq(UI.frame:IsShown(), true, "window still shown")
T.eq(P:GetOverride(3), nil, "esc leaves no override")

-- empty cancels
WowStub.Click(R[3].EditButton)
typeText("   ")
UI.editBox._scripts.OnEnterPressed(UI.editBox)
T.eq(UI.editingIndex, nil, "empty cancels")
T.eq(P:GetOverride(3), nil, "empty no override")

-- commit
WowStub.Click(R[3].EditButton)
typeText("Come closer, friends.")
UI.editBox._scripts.OnEnterPressed(UI.editBox)
T.eq(UI.editingIndex, nil, "commit ends edit")
T.eq(P:GetOverride(3), "Come closer, friends.", "override committed")
T.eq(UI.statusText:GetText(), Copy.editKept, "kept status")
R = rowsFor()
T.ok(R[3].Text:GetText():find("Come closer, friends.", 1, true), "row shows edit")
T.ok(R[3].Text:GetText():find(Copy.editedTag, 1, true), "row shows edited tag")
T.eq(#WowStub.calls, calls0, "no chat calls from edit flow")

-- reopen seeds with override; a cursor change ends the edit without committing
WowStub.Click(R[3].EditButton)
T.eq(UI.editBox:GetText(), "Come closer, friends.", "reopen seeded with override")
typeText("not committed")
P:Skip()
T.eq(UI.editingIndex, nil, "cursor change ends edit")
T.eq(P:GetOverride(3), "Come closer, friends.", "uncommitted text dropped")
T.eq(UI.statusText:GetText(), Copy.editDiscarded, "discard is announced")
T.eq(#WowStub.calls, calls0, "still no chat calls")

-- Extents depend on cursor/override, so a non-load refresh and EDIT_CHANGED must
-- recompute extents (FullUpdate) AND re-run initializers (ReinitializeFrames).
local full1, re1 = rawget(UI.list, "_full") or 0, rawget(UI.list, "_reinit") or 0
P:SetOverride(5, "Another improvised line.")
T.ok((rawget(UI.list, "_full") or 0) > full1, "EDIT_CHANGED recalculates extents")
T.ok((rawget(UI.list, "_reinit") or 0) > re1, "EDIT_CHANGED reinitializes rows")
full1 = rawget(UI.list, "_full") or 0
P:Skip()
T.ok((rawget(UI.list, "_full") or 0) > full1, "cursor refresh recalculates extents")

-- A row in view gets a new height when it becomes the current one: its text is larger then.
do
  P:Restart()
  local measure = UI.measure
  local font
  measure.SetFontObject = function(_, f) font = f end
  measure.GetStringHeight = function() return font == ns.Style.fonts.current and 60 or 30 end
  UI.list._rows = WowStub.InitRows(UI.list)
  P:Skip()
  P:Skip()
  local i = P:State().index
  T.eq(UI.list._rows[i]:GetHeight(), 60 + 2 * UI.ROW_PAD, "the current row has room for its text")
  P:Prev()
  T.eq(UI.list._rows[i]:GetHeight(), 30 + 2 * UI.ROW_PAD, "and gives it back")
  UI.list._rows, measure.SetFontObject, measure.GetStringHeight = nil, nil, nil
end

-- Pasted lines stay separate words; the line break of an Enter leaves nothing behind.
do
  local _, id = ns.Own.Save("Paste", "one two\nlast")
  P:Load(id)
  UI:Show()
  local function typed(text)
    UI:BeginEdit(1)
    UI.editBox:SetText(text)
    UI.editBox:GetScript("OnTextChanged")(UI.editBox, true)
    return P:GetOverride(1)
  end
  T.eq(typed("The fire.\r\nThe night."), "The fire. The night.", "pasted lines get a space")
  P:SetOverride(1, P:State().rows[1].text)
  T.eq(typed("one t\nwo"), nil, "Enter inside a word does not split it")
end

return T.failures()
