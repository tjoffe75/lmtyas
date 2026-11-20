local _, ns = ...

-- Import window: paste marked-up text, set a title, see a summary, Save and tell it.
-- Pure data: nothing here ever sends chat. Opened with /lmtyas import (and later from the Library).
local Import = {}
ns.Import = Import

local PAD = 12
local TOP = -34
local WIDTH, HEIGHT = 720, 440
local BUTTON_W, BUTTON_H = 100, 24
local MAX_MESSAGES = 8
local RED, ORANGE = "|cffff4040", "|cffff8040"

local function trim(s)
  return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

local frame = CreateFrame("Frame", "LMTYASImportFrame", UIParent, "BasicFrameTemplateWithInset")
Import.frame = frame
frame:SetSize(WIDTH, HEIGHT)
frame:SetPoint("CENTER", 0, 0)
frame:SetFrameStrata("DIALOG")
frame:SetMovable(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart", frame.StartMoving)
frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
frame:SetClampedToScreen(true)
if frame.TitleText then frame.TitleText:SetText("Import a story") end
frame:Hide()
-- Deliberately not in UISpecialFrames: Escape must not discard a pasted draft.

local titleLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
titleLabel:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD, TOP - 4)
titleLabel:SetText("Title")

Import.titleBox = CreateFrame("EditBox", nil, frame, "InputBoxTemplate")
Import.titleBox:SetSize(300, 20)
Import.titleBox:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD + 50, TOP)
Import.titleBox:SetAutoFocus(false)
Import.titleBox:SetMaxBytes(ns.Story.TITLE_MAX + 1)
Import.titleBox:SetScript("OnTextChanged", function() Import:Refresh() end)
Import.titleBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

-- Paste box (left half) with its scroll bar.
Import.box = CreateFrame("Frame", nil, frame, "ScrollingEditBoxTemplate")
Import.box:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD, TOP - 34)
Import.box:SetPoint("BOTTOMRIGHT", frame, "BOTTOM", -24, 64)
local editBox = Import.box:GetEditBox()
if editBox then editBox:SetMaxBytes(ns.Story.MAX_SOURCE_BYTES + 4096) end
Import.scrollBar = CreateFrame("EventFrame", nil, frame, "MinimalScrollBar")
Import.scrollBar:SetPoint("TOPLEFT", Import.box, "TOPRIGHT", 4, 0)
Import.scrollBar:SetPoint("BOTTOMLEFT", Import.box, "BOTTOMRIGHT", 4, 0)
if ScrollUtil and ScrollUtil.RegisterScrollBoxWithScrollBar and Import.box:GetScrollBox() then
  ScrollUtil.RegisterScrollBoxWithScrollBar(Import.box:GetScrollBox(), Import.scrollBar)
end
Import.box:RegisterCallback("OnTextChanged", function() Import:Refresh() end, Import)

-- Summary (right half).
Import.summary = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
Import.summary:SetPoint("TOPLEFT", frame, "TOP", 8, TOP - 34)
Import.summary:SetPoint("RIGHT", frame, "RIGHT", -PAD, 0)
Import.summary:SetJustifyH("LEFT")
Import.summary:SetJustifyV("TOP")
Import.summary:SetWordWrap(true)

-- Status line: Save feedback (title clash, failures).
Import.status = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
Import.status:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", PAD, PAD)
Import.status:SetPoint("RIGHT", frame, "RIGHT", -(PAD * 2 + BUTTON_W * 2), 0)
Import.status:SetJustifyH("LEFT")

Import.cancelButton = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
Import.cancelButton:SetSize(BUTTON_W, BUTTON_H)
Import.cancelButton:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -PAD, PAD)
Import.cancelButton:SetText("Cancel")
Import.cancelButton:SetScript("OnClick", function() frame:Hide() end)

Import.saveButton = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
Import.saveButton:SetSize(BUTTON_W, BUTTON_H)
Import.saveButton:SetPoint("RIGHT", Import.cancelButton, "LEFT", -8, 0)
Import.saveButton:SetText("Save")
Import.saveButton:SetEnabled(false)
Import.saveButton:SetScript("OnClick", function() Import:Save() end)

Import.editingId = nil
Import.last = nil

local function plural(n, word)
  return n .. " " .. word .. (n == 1 and "" or "s")
end

local function formatMessage(entry)
  local msg = ns.Story.Sanitize(entry.msg)
  return entry.line > 0 and ("line " .. entry.line .. ": " .. msg) or msg
end

function Import:Refresh()
  local S = ns.Story
  local source = self.box:GetText() or ""
  local title = trim(self.titleBox:GetText() or "")
  self.last = ns.Parse.Run(source)
  local res = self.last
  self.status:SetText("")

  if trim(source) == "" then
    self.summary:SetText("Paste your story on the left.")
    self.saveButton:SetEnabled(false)
    return
  end

  local st = res.stats
  local lines = { ("%d lines: %d say, %d emote, %d anim, %d notes"):format(
    st.say + st.emote + st.anim + st.note, st.say, st.emote, st.anim, st.note) }
  lines[#lines + 1] = plural(#res.errors, "error") .. ", " .. plural(#res.warnings, "warning")
  local shown = 0
  local total = #res.errors + #res.warnings
  for _, e in ipairs(res.errors) do
    if shown < MAX_MESSAGES then
      lines[#lines + 1] = RED .. formatMessage(e) .. "|r"
      shown = shown + 1
    end
  end
  for _, w in ipairs(res.warnings) do
    if shown < MAX_MESSAGES then
      lines[#lines + 1] = ORANGE .. formatMessage(w) .. "|r"
      shown = shown + 1
    end
  end
  if total > shown then lines[#lines + 1] = ("... and %d more"):format(total - shown) end

  local reason
  if #res.errors > 0 then
    reason = "Fix the errors to save."
  elseif title == "" then
    reason = "Give the story a title."
  elseif #title > S.TITLE_MAX then
    reason = "The title is too long (" .. S.TITLE_MAX .. " bytes max)."
  end
  if reason then lines[#lines + 1] = reason end
  self.summary:SetText(table.concat(lines, "\n"))
  self.saveButton:SetEnabled(reason == nil)
end

function Import:Save()
  local title = trim(self.titleBox:GetText() or "")
  local source = self.box:GetText() or ""
  local other = ns.Own.FindByTitle(title)
  if other and other ~= self.editingId then
    self.status:SetText("A story with that title already exists.")
    return
  end
  local ok, result = ns.Own.Save(title, source, self.editingId)
  if not ok then
    self.status:SetText(ns.Story.Sanitize(tostring(result[1] or "The story could not be saved.")))
    return
  end
  local record = ns.Own.Get(result)
  frame:Hide()
  self.editingId = nil
  self.box:SetText("")
  self.titleBox:SetText("")
  ns.Player:Load(result)
  ns.UI:Show()
  print("lmtyas: Saved \"" .. (record and record.title or title) .. "\".")
end

-- Opens the window. With an own story id it is pre-filled for editing; otherwise the
-- current draft is kept.
function Import:Open(storyId)
  local record = ns.Own.Get(storyId)
  if record then
    self.editingId = storyId
    self.titleBox:SetText(record.title)
    self.box:SetText(record.source)
  else
    self.editingId = nil
  end
  frame:Show()
  self:Refresh()
  self.box:SetFocus()
end

ns.SlashHandlers.import = function() Import:Open() end
