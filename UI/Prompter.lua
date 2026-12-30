local _, ns = ...
local Copy = ns.Copy

-- The prompter's window: its title bar, buttons, status row and banner. UI/PrompterRows.lua is the list
-- of lines, UI/PrompterStatus.lua the words in the status row, and UI/PrompterState.lua puts a story
-- into it all.

ns.UI = {}
local UI = ns.UI

-- Named layout constants.
UI.DEFAULT_W = 440
UI.DEFAULT_H = 430
UI.MIN_W = 360
UI.MIN_H = 300
UI.PAD = 16
UI.ANCHOR = 0.33 -- the current row sits about one third from the top of the list
UI.ROW_MIN = 20
UI.ROW_X = 8 -- the number starts here, right of the bar on the current row
UI.NUM_W = 24
UI.NUM_GAP = 10
UI.FLAG_H = 14
UI.ROW_PAD = 8 -- above and below the text of a line; the rule stands at the bottom
UI.ROW_FALLBACK_W = 300
UI.SCROLLBAR_W = 20
UI.BUTTON_H = 28
UI.STATUS_ROW_H = 20 -- status text and counter
UI.BANNER_H = 20
UI.PASSED_ALPHA = 0.45
UI.EDIT_EXTENT = 96
UI.EDIT_W = 64
UI.EDIT_H = 18
UI.HEADER_BUTTON_H = 18
UI.PROGRESS_H = 2

local PAD = UI.PAD
UI.LIST_TOP = -ns.Style.BAR_H - UI.PROGRESS_H - 6
UI.FOOT_Y = 10 -- the status row
local BUTTON_Y = UI.FOOT_Y + UI.STATUS_ROW_H + 6
UI.LIST_BOTTOM = BUTTON_Y + UI.BUTTON_H + 8

local frame = CreateFrame("Frame", "LMTYASMainFrame", UIParent)
UI.frame = frame
UI.offersNext = false
-- Action bars and most HUD frames are MEDIUM; HIGH keeps the teleprompter above them. StaticPopups,
-- menus and tooltips stay above it. HIGH + toplevel matches the Blizzard SettingsPanel, so clicking
-- either window brings it to the front. The docked Background sheet is a child and follows this
-- strata. Never read strata from Blizzard frames (secrets on 1.60.1).
frame:SetFrameStrata("HIGH")
ns.Style.Window(frame, "", true) -- the bar holds the title of the story, see titleText
frame:SetSize(UI.DEFAULT_W, UI.DEFAULT_H) -- UI/Window.lua places it

-- The title bar reads: back to the Library | story title | Background | menu | close. UI/Sheet.lua adds the
-- Background button and ends the title there.
-- The menu holds what is not needed in the middle of a telling. Settings and key bindings go through
-- the same openers as the slash commands.
UI.menuButton = ns.Style.MenuButton(frame, "secondary", false, function(_, root)
  local state = ns.Player:State()
  local story = state ~= nil and state.storyId ~= nil
  local function add(label, body, run)
    local item = root:CreateButton(label, run)
    item:SetEnabled(story)
    item:SetTooltip(function(tooltip)
      ns.Style.TooltipLines(tooltip, label, story and body or Copy.tipRestartNoStory)
    end)
  end
  local rehearsing = story and state.rehearsing
  add(rehearsing and Copy.endRehearsalLabel or Copy.rehearseLabel,
    rehearsing and Copy.tipEndRehearsalBody or Copy.tipRehearseBody, function() LMTYAS_ToggleRehearsal() end)
  add(Copy.restartLabel, rehearsing and Copy.tipRestartRehearsalBody or Copy.tipRestartBody,
    function() LMTYAS_Restart() end)
  local own = story and ns.Own.IsOwnId(state.storyId)
  add(own and Copy.editInWrite or Copy.makeCopy, own and Copy.tipEditInWrite or Copy.tipMakeCopy, function()
    ns.LibraryUI[own and "Edit" or "Duplicate"](ns.LibraryUI, state.storyId, ns.Player:Place())
  end)
  root:CreateButton(Copy.menuSettings, function() ns.SlashHandlers.settings() end)
  root:CreateButton(Copy.menuKeys, function() ns.OpenKeybindings() end)
end)
UI.menuButton:SetSize(ns.Style.GLYPH, ns.Style.GLYPH)
UI.menuButton:SetPoint("RIGHT", frame.CloseButton, "LEFT", -4, 0)
ns.Style.Glyph(UI.menuButton, "more")
ns.Style.HoverWash(UI.menuButton)
ns.Style.Tooltip(UI.menuButton, function() return Copy.tipMenuTitle end,
  function() return Copy.tipMenuBody end)

