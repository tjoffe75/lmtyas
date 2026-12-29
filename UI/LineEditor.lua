local _, ns = ...
local Copy, UI = ns.Copy, ns.UI

-- Editing the current line in place. The row that is edited (UI/Prompter.lua) places the box and
-- ends the edit when the cursor moves. Nothing here sends.

-- Shared inline editor (D-09): one multi-line EditBox moved into the row being edited.
UI.editBox = CreateFrame("EditBox", nil, UI.list)
UI.editBox:SetMultiLine(true)
UI.editBox:SetAutoFocus(false)
UI.editBox:SetFontObject(ns.Style.INPUT_FONT)
ns.Style.InputFill(UI.editBox)
-- The client counts the terminator; the commit-time #text check in Player is authoritative.
UI.editBox:SetMaxBytes(ns.Story.MAX_BYTES + 1)
UI.editBox:Hide()
UI.editCounter = UI.list:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
UI.editCounter:Hide()

local before -- the text as it was at the last change

local function updateCounter()
  before = UI.editBox:GetText() or ""
  local n = #before
  UI.editCounter:SetText(("%d / %d"):format(n, ns.Story.MAX_BYTES))
  local c = HIGHLIGHT_FONT_COLOR
  if n > ns.Story.MAX_BYTES then
    c = RED_FONT_COLOR
  elseif n >= ns.Story.BYTE_WARN then
    c = ORANGE_FONT_COLOR
  end
  UI.editCounter:SetTextColor(c.r, c.g, c.b)
end

function UI:BeginEdit(i)
  local state = ns.Player:State()
  local row = state.rows[i]
  if not row or not ns.Story.IsSpoken(row.kind) then return end
  self.editingIndex = i
  self.editSeed = ns.Player:GetOverride(i) or row.text
  self.editBox:SetText(self.editSeed)
  updateCounter()
  -- FullUpdate recalculates extents but does NOT re-run the row initializer on frames
  -- already shown (Blizzard ScrollBox.lua: "FullUpdate ... existing frames will [not] be
  -- reinitialized"), so the row would never place and show the EditBox. Reinitialize too.
  self.list:FullUpdate(ScrollBoxConstants.UpdateImmediately)
  self.list:ReinitializeFrames()
  self.editBox:SetFocus()
end

function UI:EndEdit()
  if not self.editingIndex then return end
  self.editingIndex = nil
  self.editBox:ClearFocus()
  self.editBox:Hide()
  self.editCounter:Hide()
  self.list:FullUpdate(ScrollBoxConstants.UpdateImmediately)
  self.list:ReinitializeFrames()
  ns.Events:Fire("EDIT_ENDED")
end

-- Enter commits (never sends; only the Send button does). Esc cancels.
local function commitEdit()
  local i = UI.editingIndex
  if not i then return end
  local text = UI.editBox:GetText() or ""
  local ok, reason = ns.Player:SetOverride(i, text)
  if ok then
    UI:EndEdit()
    if ns.Player.IsRehearsing() then
      UI:SetBaseStatus(Copy.editKeptRehearsal, "neutral")
    else
      UI:SetBaseStatus(Copy.editKept, "neutral", Copy.editKeptFull)
    end
  elseif reason == "empty" then
    UI:EndEdit()
  elseif reason == "too_long" then
    UI:SetBaseStatus(Copy.editTooLong:format(#text - ns.Story.MAX_BYTES), "error")
  else
    UI:EndEdit()
  end
end

UI.editBox:SetScript("OnTextChanged", function(_, userInput)
  local text = UI.editBox:GetText() or ""
  -- A multi-line box may insert a newline on Enter: treat it as a commit. Pasted lines come here
  -- too, and get a space between them.
  if userInput and text:find("[\r\n]") then
    local joined = text:gsub("[\r\n]", "")
    if joined ~= before then joined = text:gsub("%s*[\r\n]+%s*", " ") end
    UI.editBox:SetText(joined)
    updateCounter()
    commitEdit()
    return
  end
  updateCounter()
end)
UI.editBox:SetScript("OnEnterPressed", commitEdit)
UI.editBox:SetScript("OnEscapePressed", function() UI:EndEdit() end)

ns.Events:On("EDIT_CHANGED", function()
  UI:RelayoutRows()
end)
