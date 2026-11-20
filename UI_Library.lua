local _, ns = ...

-- Story Library window: own and bundled stories in one list, with progress per story (LIB-01).
-- Pure navigation and data management: nothing here ever sends chat.
local L = {}
ns.LibraryUI = L

local PAD = 12
local TOP = -30
local ROW_H, HEADER_H = 20, 22
local BUTTON_W, BUTTON_H = 90, 24
local BROKEN_RGB = RED_FONT_COLOR

local frame = CreateFrame("Frame", "LMTYASLibraryFrame", UIParent, "BasicFrameTemplateWithInset")
L.frame = frame
frame:SetFrameStrata("DIALOG")
frame:Hide()
tinsert(UISpecialFrames, "LMTYASLibraryFrame")
ns.Window.Setup(frame, function()
  local ui = ns.DB.ui
  if type(ui.library) ~= "table" then ui.library = {} end
  return ui.library
end, { defaultW = 440, defaultH = 460, minW = 360, minH = 300 })

L.selectedId = nil

L.importButton = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
L.importButton:SetSize(BUTTON_W, BUTTON_H)
L.importButton:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD, TOP)
L.importButton:SetText("Import...")
L.importButton:SetScript("OnClick", function() ns.Import:Open() end)

L.tellButton = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
L.tellButton:SetSize(BUTTON_W, BUTTON_H)
L.tellButton:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -(PAD + 12), PAD)
L.tellButton:SetText("Tell")

L.deleteButton = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
L.deleteButton:SetSize(BUTTON_W, BUTTON_H)
L.deleteButton:SetPoint("RIGHT", L.tellButton, "LEFT", -6, 0)
L.deleteButton:SetText("Delete")

L.editButton = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
L.editButton:SetSize(BUTTON_W, BUTTON_H)
L.editButton:SetPoint("RIGHT", L.deleteButton, "LEFT", -6, 0)
L.editButton:SetText("Edit text")

L.list = CreateFrame("Frame", nil, frame, "WowScrollBoxList")
L.list:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD, TOP - BUTTON_H - 8)
L.list:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -(PAD + 20), PAD + BUTTON_H + 8)
L.scrollBar = CreateFrame("EventFrame", nil, frame, "MinimalScrollBar")
L.scrollBar:SetPoint("TOPLEFT", L.list, "TOPRIGHT", 4, 0)
L.scrollBar:SetPoint("BOTTOMLEFT", L.list, "BOTTOMRIGHT", 4, 0)
L.view = CreateScrollBoxListLinearView(0, 0, 0, 0, 2)
ScrollUtil.InitScrollBoxListWithScrollBar(L.list, L.scrollBar, L.view)

local function sanitize(s)
  return ns.Story.Sanitize(tostring(s or ""))
end

local function titleKey(e)
  return (e.title or ""):lower()
end