-- The way back: the Library takes this window's place.
UI.libraryButton = ns.Style.TextButton(frame, "secondary", Copy.libraryLabel,
  { height = UI.HEADER_BUTTON_H, onClick = function() ns.LibraryUI:Open() end })
ns.Style.Glyph(UI.libraryButton, "left") -- the button is as high as a sign
UI.libraryButton:SetWidth(UI.libraryButton:GetWidth() + 10)
UI.libraryButton:GetFontString():ClearAllPoints()
UI.libraryButton:GetFontString():SetPoint("LEFT", UI.libraryButton, "LEFT", 16, 0)
UI.libraryButton:SetPoint("LEFT", frame, "TOPLEFT", 6, -ns.Style.BAR_H / 2)
ns.Style.Tooltip(UI.libraryButton, function() return Copy.tipLibraryTitle end,
  function() return Copy.tipLibraryBody end, "ANCHOR_BOTTOM")

UI.titleText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
UI.titleText:SetFontObject(ns.Style.fonts.title)
UI.titleText:SetPoint("LEFT", UI.libraryButton, "RIGHT", 6, 0)
UI.titleText:SetPoint("RIGHT", UI.menuButton, "LEFT", -4, 0)
UI.titleText:SetJustifyH("LEFT")
UI.titleText:SetWordWrap(false)
UI.titleText:SetMaxLines(1)

-- How far the story has come: a thin line under the bar, ember when live and grey in rehearsal.
UI.progress = CreateFrame("Frame", nil, frame)
UI.progress:SetHeight(UI.PROGRESS_H)
UI.progress:SetPoint("TOPLEFT", frame, "TOPLEFT", 1, -ns.Style.BAR_H - 1)
UI.progress:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -1, -ns.Style.BAR_H - 1)
UI.progressFill = UI.progress:CreateTexture(nil, "ARTWORK")
UI.progressFill:SetPoint("TOPLEFT", UI.progress, "TOPLEFT", 0, 0)
UI.progressFill:SetPoint("BOTTOMLEFT", UI.progress, "BOTTOMLEFT", 0, 0)
UI.progressPart = 0
function UI:DrawProgress()
  self.progressFill:SetShown(self.progressPart > 0)
  self.progressFill:SetWidth(math.max(0.01, self.progress:GetWidth() * self.progressPart))
end
UI.progress:SetScript("OnSizeChanged", function() UI:DrawProgress() end)

-- Bottom row: status text, emotes on or off, and "pos / total" to the right.
UI.counterText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
UI.counterText:SetPoint("RIGHT", frame, "BOTTOMRIGHT", -PAD, UI.FOOT_Y + UI.HEADER_BUTTON_H / 2)
UI.counterText:SetJustifyH("RIGHT")
ns.Util.SetColor(UI.counterText, ns.Style.DIM_COLOR)

-- Hover-only hit frames: full title when truncated, and what the counter's "+" means.
local function hitFrame(fs)
  local hit = CreateFrame("Frame", nil, frame)
  hit:SetAllPoints(fs)
  hit:SetMouseClickEnabled(false)
  hit:SetMouseMotionEnabled(true)
  return hit
end
UI.titleHit = hitFrame(UI.titleText)
ns.Style.Tooltip(UI.titleHit, function()
  if UI.titleText:IsTruncated() then return UI.titleText:GetText() end
end, nil, "ANCHOR_BOTTOM")
UI.counterHit = hitFrame(UI.counterText)
ns.Style.Tooltip(UI.counterHit, function()
  local state = ns.Player:State()
  if not state or not state.storyId then return nil end
  if state.choice then return Copy.tipCounterChoiceTitle end
  return Copy.tipCounterTitle:format(state.pos, state.sendableTotal)
end, function()
  local state = ns.Player:State()
  if not state or not state.storyId then return nil end
  return state.choice and Copy.tipCounterChoiceBody or Copy.tipCounterBody
end, "ANCHOR_BOTTOM")

UI.EMOTES_PAD = 14
UI.emotesButton = ns.Style.TextButton(frame, "normal", Copy.emotesOff, { height = UI.HEADER_BUTTON_H })
UI.emotesButton:SetNormalFontObject(_G.GameFontHighlightSmall)
UI.emotesButton:SetHighlightFontObject(_G.GameFontHighlightSmall)
UI.emotesButton:SetPoint("RIGHT", UI.counterText, "LEFT", -8, 0)
ns.Style.Tooltip(UI.emotesButton, function()
  return ns.Player:SendsEmotes() and Copy.tipEmotesOnTitle or Copy.tipEmotesOffTitle
end, function() return ns.Player:SendsEmotes() and Copy.tipEmotesOnBody or Copy.tipEmotesOffBody end)

