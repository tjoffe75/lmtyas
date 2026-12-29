local _, ns = ...
local Copy = ns.Copy

-- Background sheet (D-13..D-15): a side panel docked to the prompter, showing the story's
-- optional background sections as read-only, selectable text. Local display only; nothing
-- here ever sends chat.
local Sheet = {}
ns.Sheet = Sheet

Sheet.SHEET_W = 300
Sheet.GAP = 10
Sheet.EMPTY = Copy.noBackground
Sheet.renderedId = nil

local SHEET_W = Sheet.SHEET_W
local GAP = Sheet.GAP
local parent = ns.UI.frame

local GOLD, DIM = "|cffffd100", ns.Style.DIM_CODE

-- In the usual sections the word to look for starts each line: a name or a place before the first
-- comma, a question before its answer. It is shown in gold, so it is found at a glance.
local LEAD = { Names = "^([^,\n]+)(,.*)$", Places = "^([^,\n]+)(,.*)$", ["If asked..."] = "^([^?\n]+%?)(.*)$" }

-- Pure: heading, text and a blank line per section, with colours. "|" in the story is escaped as "||".
function Sheet.Format(background)
  if type(background) ~= "table" or #background == 0 then return Sheet.EMPTY end
  local out = {}
  for _, sec in ipairs(background) do
    local heading = tostring(sec.heading)
    out[#out + 1] = DIM .. heading:gsub("|", "||") .. "|r"
    for line in (tostring(sec.text):gsub("|", "||") .. "\n"):gmatch("(.-)\n") do
      local lead, rest = line:match(LEAD[heading] or "^$")
      out[#out + 1] = lead and rest and GOLD .. lead .. "|r" .. rest or line
    end
    out[#out + 1] = ""
  end
  return table.concat(out, "\n")
end

local frame = CreateFrame("Frame", "LMTYASSheetFrame", parent)
Sheet.frame = frame
frame:SetWidth(SHEET_W)
ns.Style.Window(frame, Copy.backgroundLabel, true)
frame:Hide()

local TOP = -ns.Style.BAR_H - 10
local scroll = ns.Style.ScrollFrame(frame)
scroll:SetPoint("TOPLEFT", frame, "TOPLEFT", ns.Style.TITLE_X, TOP)
scroll:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -28, 8)
Sheet.scroll = scroll

-- Read-only trick (D-15): the full text lives in an upvalue; any user edit is reverted.
local fullText = ""
local editBox = CreateFrame("EditBox", nil, scroll)
Sheet.editBox = editBox
editBox:SetMultiLine(true)
editBox:SetAutoFocus(false)
ns.Style.BindSheetFont(editBox)
editBox:SetWidth(SHEET_W - 48)
scroll:SetScrollChild(editBox)
editBox:SetScript("OnTextChanged", function(self, userInput)
  if userInput then self:SetText(fullText) end
end)
editBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

function Sheet:Render(storyId)
  local story = storyId and ns.Library[storyId]
  fullText = Sheet.Format(story and story.background)
  editBox:SetText(fullText)
  self.renderedId, self.renderedStory = storyId, story
end

-- Docks to the right of the prompter; flips to the left when it would leave the screen.
function Sheet.Dock()
  local right, screen = parent:GetRight(), UIParent:GetRight()
  local flip = type(right) == "number" and type(screen) == "number" and right + SHEET_W + GAP > screen
  frame:ClearAllPoints()
  if flip then
    frame:SetPoint("TOPRIGHT", parent, "TOPLEFT", -GAP, 0)
    frame:SetPoint("BOTTOMRIGHT", parent, "BOTTOMLEFT", -GAP, 0)
  else
    frame:SetPoint("TOPLEFT", parent, "TOPRIGHT", GAP, 0)
    frame:SetPoint("BOTTOMLEFT", parent, "BOTTOMRIGHT", GAP, 0)
  end
end

function Sheet.IsShown() return frame:IsShown() and true or false end

function Sheet.Toggle()
  if Sheet.IsShown() then
    frame:Hide()
  else
    Sheet.Dock()
    frame:Show()
  end
end

-- In the prompter's title bar, left of Library.
local button = CreateFrame("Button", nil, parent)
Sheet.button = button
ns.Style.Button(button, "secondary")
button:SetHeight(ns.UI.HEADER_BUTTON_H)
button:SetPoint("RIGHT", ns.UI.libraryButton, "LEFT", 0, 0)
button:SetText(Copy.backgroundLabel)
ns.Style.FitButton(button)
button:SetScript("OnClick", function() Sheet:Toggle() end)
ns.UI.titleText:SetPoint("RIGHT", button, "LEFT", -4, 0)

ns.Events:On("CURSOR_CHANGED", function(state)
  -- Saving an own story makes a new table, with the same id.
  if state and state.storyId and (state.storyId ~= Sheet.renderedId or ns.Library[state.storyId] ~= Sheet.renderedStory) then
    Sheet:Render(state.storyId)
  end
end)

local st = ns.Player and ns.Player:State()
if st and st.storyId then Sheet:Render(st.storyId) end

-- Library viewer (D-20): a separate read-only frame, docked to the Library window. It has its
-- own state and never reads or writes the prompter sheet's renderedId, so looking up a story's
-- background cannot disturb the telling in progress.
Sheet.viewerId = nil
local viewer, viewerEdit, viewerText

local function ensureViewer()
  if viewer then return end
  viewer = CreateFrame("Frame", "LMTYASLibrarySheetFrame", UIParent)
  Sheet.viewer = viewer
  ns.Style.Window(viewer, "")
  viewer:SetFrameStrata("DIALOG")
  viewer:SetWidth(SHEET_W)
  viewer:Hide()
  local vscroll = ns.Style.ScrollFrame(viewer)
  vscroll:SetPoint("TOPLEFT", viewer, "TOPLEFT", ns.Style.TITLE_X, TOP)
  vscroll:SetPoint("BOTTOMRIGHT", viewer, "BOTTOMRIGHT", -28, 8)
  viewerText = ""
  viewerEdit = CreateFrame("EditBox", nil, vscroll)
  Sheet.viewerEdit = viewerEdit
  viewerEdit:SetMultiLine(true)
  viewerEdit:SetAutoFocus(false)
  ns.Style.BindSheetFont(viewerEdit)
  viewerEdit:SetWidth(SHEET_W - 48)
  vscroll:SetScrollChild(viewerEdit)
  viewerEdit:SetScript("OnTextChanged", function(self, userInput)
    if userInput then self:SetText(viewerText) end
  end)
  viewerEdit:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
  viewer:SetScript("OnHide", function() Sheet.viewerId = nil end)
end

local function fillViewer(story)
  viewerText = Sheet.Format(story.background)
  viewerEdit:SetText(viewerText)
  if viewer.TitleText then viewer.TitleText:SetText(ns.Story.Sanitize(tostring(story.title or ""))) end
end

-- The story it shows was edited.
ns.Events:On("LIBRARY_CHANGED", function(id)
  if id ~= nil and id == Sheet.viewerId and ns.Library[id] then fillViewer(ns.Library[id]) end
end)

function Sheet.HideViewer()
  if viewer then viewer:Hide() end
  Sheet.viewerId = nil
end

function Sheet.ShowFor(storyId, anchorFrame)
  ensureViewer()
  if viewer:IsShown() and Sheet.viewerId == storyId then
    Sheet.HideViewer()
    return
  end
  local story = storyId and ns.Library[storyId]
  if not story then
    Sheet.HideViewer()
    return
  end
  fillViewer(story)
  viewer:ClearAllPoints()
  viewer:SetPoint("TOPLEFT", anchorFrame, "TOPRIGHT", GAP, 0)
  viewer:SetPoint("BOTTOMLEFT", anchorFrame, "BOTTOMRIGHT", GAP, 0)
  viewer:Show()
  Sheet.viewerId = storyId
end
