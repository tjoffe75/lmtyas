local _, ns = ...
local Copy = ns.Copy

-- The offer at the fire (04.7 D-01..D-07): a small box that asks once per fire whether the teller
-- wants to tell a story. It takes no keys, goes away by itself and never loads or sends anything.
local Offer = {}
ns.Offer = Offer

Offer.W = 280
Offer.PAD = 16
Offer.BUTTON_H = 24
Offer.STAYS = 20 -- seconds, not counting time under the mouse
Offer.FADE = 0.5
Offer.SAME_FIRE = 40 -- yards
Offer.FORGET = 30 * 60 -- seconds, for a fire without a position
Offer.QUIET = 10 * 60 -- seconds after a told line
Offer.MAX_PLACES = 20

local PAD, GAP = Offer.PAD, 8
local CONTENT_W = Offer.W - 2 * PAD
local LINE_GAP, BUTTON_GAP = 4, 12

local frame = CreateFrame("Frame", "LMTYASOfferFrame", UIParent)
Offer.frame = frame
frame:Hide()
ns.Style.Panel(frame)
frame:SetFrameStrata("MEDIUM")
frame:SetSize(Offer.W, 100)
frame:SetPoint("TOP", UIParent, "TOP", 0, -190) -- below the client's own messages
frame:SetClampedToScreen(true)
frame:EnableMouse(true)
-- Not in UISpecialFrames: Escape belongs to the game here (D-04).

Offer.question = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
Offer.question:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD, -PAD)
Offer.question:SetWidth(CONTENT_W)
Offer.question:SetJustifyH("LEFT")
Offer.question:SetWordWrap(true)
Offer.question:SetText(Copy.offerQuestion)

-- One line: a long title is cut off by the client.
Offer.tonight = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
Offer.tonight:SetPoint("TOPLEFT", Offer.question, "BOTTOMLEFT", 0, -LINE_GAP)
Offer.tonight:SetWidth(CONTENT_W)
Offer.tonight:SetJustifyH("LEFT")
Offer.tonight:SetWordWrap(false)
ns.Util.SetColor(Offer.tonight, ns.Style.MUTED_COLOR)

local function button(kind, corner, x, text, tip)
  local b = CreateFrame("Button", nil, frame)
  ns.Style.Button(b, kind)
  b:SetSize((CONTENT_W - GAP) / 2, Offer.BUTTON_H)
  b:SetPoint(corner, frame, corner, x, PAD)
  b:SetText(text)
  ns.Style.Tooltip(b, nil, function() return tip end)
  return b
end
Offer.chooseButton = button("normal", "BOTTOMLEFT", PAD, Copy.offerChoose, Copy.tipOfferChoose)
Offer.notNowButton = button("secondary", "BOTTOMRIGHT", -PAD, Copy.offerNotNow, Copy.tipOfferNotNow)

local left = 0 -- seconds the box still stays

local function count(_, elapsed)
  if frame:IsMouseOver() then
    left = math.max(left, Offer.FADE)
  else
    left = left - elapsed
  end
  if left <= 0 then return frame:Hide() end
  frame:SetAlpha(math.min(1, left / Offer.FADE))
end
frame:SetScript("OnShow", function() frame:SetScript("OnUpdate", count) end)
frame:SetScript("OnHide", function() frame:SetScript("OnUpdate", nil) end)

-- Fires where the box was shown, oldest first: { x, y, map, at }. In memory only.
local asked = {}

local function askedAt(place)
  for _, seen in ipairs(asked) do
    if place and seen.x then
      local dx, dy = place.x - seen.x, place.y - seen.y
      if place.map == seen.map and dx * dx + dy * dy <= Offer.SAME_FIRE * Offer.SAME_FIRE then return true end
    elseif GetTime() - seen.at < Offer.FORGET then
      return true
    end
  end
  return false
end

-- A story left half told long ago does not count as being told; a line just told or rehearsed does.
local lastLine
ns.Events:On("CURSOR_CHANGED", function(_, _, cause)
  if cause == "sent" or cause == "rehearsed" then lastLine = GetTime() end
end)

local function mayAsk(place)
  if not ns.DB.ui.showOffer or frame:IsShown() or InCombatLockdown() then return false end
  if lastLine and GetTime() - lastLine < Offer.QUIET then return false end
  return not ns.Style.AnyWindowVisible() and not askedAt(place)
end

local function show(place)
  local story = ns.Library[ns.Lists.NextTonight()]
  local h = PAD + Offer.question:GetStringHeight() + BUTTON_GAP + Offer.BUTTON_H + PAD
  if story then
    Offer.tonight:SetText(Copy.offerTonightFmt:format(ns.Story.Sanitize(story.title)))
    h = h + LINE_GAP + Offer.tonight:GetStringHeight()
  end
  Offer.tonight:SetShown(story ~= nil)
  frame:SetHeight(math.ceil(h))
  left = Offer.STAYS + Offer.FADE
  frame:SetAlpha(1)
  frame:Show()
  place = place or {}
  asked[#asked + 1] = { x = place.x, y = place.y, map = place.map, at = GetTime() }
  if #asked > Offer.MAX_PLACES then table.remove(asked, 1) end
end

ns.Events:On("CAMPFIRE_REST", function(place)
  if mayAsk(place) then show(place) end
end)

local function close() frame:Hide() end
ns.Events:On("WINDOW_SHOWN", close)
ns.RegisterEvent("PLAYER_REGEN_DISABLED", close)
Offer.notNowButton:SetScript("OnClick", close)
Offer.chooseButton:SetScript("OnClick", function()
  close()
  ns.LibraryUI:Open(ns.Lists.NextTonight())
end)

-- Off: nothing listens for a fire, and an open box closes.
function Offer.Apply()
  local on = ns.DB.ui.showOffer
  ns.Campfire.SetActive(on)
  if not on then close() end
end

ns.Events:On("DB_READY", function()
  if type(ns.DB.ui.showOffer) ~= "boolean" then ns.DB.ui.showOffer = true end
  Offer.Apply()
end)