UI.statusText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
UI.statusText:SetPoint("LEFT", frame, "BOTTOMLEFT", PAD, UI.FOOT_Y + UI.HEADER_BUTTON_H / 2)
UI.statusText:SetPoint("RIGHT", UI.emotesButton, "LEFT", -8, 0)
UI.statusText:SetJustifyH("LEFT")
UI.statusText:SetWordWrap(false)
UI.statusText:SetMaxLines(1)
-- Hover for the full explanation; motion only, so the window still drags.
UI.statusHit = hitFrame(UI.statusText)
ns.Style.Tooltip(UI.statusHit, nil, function()
  return UI.statusFull or (UI.statusText:IsTruncated() and UI.statusText:GetText()) or nil
end, "ANCHOR_BOTTOM")

-- Button row: Back | Send | Skip, with 4 px gaps. Send takes whatever width is left, so it grows
-- with the window.
UI.NAV_W = 48
UI.BUTTON_GAP = 4
UI.KEY_GAP = 6 -- between the Send label and its key
UI.SEND_INSET = 16 -- room kept free inside Send, both sides together

UI.prevButton = CreateFrame("Button", nil, frame)
ns.Style.Button(UI.prevButton, "secondary")
UI.prevButton:SetSize(UI.NAV_W, UI.BUTTON_H)
UI.prevButton:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", PAD, BUTTON_Y)
UI.prevButton:SetText(Copy.backLabel)

UI.sendButton = CreateFrame("Button", "LMTYASSendButton", frame)
ns.Style.Button(UI.sendButton, "primary")
UI.sendButton:SetHeight(UI.BUTTON_H)
UI.sendButton:SetPoint("LEFT", UI.prevButton, "RIGHT", UI.BUTTON_GAP, 0)
UI.sendButton:SetText(Copy.sendLabel)
UI.sendButton:RegisterForClicks("LeftButtonUp")
UI.sendButton:GetFontString():SetWordWrap(false)

UI.skipButton = CreateFrame("Button", nil, frame)
ns.Style.Button(UI.skipButton, "secondary")
UI.skipButton:SetSize(UI.NAV_W, UI.BUTTON_H)
UI.skipButton:SetText(Copy.skipLabel)

UI.skipButton:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -PAD, BUTTON_Y)
UI.sendButton:SetPoint("RIGHT", UI.skipButton, "LEFT", -UI.BUTTON_GAP, 0)

-- The bound key beside the Send label, so the teller need not hover to find it.
UI.sendKeyText = UI.sendButton:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
ns.Util.SetColor(UI.sendKeyText, ns.Style.MUTED_COLOR)
UI.sendKeyText:SetWordWrap(false)
UI.sendKeyText:SetPoint("LEFT", UI.sendButton:GetFontString(), "RIGHT", UI.KEY_GAP, 0)
UI.sendKeyText:Hide()

-- Shows the key when Send can be pressed and both texts fit; the label itself is never cut.
function UI:UpdateSendKey()
  local button, keyText = self.sendButton, self.sendKeyText
  local label = button:GetFontString()
  local key = GetBindingKey("LMTYAS_SEND_NEXT")
  keyText:SetText(key and Copy.keyOnSendFmt:format(GetBindingText(key, true)) or Copy.noKeyShort)
  local extra = UI.KEY_GAP + keyText:GetStringWidth()
  local show = button:IsEnabled() and not self.offersNext and label:GetStringWidth() + extra <= button:GetWidth() - UI.SEND_INSET
  keyText:SetShown(show)
  -- Only a story title may be cut off; its tooltip shows all of it.
  label:SetWidth(0)
  local room = button:GetWidth() - self.SEND_INSET
  if self.nextId and label:GetStringWidth() > room then label:SetWidth(room) end
  -- Centre label and key as a pair.
  label:ClearAllPoints()
  label:SetPoint("CENTER", button, "CENTER", show and -extra / 2 or 0, 0)
end

