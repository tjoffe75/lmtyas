local _, ns = ...

ns.UI = {}
local UI = ns.UI

local frame = CreateFrame("Frame", "LMTYASMainFrame", UIParent, "BasicFrameTemplateWithInset")
UI.frame = frame
frame:SetSize(400, 272)
frame:SetPoint("CENTER", 0, 120)
frame:SetMovable(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart", frame.StartMoving)
frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
frame:SetClampedToScreen(true)
if frame.TitleText then
  frame.TitleText:SetText("Let Me Tell You A Story")
end
tinsert(UISpecialFrames, "LMTYASMainFrame")

-- Content area: 16 px padding, below the 24 px title bar.
local PAD, TOP = 16, -24 - 16

UI.titleText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
UI.titleText:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD, TOP)
UI.titleText:SetSize(368, 20)
UI.titleText:SetJustifyH("LEFT")

UI.counterText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
UI.counterText:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -PAD, TOP)
UI.counterText:SetJustifyH("RIGHT")

UI.badgeText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
UI.badgeText:SetPoint("TOPLEFT", UI.titleText, "BOTTOMLEFT", 0, -8)
UI.badgeText:SetJustifyH("LEFT")

UI.lineText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
UI.lineText:SetPoint("TOPLEFT", UI.badgeText, "BOTTOMLEFT", 0, -4)
UI.lineText:SetSize(368, 80)
UI.lineText:SetSpacing(6)
UI.lineText:SetWordWrap(true)
UI.lineText:SetJustifyH("LEFT")
UI.lineText:SetJustifyV("TOP")

UI.nextText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
UI.nextText:SetPoint("TOPLEFT", UI.lineText, "BOTTOMLEFT", 0, -16)
UI.nextText:SetSize(368, 14)
UI.nextText:SetWordWrap(false)
UI.nextText:SetJustifyH("LEFT")

UI.sendButton = CreateFrame("Button", "LMTYASSendButton", frame, "UIPanelButtonTemplate")
UI.sendButton:SetSize(160, 28)
UI.sendButton:SetPoint("TOPLEFT", UI.nextText, "BOTTOMLEFT", 0, -24)
UI.sendButton:SetText("Send next line")
UI.sendButton:RegisterForClicks("LeftButtonUp")

UI.restartButton = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
UI.restartButton:SetSize(112, 28)
UI.restartButton:SetPoint("LEFT", UI.sendButton, "RIGHT", 96, 0)
UI.restartButton:SetText("Restart story")

UI.statusText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
UI.statusText:SetPoint("TOPLEFT", UI.sendButton, "BOTTOMLEFT", 0, -8)
UI.statusText:SetJustifyH("LEFT")

-- Initial empty state (a story replaces this once one is loaded).
UI.titleText:SetText("No story loaded")
UI.lineText:SetText("lmtyas could not find a story to tell. Type /reload. If this repeats, reinstall the addon.")
UI.badgeText:SetText("")
UI.counterText:SetText("")
UI.nextText:SetText("")
UI.statusText:SetText("")
UI.sendButton:SetEnabled(false)
UI.restartButton:SetEnabled(false)

local COLORS = {
  neutral = HIGHLIGHT_FONT_COLOR,
  error = RED_FONT_COLOR,
  finished = GRAY_FONT_COLOR,
}

function UI:SetStatus(text, colorKey)
  local c = COLORS[colorKey] or COLORS.neutral
  self.statusColor = colorKey or "neutral"
  self.statusText:SetTextColor(c.r, c.g, c.b)
  self.statusText:SetText(text or "")
end

-- Status that survives a transient warning (D-06): restored when the warning no longer applies.
local lastStatus = { text = "", color = "neutral" }
local function setBaseStatus(text, colorKey)
  lastStatus.text, lastStatus.color = text, colorKey
  UI:SetStatus(text, colorKey)
end

local function targetWarningApplies(state)
  return ns.Sender.ANIM_TARGET_WARNING and state.line and state.line.kind == "anim"
    and not state.finished and UnitExists("target") and true or false
end

local BADGE_COLORS = { SAY = NORMAL_FONT_COLOR, EMOTE = NORMAL_FONT_COLOR, ANIM = NORMAL_FONT_COLOR, NOTE = GRAY_FONT_COLOR }

-- Renders the prompter body from Player state. Status copy is set only when cause is given.
function UI:Render(state, result, cause)
  if not state or not state.storyId then return end
  local Copy = ns.Copy
  local name = UnitName("player")
  self.titleText:SetText(state.title)
  local shown = state.finished and state.total or state.index
  self.counterText:SetText(shown .. " / " .. state.total)

  local line = state.line or ns.Story.LinearLines(ns.Library[state.storyId])[state.total]
  local badge = ns.Story.BadgeFor(line.kind)
  local bc = BADGE_COLORS[badge] or NORMAL_FONT_COLOR
  self.badgeText:SetText(badge)
  self.badgeText:SetTextColor(bc.r, bc.g, bc.b)
  self.lineText:SetText(ns.Story.DisplayText(line, name))
  local lc = (line.kind == "note") and GRAY_FONT_COLOR or HIGHLIGHT_FONT_COLOR
  self.lineText:SetTextColor(lc.r, lc.g, lc.b)

  if state.nextLine then
    self.nextText:SetText("Next: " .. ns.Story.DisplayText(state.nextLine, name))
  else
    self.nextText:SetText("Next: end of story")
  end

  if state.finished then
    self.sendButton:SetText(Copy.finishedLabel)
    self.sendButton:SetEnabled(false)
  else
    self.sendButton:SetText(line.kind == "note" and Copy.noteLabel or Copy.sendLabel)
    self.sendButton:SetEnabled(true)
  end
  self.restartButton:SetEnabled(true)

  if cause == "load" then
    setBaseStatus(Copy.ready, "neutral")
  elseif cause == "restart" then
    setBaseStatus(Copy.restarted, "neutral")
  elseif cause == "sent" or cause == "note" then
    if state.finished then
      setBaseStatus(Copy.finished, "finished")
    elseif cause == "note" then
      setBaseStatus(Copy.note, "neutral")
    else
      setBaseStatus(Copy.sent:format(result.index, ns.Story.BadgeFor(result.kind)), "neutral")
    end
  end
  if targetWarningApplies(state) then
    self:SetStatus(Copy.targetWarning, "error")
  elseif cause == nil then
    self:SetStatus(lastStatus.text, lastStatus.color)
  end
end

ns.Events:On("CURSOR_CHANGED", function(state, result, cause)
  UI:Render(state, result, cause)
end)

ns.Events:On("SEND_FAILED", function(state, result)
  UI:Render(state, result, "failed")
  local Copy = ns.Copy
  setBaseStatus(Copy.errors[result.reason] or Copy.errors.error, "error")
end)

ns.RegisterEvent("PLAYER_TARGET_CHANGED", function()
  UI:Render(ns.Player:State(), nil, nil)
end)

UI.sendButton:SetScript("OnClick", function() LMTYAS_SendNext() end)
UI.restartButton:SetScript("OnClick", function() ns.Player:Restart() end)
UI.frame:SetScript("OnShow", function() UI:Render(ns.Player:State(), nil, nil) end)

function UI:Show() self.frame:Show() end
function UI:Hide() self.frame:Hide() end
function UI:IsShown() return self.frame:IsShown() and true or false end
function UI:Toggle()
  if self:IsShown() then self:Hide() else self:Show() end
end

frame:Hide()
