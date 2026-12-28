local _, ns = ...

-- Welcome window (04.3 D-05..D-07): three clear ways to begin, shown once per account on the first
-- login (Core.lua) and again with /lmtyas welcome. Nothing here ever sends chat.
local Welcome = {}
ns.Welcome = Welcome

Welcome.W = 360
Welcome.PAD = 16
Welcome.BUTTON_H = 28

local PAD = Welcome.PAD
local CONTENT_W = Welcome.W - 2 * PAD
local TOP = 28 + PAD -- below the title bar
local BLOCK_GAP, CAPTION_GAP, TEXT_GAP = 16, 4, 8

local frame = CreateFrame("Frame", "LMTYASWelcomeFrame", UIParent)
Welcome.frame = frame
-- Same strata as the prompter and Blizzard's SettingsPanel, so Key Bindings can come in front.
frame:SetFrameStrata("HIGH")
frame:SetToplevel(true)
ns.Style.Window(frame, "Welcome")
frame:SetSize(Welcome.W, 340)
frame:SetPoint("CENTER", 0, 120)
frame:SetMovable(true)
frame:SetDontSavePosition(true) -- always opens centred after a login
frame:SetClampedToScreen(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart", frame.StartMoving)
frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
tinsert(UISpecialFrames, "LMTYASWelcomeFrame")
frame:Hide()

local function textBlock(font, above, gap)
  local fs = frame:CreateFontString(nil, "OVERLAY", font)
  if above then
    fs:SetPoint("TOPLEFT", above, "BOTTOMLEFT", 0, -gap)
  else
    fs:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD, -TOP)
  end
  fs:SetWidth(CONTENT_W)
  fs:SetJustifyH("LEFT")
  fs:SetWordWrap(true)
  return fs
end

local function muted(fs)
  local c = ns.Style.MUTED_COLOR
  fs:SetTextColor(c.r, c.g, c.b)
  return fs
end

Welcome.lead = textBlock("GameFontNormalLarge")
Welcome.body = textBlock("GameFontHighlight", Welcome.lead, TEXT_GAP)
Welcome.body:SetSpacing(4)

local function choice(kind, above)
  local b = CreateFrame("Button", nil, frame)
  ns.Style.Button(b, kind)
  b:SetSize(CONTENT_W, Welcome.BUTTON_H)
  b:SetPoint("TOPLEFT", above, "BOTTOMLEFT", 0, -BLOCK_GAP)
  local caption = muted(textBlock("GameFontHighlightSmall", b, CAPTION_GAP))
  return b, caption
end

Welcome.starterButton, Welcome.starterCaption = choice("primary", Welcome.body)
Welcome.chooseButton, Welcome.chooseCaption = choice("normal", Welcome.starterCaption)
Welcome.keyButton, Welcome.keyCaption = choice("normal", Welcome.chooseCaption)
Welcome.footer = muted(textBlock("GameFontHighlightSmall", Welcome.keyCaption, BLOCK_GAP))

-- The starter opens in rehearsal, so a new player's first press is never public (D-07). Tell asks
-- before leaving another story in progress.
Welcome.starterButton:SetScript("OnClick", function()
  frame:Hide()
  ns.LibraryUI:Tell(ns.DEFAULT_STORY_ID, { rehearse = true })
end)
Welcome.chooseButton:SetScript("OnClick", function()
  frame:Hide()
  ns.LibraryUI:Open()
end)
-- Stays open: the player comes back here with a key set, or reads in chat why it did not open.
Welcome.keyButton:SetScript("OnClick", function() ns.OpenKeybindings() end)

ns.Style.Tooltip(Welcome.starterButton, nil, function()
  if not Welcome.starterButton:IsEnabled() then return ns.Copy.tipWelcomeNoStarter end
end)

function Welcome:UpdateKey()
  local key = GetBindingKey("LMTYAS_SEND_NEXT")
  self.keyCaption:SetText(key and ns.Copy.welcomeKeyFmt:format(GetBindingText(key)) or ns.Copy.welcomeNoKey)
end

-- Fits the window to its texts, whose height depends on the client's font.
local function fitHeight()
  local h = TOP + Welcome.lead:GetStringHeight() + TEXT_GAP + Welcome.body:GetStringHeight()
  for _, caption in ipairs({ Welcome.starterCaption, Welcome.chooseCaption, Welcome.keyCaption }) do
    h = h + BLOCK_GAP + Welcome.BUTTON_H + CAPTION_GAP + caption:GetStringHeight()
  end
  frame:SetHeight(math.ceil(h + BLOCK_GAP + Welcome.footer:GetStringHeight() + PAD))
end

-- ns.Copy (Entry.lua) loads after this file, so the texts are set here.
function Welcome:Show()
  local Copy = ns.Copy
  self.lead:SetText(Copy.welcomeLead)
  self.body:SetText(Copy.welcomeBody)
  self.starterButton:SetText(Copy.welcomeStarter)
  self.starterCaption:SetText(Copy.welcomeStarterCaption)
  self.starterButton:SetEnabled(ns.Library[ns.DEFAULT_STORY_ID] ~= nil)
  self.chooseButton:SetText(Copy.welcomeChoose)
  self.chooseCaption:SetText(Copy.welcomeChooseCaption)
  self.keyButton:SetText(Copy.welcomeKey)
  self.footer:SetText(Copy.welcomeFooter)
  self:UpdateKey()
  frame:Show()
  fitHeight()
end

ns.RegisterEvent("UPDATE_BINDINGS", function()
  if frame:IsShown() then Welcome:UpdateKey() end
end)

ns.SlashHandlers.welcome = function() Welcome:Show() end