-- Tooltips on the bottom row. Bodies read Player state at hover time and explain disabled buttons.
do
  local function noStory(state) return not state or not state.storyId end
  ns.Style.Tooltip(UI.prevButton, function() return Copy.tipPrevTitle end, function()
    local state = ns.Player:State()
    if noStory(state) then return Copy.tipRestartNoStory end
    if ns.Player:PrevSendable(state.index) == nil then return Copy.tipPrevAtStart end
    return Copy.tipPrevBody
  end)
  ns.Style.Tooltip(UI.skipButton, function() return Copy.tipSkipTitle end, function()
    local state = ns.Player:State()
    if noStory(state) then return Copy.tipRestartNoStory end
    if state.finished then return Copy.tipSkipFinished end
    return Copy.tipSkipBody
  end)
  -- Send: state-specific text, plus the live bound key (never cached) in every state.
  local function keyLine()
    local k1 = GetBindingKey("LMTYAS_SEND_NEXT")
    if k1 then return Copy.keyFmt:format(GetBindingText(k1)) end
    return Copy.noKey
  end
  ns.Style.Tooltip(UI.sendButton, function()
    local state = ns.Player:State()
    if noStory(state) then return Copy.tipSendNoStoryTitle end
    if state.choice then return Copy.tipSendChoiceTitle end
    if state.rehearsing then return state.finished and Copy.rehearsalDoneLabel or Copy.rehearseLineLabel end
    if state.finished then return UI:EndLabel() end
    return UI:SendLabel(state)
  end, function()
    local state = ns.Player:State()
    local body
    if noStory(state) then
      body = Copy.tipSendNoStoryBody
    elseif state.choice then
      body = Copy.tipSendChoiceBody
    elseif state.rehearsing then
      body = state.finished and Copy.tipRehearsalDoneBody or Copy.tipRehearseLineBody
    elseif state.finished then
      return UI.nextId and Copy.tipNextTonightBody or Copy.tipNextStoryBody -- no key line: the key does nothing here
    else
      body = state.line.kind == "yell" and Copy.tipYellBody or Copy.tipSendBody
    end
    return body .. "\n" .. keyLine()
  end)
end

-- Banner under the header, only while rehearsing. It takes its height from the list.
UI.rehearsalBanner = CreateFrame("Frame", nil, frame)
UI.rehearsalBanner:SetHeight(UI.BANNER_H)
UI.rehearsalBanner:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD, UI.LIST_TOP)
UI.rehearsalBanner:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -PAD, UI.LIST_TOP)
do
  local banner = UI.rehearsalBanner
  local border = banner:CreateTexture(nil, "BACKGROUND", nil, 0)
  border:SetAllPoints(banner)
  border:SetColorTexture(ns.Style.C.edge[1], ns.Style.C.edge[2], ns.Style.C.edge[3], 1)
  local fill = banner:CreateTexture(nil, "BACKGROUND", nil, 1)
  fill:SetPoint("TOPLEFT", banner, "TOPLEFT", 1, -1)
  fill:SetPoint("BOTTOMRIGHT", banner, "BOTTOMRIGHT", -1, 1)
  fill:SetColorTexture(ns.Style.C.banner[1], ns.Style.C.banner[2], ns.Style.C.banner[3], 1)
  UI.bannerTitle = banner:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  UI.bannerTitle:SetPoint("LEFT", banner, "LEFT", 8, 0)
  UI.bannerTitle:SetText(Copy.bannerTitle)
  UI.bannerText = banner:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  UI.bannerText:SetPoint("LEFT", UI.bannerTitle, "RIGHT", 8, 0)
  UI.bannerText:SetWordWrap(false)
  UI.bannerText:SetText(Copy.bannerText)
  -- The way back to telling for real is always in sight.
  UI.endButton = CreateFrame("Button", nil, banner)
  ns.Style.Button(UI.endButton, "secondary")
  UI.endButton:SetNormalFontObject(_G.GameFontNormalSmall)
  UI.endButton:SetHighlightFontObject(_G.GameFontHighlightSmall)
  UI.endButton:SetHeight(UI.HEADER_BUTTON_H)
  UI.endButton:SetText(Copy.endRehearsalLabel)
  ns.Style.FitButton(UI.endButton)
  UI.endButton:SetPoint("RIGHT", banner, "RIGHT", 0, 0)
  UI.endButton:SetScript("OnClick", function() LMTYAS_ToggleRehearsal() end)
  ns.Style.Tooltip(UI.endButton, function() return Copy.endRehearsalLabel end,
    function() return Copy.tipEndRehearsalBody end)
  ns.Util.SetColor(UI.bannerText, ns.Style.MUTED_COLOR)
  banner:Hide()
end

-- When it takes the place of a page, the Send button may land under the pointer: the second half of a
-- double click there must not speak.
function UI:Show()
  local replaces = ns.Main.IsShown()
  self.frame:Show()
  if replaces then self.swappedAt = GetTime() end
end
function UI:Hide() self.frame:Hide() end
function UI:IsShown() return self.frame:IsShown() and true or false end
function UI:Toggle()
  if self:IsShown() then self:Hide() else self:Show() end
end