-- Header, own stories (newest first), header, bundled stories (by title).
function L:BuildElements()
  local Copy = ns.Copy
  local elements = { { header = Copy.groupOwn } }
  local ownIds = {}
  local list = ns.Own.List()
  for _, e in ipairs(list) do
    ownIds[e.id] = true
    local story = ns.Library[e.id]
    elements[#elements + 1] = {
      id = e.id, title = e.title, own = true, broken = e.broken,
      stats = story and ns.Story.Stats(story) or nil,
      position = story and ns.Player:PositionOf(e.id) or nil,
    }
  end
  if #list == 0 then elements[#elements + 1] = { hint = Copy.emptyOwn } end
  elements[#elements + 1] = { header = Copy.groupBundled }
  local bundled = {}
  for id, story in pairs(ns.Library) do
    if not ownIds[id] and not ns.Own.IsOwnId(id) then
      bundled[#bundled + 1] = {
        id = id, title = sanitize(story.title), stats = ns.Story.Stats(story),
        position = ns.Player:PositionOf(id),
      }
    end
  end
  table.sort(bundled, function(a, b)
    if titleKey(a) ~= titleKey(b) then return titleKey(a) < titleKey(b) end
    return a.id < b.id
  end)
  for _, e in ipairs(bundled) do elements[#elements + 1] = e end
  return elements
end

local function rowText(e)
  local Copy = ns.Copy
  local text = sanitize(e.title)
  if e.broken then
    return text .. "  " .. Copy.brokenTag .. ": " .. sanitize(e.broken)
  end
  if e.stats then
    text = text .. "   " .. Copy.linesFmt:format(e.stats.sendable)
    if e.stats.branching then text = text .. "  " .. Copy.branchTag end
  end
  if e.position and e.position.pos > 0 then
    text = text .. "  " .. Copy.progressFmt:format(e.position.pos)
  end
  return text
end

L.view:SetElementInitializer("Button", function(row, e)
  if not row.lmtyasInit then
    row.lmtyasInit = true
    row.Text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.Text:SetPoint("LEFT", row, "LEFT", 6, 0)
    row.Text:SetPoint("RIGHT", row, "RIGHT", -4, 0)
    row.Text:SetJustifyH("LEFT")
    row.Highlight = row:CreateTexture(nil, "BACKGROUND")
    row.Highlight:SetAllPoints(row)
    row.Highlight:SetColorTexture(1, 0.82, 0, 0.18)
    row:RegisterForClicks("LeftButtonUp")
    row:SetScript("OnClick", function(self)
      if self.storyId then
        L.selectedId = self.storyId
        L:Refresh()
      end
    end)
  end
  row.storyId = e.id
  if e.header then
    row.Text:SetText(e.header)
    row.Text:SetTextColor(NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b)
    row.Highlight:Hide()
  elseif e.hint then
    row.Text:SetText(e.hint)
    row.Text:SetTextColor(GRAY_FONT_COLOR.r, GRAY_FONT_COLOR.g, GRAY_FONT_COLOR.b)
    row.Highlight:Hide()
  else
    row.Text:SetText(rowText(e))
    local c = e.broken and BROKEN_RGB or HIGHLIGHT_FONT_COLOR
    row.Text:SetTextColor(c.r, c.g, c.b)
    if e.id == L.selectedId then row.Highlight:Show() else row.Highlight:Hide() end
  end
end)

L.view:SetElementExtentCalculator(function(_, e)
  if e.header then return HEADER_H end
  return ROW_H
end)

function L:UpdateButtons()
  local id = self.selectedId
  local registered = id ~= nil and ns.Library[id] ~= nil
  local own = id ~= nil and ns.Own.IsOwnId(id) and ns.Own.Get(id) ~= nil
  self.tellButton:SetEnabled(registered)
  self.editButton:SetEnabled(own)
  self.deleteButton:SetEnabled(own)
end

function L:Refresh()
  local elements = self:BuildElements()
  if self.selectedId then
    local found = false
    for _, e in ipairs(elements) do
      if e.id == self.selectedId then found = true break end
    end
    if not found then self.selectedId = nil end
  end
  self.elements = elements
  self.list:SetDataProvider(CreateDataProvider(elements))
  self:UpdateButtons()
end

function L:Open()
  if frame.TitleText then frame.TitleText:SetText(ns.Copy.libraryTitle) end
  frame:Show()
  self:Refresh()
end

function L:Toggle()
  if frame:IsShown() then frame:Hide() else self:Open() end
end

-- Loads the story with its saved position and shows the prompter.
function L:DoTell(id)
  if not id or not ns.Library[id] then return end
  ns.Player:Load(id, { resume = true })
  ns.UI:Show()
end

-- Dialogs are built on first use: ns.Copy (Entry.lua) loads after this file. The text is
-- "%s" and the caller passes the finished sentence, so titles can never inject format codes.
local function ensureDialogs()
  local Copy = ns.Copy
  if not StaticPopupDialogs["LMTYAS_SWITCH"] then
    StaticPopupDialogs["LMTYAS_SWITCH"] = {
      text = "%s",
      button1 = Copy.switchLabel,
      button2 = Copy.cancelLabel,
      OnAccept = function(_, data)
        if data and data.id then L:DoTell(data.id) end
      end,
      timeout = 0, whileDead = true, hideOnEscape = true,
    }
  end
  if not StaticPopupDialogs["LMTYAS_DELETE"] then
    StaticPopupDialogs["LMTYAS_DELETE"] = {
      text = "%s",
      button1 = Copy.deleteLabel,
      button2 = Copy.cancelLabel,
      OnAccept = function(_, data)
        if data and data.id and ns.Own.IsOwnId(data.id) then ns.Own.Delete(data.id) end
      end,
      timeout = 0, whileDead = true, hideOnEscape = true,
    }
  end
end

function L:Tell(id)
  if not id or not ns.Library[id] then return end
  local state = ns.Player:State()
  if id == state.storyId then
    ns.UI:Show()
  elseif ns.Player:IsMidStory() then
    ensureDialogs()
    StaticPopup_Show("LMTYAS_SWITCH", ns.Copy.switchConfirm:format(state.pos, sanitize(state.title)), nil, { id = id })
  else
    self:DoTell(id)
  end
end

function L:Edit(id)
  if id and ns.Own.IsOwnId(id) and ns.Own.Get(id) then ns.Import:Open(id) end
end

function L:Delete(id)
  local record = id and ns.Own.IsOwnId(id) and ns.Own.Get(id)
  if not record then return end
  ensureDialogs()
  StaticPopup_Show("LMTYAS_DELETE", ns.Copy.deleteConfirm:format(sanitize(record.title)), nil, { id = id })
end

L.tellButton:SetScript("OnClick", function() L:Tell(L.selectedId) end)
L.editButton:SetScript("OnClick", function() L:Edit(L.selectedId) end)
L.deleteButton:SetScript("OnClick", function() L:Delete(L.selectedId) end)

local function onChanged()
  if frame:IsShown() then L:Refresh() end
end
ns.Events:On("LIBRARY_CHANGED", onChanged)
ns.Events:On("CURSOR_CHANGED", onChanged)

ns.SlashHandlers.library = function() L:Toggle() end
